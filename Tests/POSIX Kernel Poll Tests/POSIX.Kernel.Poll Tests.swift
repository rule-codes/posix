#if !os(Windows)

    import Synchronization
    import Standard_Library_Extensions_Test_Support
    import Testing

    @testable import POSIX_Kernel_File
    @testable import POSIX_Kernel_Poll

    import ISO_9945_C_Library

    extension POSIX.Kernel.Poll {
        enum Test {
            @Suite struct `Edge Case` {}
        }
    }

    private func pollTestSignalHandler(_: Int32) {}

    private func installNonRestartingSIGURGHandler() -> sigaction {
        var previous = sigaction()
        var action = sigaction()
        #if canImport(Darwin)
            unsafe action.__sigaction_u.__sa_handler = pollTestSignalHandler
        #else
            action.__sigaction_handler = unsafe unsafeBitCast(
                pollTestSignalHandler as @convention(c) (Int32) -> Void,
                to: type(of: action.__sigaction_handler)
            )
        #endif
        action.sa_flags = 0
        unsafe sigemptyset(&action.sa_mask)
        unsafe sigaction(SIGURG, &action, &previous)
        return previous
    }

    private struct PollOutcome: Sendable {
        var result: Cardinal?
        var failed: Bool = false
        var elapsedMilliseconds: UInt64 = 0
    }

    private final class PollRunContext: Sendable {
        let entries: [POSIX.Kernel.Poll.Entry]
        let outcome = Mutex(PollOutcome())

        init(entries: [POSIX.Kernel.Poll.Entry]) {
            self.entries = entries
        }
    }

    @safe
    private final class PollInterrupterContext {
        let target: pthread_t
        #if canImport(Darwin)
            init(target: pthread_t) { unsafe self.target = target }
        #else
            init(target: pthread_t) { self.target = target }
        #endif
    }

    private func monotonicNowNanoseconds() -> UInt64 {
        #if canImport(Darwin)
            return clock_gettime_nsec_np(CLOCK_MONOTONIC_RAW)
        #else
            var ts = timespec()
            unsafe clock_gettime(CLOCK_MONOTONIC, &ts)
            return UInt64(ts.tv_sec) * 1_000_000_000 + UInt64(ts.tv_nsec)
        #endif
    }

    private func pollThreadBody(_ context: PollRunContext) {
        var unblock = sigset_t()
        unsafe sigemptyset(&unblock)
        unsafe sigaddset(&unblock, SIGURG)
        unsafe pthread_sigmask(SIG_UNBLOCK, &unblock, nil)

        var entries = context.entries
        var outcome = PollOutcome()
        let start = monotonicNowNanoseconds()
        do {
            outcome.result = try POSIX.Kernel.Poll.poll(
                &entries,
                timeout: 250
            )
        } catch {
            outcome.failed = true
        }
        outcome.elapsedMilliseconds =
            (monotonicNowNanoseconds() - start) / 1_000_000
        let made = outcome
        context.outcome.withLock { $0 = made }
    }

    extension POSIX.Kernel.Poll.Test.`Edge Case` {

        @Test(.hang, .bug("https://github.com/rule-codes/Issues/issues/424"))
        func `poll with timeout returns near deadline despite repeated EINTR`() throws {
            func interrupterThreadBody(_ context: PollInterrupterContext) {
                for _ in 0..<12 {
                    usleep(50_000)
                    #if canImport(Darwin)
                        unsafe pthread_kill(context.target, SIGURG)
                    #else
                        pthread_kill(context.target, SIGURG)
                    #endif
                }
            }

            let descriptors = try POSIX.Kernel.Pipe.pipe()

            let previousHandler = installNonRestartingSIGURGHandler()
            defer {
                var restore = previousHandler
                unsafe sigaction(SIGURG, &restore, nil)
            }

            let runContext = PollRunContext(
                entries: [
                    POSIX.Kernel.Poll.Entry(descriptors.read, requested: .input)
                ]
            )
            let runPointer = unsafe Unmanaged.passRetained(runContext).toOpaque()

            var poller: pthread_t?
            #if canImport(Darwin)
                unsafe pthread_create(
                    &poller,
                    nil,
                    { raw in
                        unsafe pollThreadBody(
                            Unmanaged<PollRunContext>
                                .fromOpaque(raw).takeRetainedValue()
                        )
                        return nil
                    },
                    unsafe runPointer
                )
                let pollerThread = try unsafe #require(poller)
            #else
                var pollerThread = pthread_t()
                unsafe pthread_create(
                    &pollerThread,
                    nil,
                    { raw in
                        unsafe pollThreadBody(
                            Unmanaged<PollRunContext>
                                .fromOpaque(raw!).takeRetainedValue()
                        )
                        return nil
                    },
                    unsafe runPointer
                )
                poller = pollerThread
            #endif

            #if canImport(Darwin)
                let interrupterContext = unsafe PollInterrupterContext(target: pollerThread)
            #else
                let interrupterContext = PollInterrupterContext(target: pollerThread)
            #endif
            let interrupterPointer =
                unsafe Unmanaged.passRetained(interrupterContext).toOpaque()

            var interrupter: pthread_t?
            #if canImport(Darwin)
                unsafe pthread_create(
                    &interrupter,
                    nil,
                    { raw in
                        unsafe interrupterThreadBody(
                            Unmanaged<PollInterrupterContext>
                                .fromOpaque(raw).takeRetainedValue()
                        )
                        return nil
                    },
                    unsafe interrupterPointer
                )
            #else
                var interrupterHandle = pthread_t()
                unsafe pthread_create(
                    &interrupterHandle,
                    nil,
                    { raw in
                        unsafe interrupterThreadBody(
                            Unmanaged<PollInterrupterContext>
                                .fromOpaque(raw!).takeRetainedValue()
                        )
                        return nil
                    },
                    unsafe interrupterPointer
                )
                interrupter = interrupterHandle
            #endif

            #if canImport(Darwin)
                unsafe pthread_join(pollerThread, nil)
                if let interrupter = unsafe interrupter {
                    unsafe pthread_join(interrupter, nil)
                }
            #else
                pthread_join(pollerThread, nil)
                if let interrupter {
                    pthread_join(interrupter, nil)
                }
            #endif

            let outcome = runContext.outcome.withLock { $0 }
            #expect(outcome.failed == false)
            #expect(outcome.result == .zero)

            #expect(outcome.elapsedMilliseconds < 600)
        }
    }

    extension POSIX.Kernel.Poll.Test.`Edge Case` {
        private static func poll(
            timeout: Int32,
            readings: [Duration],
            interrupts: Int
        ) throws(Error::Error) -> (result: Cardinal, asked: [Int32]) {
            var readings = readings.makeIterator()
            var asked: [Int32] = []
            let result = try POSIX.Kernel.Poll.poll(
                timeout: timeout,
                now: { readings.next() ?? .zero },
                by: { (remaining: Int32) throws(Error::Error) in
                    asked.append(remaining)
                    guard asked.count > interrupts else { throw Error::Error(code: .EINTR) }
                    return 1
                }
            )
            return (result, asked)
        }

        @Test
        func `an interrupted poll waits for the rest of its time`() throws {
            let part = try Self.poll(timeout: 250, readings: [.seconds(9), .seconds(9) + .microseconds(100_900)], interrupts: 1)
            #expect(part.result == 1)
            #expect(part.asked == [250, 150])

            let early = try Self.poll(timeout: 250, readings: [.seconds(9), .seconds(8)], interrupts: 1)
            #expect(early.asked == [250, 250])

            let last = try Self.poll(timeout: .max, readings: [.zero, .milliseconds(Int32.max) - .nanoseconds(1)], interrupts: 1)
            #expect(last.result == 1)
        }

        @Test
        func `a poll interrupted when its time is over has nothing ready`() throws {
            let over = try Self.poll(timeout: 250, readings: [.zero, .milliseconds(250)], interrupts: 1)
            #expect(over.result == .zero)
            #expect(over.asked == [250])
        }

        @Test(arguments: [Int32(0), -1])
        func `a poll without a limit in time asks again with the same timeout`(_ timeout: Int32) throws {
            let made = try Self.poll(timeout: timeout, readings: [], interrupts: 2)
            #expect(made.result == 1)
            #expect(made.asked == [timeout, timeout, timeout])
        }
    }

    extension POSIX.Kernel.Poll.Test.`Edge Case` {
        @Test
        func `a pipe that can take bytes is ready at once`() throws {
            let pipe = try POSIX.Kernel.Pipe.pipe()
            var entries = [POSIX.Kernel.Poll.Entry(pipe.write, requested: .output)]
            #expect(try POSIX.Kernel.Poll.poll(&entries, timeout: 60_000) == 1)
        }
    }

#endif

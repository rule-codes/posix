#if !os(Windows)

    import Testing

    @testable import POSIX_Kernel_File
    @testable import POSIX_Kernel_Poll

    #if canImport(Darwin)
        import Darwin
    #elseif canImport(Glibc)
        import Glibc
    #endif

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

    private final class PollRunContext: @unchecked Sendable {
        var entries: [POSIX.Kernel.Poll.Entry]
        var result: Cardinal?
        var failed: Bool = false
        var elapsedMilliseconds: UInt64 = 0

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

        let start = monotonicNowNanoseconds()
        do {
            context.result = try POSIX.Kernel.Poll.poll(
                &context.entries,
                timeout: 250
            )
        } catch {
            context.failed = true
        }
        context.elapsedMilliseconds =
            (monotonicNowNanoseconds() - start) / 1_000_000
    }

    private func interrupterThreadBody(_ context: PollInterrupterContext) {
        for _ in 0..<12 {
            usleep(50_000)
            #if canImport(Darwin)
                unsafe pthread_kill(context.target, SIGURG)
            #else
                pthread_kill(context.target, SIGURG)
            #endif
        }
    }

    extension POSIX.Kernel.Poll.Test.`Edge Case` {

        @Test
        func `poll with timeout returns near deadline despite repeated EINTR`() throws {
            let descriptors = try POSIX.Kernel.Pipe.pipe()

            // LLDB stops on SIGUSR1 by default. SIGURG still interrupts poll,
            // but the debugger passes it through without stopping the process.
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

            #expect(runContext.failed == false)
            #expect(runContext.result == .zero)

            #expect(runContext.elapsedMilliseconds < 600)
        }
    }

#endif

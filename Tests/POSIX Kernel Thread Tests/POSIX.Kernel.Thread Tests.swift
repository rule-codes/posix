#if !os(Windows)

    import ISO_9945_Kernel_Thread
    import POSIX_Kernel_Thread
    import Synchronization
    import Testing

    private final class Flag: Sendable {
        let value = Atomic<Bool>(false)
    }

    @Suite
    struct `POSIX.Kernel.Thread Tests` {
        @Test
        func `a created thread runs its body before join returns`() throws {
            let flag = Flag()
            let handle = try POSIX.Kernel.Thread.create {
                POSIX.Kernel.Thread.yield()
                flag.value.store(true, ordering: .sequentiallyConsistent)
            }
            try handle.join()

            let ran = flag.value.load(ordering: .sequentiallyConsistent)
            #expect(ran)
        }

        @Test(.bug("https://github.com/rule-codes/Issues/issues/424"))
        func `sleep lasts at least the duration`() {
            let clock = ContinuousClock()
            let start = clock.now
            POSIX.Kernel.Thread.sleep(.milliseconds(20))

            #expect(start.duration(to: clock.now) >= .milliseconds(20))
        }
    }

    extension `POSIX.Kernel.Thread Tests` {
        @Test(.bug("https://github.com/rule-codes/Issues/issues/425"))
        func `an interrupted sleep goes on for what is left`() {
            var asked: [Duration] = []
            POSIX.Kernel.Thread.sleep(.seconds(3)) { duration in
                asked.append(duration)
                return duration > .seconds(1) ? duration - .seconds(1) : nil
            }
            #expect(asked == [.seconds(3), .seconds(2), .seconds(1)])
        }
    }

#endif

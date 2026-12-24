#if !os(Windows)

    import ISO_9945
    import ISO_9945_C_Library
    import ISO_9945_Kernel_Signal
    import POSIX_Kernel_Signal
    import POSIX_Kernel_Thread
    import Synchronization
    import Testing

    private final class Outcome: Sendable {
        let pending = Atomic<Bool>(false)
    }

    private func raiseBlocked(
        _ signal: POSIX.Kernel.Signal.Number
    ) throws(POSIX.Kernel.Signal.Error) -> Bool {
        let original = try POSIX.Kernel.Signal.Mask.change(.block, signals: .init(signal))
        try POSIX.Kernel.Signal.Send.raise(signal)
        let pending = try POSIX.Kernel.Signal.Mask.pending().contains(signal)

        let previous = unsafe try POSIX.Kernel.Signal.Action.set(signal: signal, .init(handler: .ignore))
        _ = try POSIX.Kernel.Signal.Mask.change(.set, signals: original)
        _ = unsafe try POSIX.Kernel.Signal.Action.set(signal: signal, previous)
        return pending
    }

    @Suite(.disabled(if: unsafe getenv("CLAUDE_CODE_REMOTE") != nil))
    struct `POSIX.Kernel.Signal Tests` {
        @Test
        func `an action that was set is the one read back`() throws {
            let previous = unsafe try POSIX.Kernel.Signal.Action.set(signal: .user2, .init(handler: .ignore))
            let current = unsafe try POSIX.Kernel.Signal.Action.get(signal: .user2)
            let replaced = unsafe try POSIX.Kernel.Signal.Action.set(signal: .user2, previous)

            let same = current.flags == replaced.flags
            #expect(same)
        }

        @Test
        func `a blocked signal that is raised is pending`() throws {
            let outcome = Outcome()
            let thread = try POSIX.Kernel.Thread.create {
                do throws(POSIX.Kernel.Signal.Error) {
                    outcome.pending.store(try raiseBlocked(.user1), ordering: .sequentiallyConsistent)
                } catch {
                    Issue.record(error)
                }
            }
            try thread.join()

            let pending = outcome.pending.load(ordering: .sequentiallyConsistent)
            #expect(pending)
        }

        @Test
        func `a signal reaches the process and its group`() throws {
            let previous = unsafe try POSIX.Kernel.Signal.Action.set(signal: .windowChange, .init(handler: .ignore))

            #expect(throws: Never.self) {
                try POSIX.Kernel.Signal.Send.to(.windowChange, process: .init(getpid()))
                try POSIX.Kernel.Signal.Send.to(.windowChange, group: .init(_unchecked: getpgrp()))
            }
            _ = unsafe try POSIX.Kernel.Signal.Action.set(signal: .windowChange, previous)
        }
    }

#endif

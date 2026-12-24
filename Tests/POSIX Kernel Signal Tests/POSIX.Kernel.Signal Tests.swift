#if !os(Windows)

    import ISO_9945
    import ISO_9945_C_Library
    import ISO_9945_Kernel_Signal
    import POSIX_Kernel_Signal
    import Testing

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
            let signals = try POSIX.Kernel.Signal.Set(.user1)
            let original = try POSIX.Kernel.Signal.Mask.change(.block, signals: signals)

            try POSIX.Kernel.Signal.Send.raise(.user1)
            let pending = try POSIX.Kernel.Signal.Mask.pending()
            #expect(try pending.contains(.user1))

            let previous = unsafe try POSIX.Kernel.Signal.Action.set(signal: .user1, .init(handler: .ignore))
            _ = try POSIX.Kernel.Signal.Mask.change(.set, signals: original)
            _ = unsafe try POSIX.Kernel.Signal.Action.set(signal: .user1, previous)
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

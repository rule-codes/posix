#if !os(Windows)

    import POSIX_Kernel_File
    import Testing

    @Suite
    struct `POSIX.Kernel.Interruptible Tests` {
        @Test
        func `a call is made again until no signal interrupts it`() throws {
            var calls = 0
            let value = try POSIX.Kernel.uninterrupted { () throws(Error::Error) -> Int in
                calls += 1
                guard calls == 3 else { throw Error::Error(code: .EINTR) }
                return 7
            }
            #expect(value == 7)
            #expect(calls == 3)
        }

        @Test
        func `another error ends the call at once`() {
            var calls = 0
            let error = #expect(throws: Error::Error.self) {
                try POSIX.Kernel.uninterrupted { () throws(Error::Error) in
                    calls += 1
                    throw Error::Error(code: .EIO)
                }
            }
            #expect(error?.code == .EIO)
            #expect(calls == 1)
        }

        @Test
        func `only the interrupt of a move or of a directory counts as one`() {
            #expect(POSIX.Kernel.File.Move.Error.platform(.init(code: .EINTR)).isInterrupted)
            #expect(!POSIX.Kernel.File.Move.Error.platform(.init(code: .EIO)).isInterrupted)
            #expect(!POSIX.Kernel.File.Move.Error.notFound.isInterrupted)
            #expect(ISO.`9945`.Kernel.Directory.Error.platform(.init(code: .EINTR)).isInterrupted)
            #expect(!ISO.`9945`.Kernel.Directory.Error.platform(.init(code: .EIO)).isInterrupted)
            #expect(!ISO.`9945`.Kernel.Directory.Error.closed.isInterrupted)
        }
    }

#endif

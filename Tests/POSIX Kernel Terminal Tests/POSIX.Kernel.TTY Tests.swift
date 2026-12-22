#if !os(Windows)

    @_spi(Syscall) import ISO_9945
    import ISO_9945_C_Library
    import ISO_9945_Kernel_Terminal
    import POSIX_Kernel_Terminal
    import Testing

    @Suite
    struct `POSIX.Kernel.TTY Tests` {
        @Test
        func `a file is not a terminal and has no terminal size or attributes`() throws {
            let raw = unsafe open("/dev/null", O_RDONLY)
            try #require(raw >= 0)
            let descriptor = POSIX.Kernel.Descriptor(_rawValue: raw)

            let terminal = POSIX.Kernel.TTY.isTTY(descriptor)
            #expect(!terminal)
            #expect(throws: (any Swift.Error).self) { _ = try POSIX.Kernel.TTY.Size.query(descriptor) }
            #expect(throws: (any Swift.Error).self) { _ = try POSIX.Kernel.Termios.Attributes.get(descriptor) }
        }

        @Test
        func `a pseudoterminal is a terminal with a size and attributes`() throws {
            let raw = unsafe open("/dev/ptmx", O_RDWR | O_NOCTTY)
            try #require(raw >= 0)
            let descriptor = POSIX.Kernel.Descriptor(_rawValue: raw)

            let terminal = POSIX.Kernel.TTY.isTTY(descriptor)
            #expect(terminal)
            #expect(throws: Never.self) { _ = try POSIX.Kernel.TTY.Size.query(descriptor) }
            #expect(throws: Never.self) { _ = try POSIX.Kernel.Termios.Attributes.get(descriptor) }
        }
    }

#endif

#if !os(Windows)

    import ISO_9945_C_Library
    @_spi(Syscall) import POSIX_Kernel_Descriptor
    import Testing

    @Suite
    struct `POSIX.Kernel.Close Tests` {
        @Test
        func `closing an open descriptor succeeds and closing it again fails`() throws {
            let number = unsafe open("/dev/null", O_RDONLY)
            try #require(number >= 0)

            #expect(throws: Never.self) {
                try POSIX.Kernel.Close.close(POSIX.Kernel.Descriptor(_rawValue: number))
            }
            let error = #expect(throws: POSIX.Kernel.Close.Error.self) {
                try POSIX.Kernel.Close.close(POSIX.Kernel.Descriptor(_rawValue: number))
            }
            #expect(error?.description == "posix(\(EBADF))")
        }

        @Test
        func `an error code is kept as a handle or a platform error and described`() {
            let handle = POSIX.Kernel.Close.Error(code: .EBADF)
            let platform = POSIX.Kernel.Close.Error(code: .EIO)

            #expect(handle != platform)
            #expect(platform == POSIX.Kernel.Close.Error(code: .EIO))
            #expect(handle.description.hasPrefix("handle: "))
            #expect(!platform.description.hasPrefix("handle: "))
        }

        @Test
        func `interest is described by the names of its members`() {
            #expect(POSIX.Kernel.Descriptor.Interest([]).description == "none")
            #expect(POSIX.Kernel.Descriptor.Interest(rawValue: 0b111).description == "read|write|priority")
        }
    }

    extension `POSIX.Kernel.Close Tests` {
        @Test
        func `closing a descriptor that names none gives the handle error`() {
            let error = #expect(throws: POSIX.Kernel.Close.Error.self) {
                try POSIX.Kernel.Close.close(.invalid)
            }
            #expect(error == .handle(.invalid))
        }
    }

#endif

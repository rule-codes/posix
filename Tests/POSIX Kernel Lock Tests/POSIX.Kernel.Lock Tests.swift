#if !os(Windows)

    @_spi(Syscall) import ISO_9945
    import ISO_9945_C_Library
    import ISO_9945_Kernel_Lock
    import POSIX_Kernel_Lock
    import Testing

    @Suite
    struct `POSIX.Kernel.Lock Tests` {
        @Test
        func `a byte range is locked and unlocked, with and without waiting`() throws {
            var template = Array("/tmp/posix-lock-XXXXXX".utf8CString)
            let raw = template.withUnsafeMutableBufferPointer { unsafe mkstemp($0.baseAddress!) }
            try #require(raw >= 0)
            let descriptor = POSIX.Kernel.Descriptor(_rawValue: raw)

            #expect(throws: Never.self) {
                try POSIX.Kernel.Lock.lock(descriptor, range: .file, kind: .exclusive)
                try POSIX.Kernel.Lock.unlock(descriptor, range: .file)
                try POSIX.Kernel.Lock.Immediate.lock(descriptor, range: .file, kind: .shared)
                try POSIX.Kernel.Lock.unlock(descriptor, range: .file)
            }
        }
    }

#endif

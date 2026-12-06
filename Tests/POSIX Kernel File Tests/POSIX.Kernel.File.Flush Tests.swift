#if !os(Windows)

    import Testing

    import POSIX_Test_Support
    @testable import POSIX_Kernel_File

    #if canImport(Darwin)
        import Darwin
    #elseif canImport(Glibc)
        import Glibc
    #endif

    extension POSIX.Kernel.File.Flush {
        enum Test {
            @Suite struct `Edge Case` {}
        }
    }

    extension POSIX.Kernel.File.Flush.Test.`Edge Case` {
        @Test
        func `directory flush below a regular file reports ENOTDIR instead of ENOENT`() throws {
            var templateBytes = Array("/tmp/flush-test-XXXXXX".utf8CString)
            let fd = unsafe mkstemp(&templateBytes)
            try #require(fd >= 0)
            close(fd)
            let file = Swift.String(
                decoding: templateBytes.prefix { $0 != 0 }.map { UInt8(bitPattern: $0) },
                as: UTF8.self
            )
            defer { unsafe unlink(file) }

            let path = Path(Array((file + "/child").utf8).span)
            let error = #expect(throws: POSIX.Kernel.File.Flush.Error.self) {
                try POSIX.Kernel.File.Flush.directory(path: path.view)
            }
            #expect(error?.code == .ENOTDIR)
        }

        @Test
        func `directory flush of a missing path reports ENOENT`() throws {
            let path = Path(Array("/tmp/flush-test-missing-\(getpid())/child".utf8).span)
            let error = #expect(throws: POSIX.Kernel.File.Flush.Error.self) {
                try POSIX.Kernel.File.Flush.directory(path: path.view)
            }
            #expect(error?.code == .ENOENT)
        }
    }

#endif

#if !os(Windows)

    import ISO_9945_C_Library
    import POSIX_Kernel_File
    import Testing

    @Suite
    struct `POSIX.Kernel.File.Seek Tests` {
        @Test
        func `seek moves the offset that tell reports`() throws {
            var template = Array("/tmp/posix-seek-XXXXXX".utf8CString)
            let made = template.withUnsafeMutableBufferPointer { unsafe mkdtemp($0.baseAddress!) != nil }
            try #require(made)
            let directory = Swift.String(decoding: template.prefix { $0 != 0 }.map { UInt8(bitPattern: $0) }, as: UTF8.self)
            let path = Path(Array((directory + "/file").utf8).span)
            let descriptor = try POSIX.Kernel.File.Open.open(
                path: path.view,
                mode: .readWrite,
                permissions: .ownerReadWrite,
                options: [.create]
            )
            let source = [1, 2, 3, 4].map { Byte(bitPattern: UInt8($0)) }
            try POSIX.Kernel.IO.Write.all(descriptor, from: source.span)

            #expect(try POSIX.Kernel.File.Seek.tell(descriptor) == 4)
            #expect(try POSIX.Kernel.File.Seek.seek(descriptor, offset: 1, whence: .start) == 1)
            #expect(try POSIX.Kernel.File.Seek.seek(descriptor, offset: 1, whence: .current) == 2)
            #expect(try POSIX.Kernel.File.Seek.seek(descriptor, offset: -1, whence: .end) == 3)
            #expect(try POSIX.Kernel.File.Seek.tell(descriptor) == 3)
            #expect(throws: POSIX.Kernel.File.Seek.Error.invalidSeek) {
                try POSIX.Kernel.File.Seek.seek(descriptor, offset: -1, whence: .start)
            }
        }
    }

#endif

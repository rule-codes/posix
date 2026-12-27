#if !os(Windows)

    @_spi(Syscall) import ISO_9945
    import ISO_9945_C_Library
    import ISO_9945_Kernel_Directory
    import POSIX_Kernel_Directory
    import String
    import Testing

    private func temporary() throws -> [UInt8] {
        var template = Array("/tmp/posix-directory-XXXXXX".utf8CString)
        let made = template.withUnsafeMutableBufferPointer { unsafe mkdtemp($0.baseAddress!) != nil }
        try #require(made)
        return template.prefix { $0 != 0 }.map { UInt8(bitPattern: $0) }
    }

    private func path(_ bytes: [UInt8]) -> Path {
        Path(bytes.span)
    }

    private func exists(_ bytes: [UInt8]) -> Bool {
        var status = stat()
        return unsafe lstat(Swift.String(decoding: bytes, as: UTF8.self), &status) == 0
    }

    @Suite
    struct `POSIX.Kernel.Directory Tests` {
        @Test
        func `a created directory exists until it is removed`() throws {
            let child = try temporary() + Array("/child".utf8)

            try POSIX.Kernel.Directory.Create.create(path(child).view)
            #expect(exists(child))
            #expect(throws: POSIX.Kernel.Directory.Create.Error.self) {
                try POSIX.Kernel.Directory.Create.create(path(child).view)
            }
            try POSIX.Kernel.Directory.Remove.remove(path(child).view)
            #expect(!exists(child))
        }

        @Test
        func `a directory is created relative to an open directory`() throws {
            let root = try temporary()
            let descriptor = unsafe open(Swift.String(decoding: root, as: UTF8.self), O_RDONLY)
            try #require(descriptor >= 0)
            let parent = ISO.`9945`.Kernel.Descriptor(_rawValue: descriptor)

            try POSIX.Kernel.Directory.Create.create(path(Array("relative".utf8)).view, relativeTo: parent)
            #expect(exists(root + Array("/relative".utf8)))
        }

        @Test
        func `a stream opened from either path form lists the entries`() throws {
            let root = try temporary()
            try POSIX.Kernel.Directory.Create.create(path(root + Array("/entry".utf8)).view)
            let owned = path(root)
            let terminated = root.map { Path.Char($0) } + [0]

            let byView = try POSIX.Kernel.Directory.open(at: owned.view)
            var seen = 0
            while try byView.next() != nil { seen += 1 }
            byView.close()

            let byPointer = try terminated.withUnsafeBufferPointer { buffer in
                unsafe try POSIX.Kernel.Directory.open(at: buffer.baseAddress!)
            }
            var again = 0
            while try byPointer.next() != nil { again += 1 }
            byPointer.close()

            #expect(seen == again)
            #expect(seen >= 1)
        }

        @Test
        func `every form of the working directory names the same place`() throws {
            var buffer = [CChar](repeating: 0, count: 4096)
            let length = try buffer.withUnsafeMutableBufferPointer { pointer in
                unsafe try POSIX.Kernel.Directory.Working.current(into: pointer)
            }
            let expected = Int(clamping: length)
            let bytes = try POSIX.Kernel.Directory.Working.current(bytes: { $0.count })
            let text = try POSIX.Kernel.Directory.Working.current(string: { $0.count })
            let owned = try POSIX.Kernel.Directory.Working.current()

            #expect(expected > 0)
            #expect(bytes == expected)
            #expect(Int(clamping: text) == expected)
            #expect(Int(clamping: owned.count) == expected)
        }
    }

    extension `POSIX.Kernel.Directory Tests` {
        @Test
        func `opening a missing directory fails with either path form`() throws {
            let missing = try temporary() + Array("/missing".utf8)
            let owned = path(missing)

            #expect(throws: POSIX.Kernel.Directory.Error.notFound) {
                _ = try POSIX.Kernel.Directory.open(at: owned.view)
            }
            (missing + [0]).withUnsafeBufferPointer { buffer in
                _ = #expect(throws: POSIX.Kernel.Directory.Error.notFound) {
                    _ = unsafe try POSIX.Kernel.Directory.open(at: buffer.baseAddress!)
                }
            }
        }
    }

#endif

#if !os(Windows)

    @_spi(Syscall) import ISO_9945
    import ISO_9945_C_Library
    import POSIX_Kernel_File
    import Testing

    private struct Directory {
        let name: Swift.String

        init() throws {
            var template = Array("/tmp/posix-file-XXXXXX".utf8CString)
            let made = template.withUnsafeMutableBufferPointer { unsafe mkdtemp($0.baseAddress!) != nil }
            try #require(made)
            name = Swift.String(decoding: template.prefix { $0 != 0 }.map { UInt8(bitPattern: $0) }, as: UTF8.self)
        }

        func path(_ file: Swift.String) -> Path {
            Path(Array((name + "/" + file).utf8).span)
        }

        func bytes(_ file: Swift.String) -> [UInt8] {
            Array((name + "/" + file).utf8) + [0]
        }

        func size(_ file: Swift.String) -> Int {
            var status = stat()
            guard unsafe lstat(name + "/" + file, &status) == 0 else { return -1 }
            return Int(status.st_size)
        }

        func mode(_ file: Swift.String) -> UInt32 {
            var status = stat()
            guard unsafe lstat(name + "/" + file, &status) == 0 else { return 0 }
            return UInt32(status.st_mode) & 0o777
        }

        func modified(_ file: Swift.String) -> Int {
            var status = stat()
            guard unsafe lstat(name + "/" + file, &status) == 0 else { return -1 }
            #if canImport(Darwin)
                return Int(status.st_mtimespec.tv_sec)
            #else
                return Int(status.st_mtim.tv_sec)
            #endif
        }

        func open(_ file: Swift.String) throws -> POSIX.Kernel.File.Descriptor {
            let path = path(file)
            return try POSIX.Kernel.File.Open.open(
                path: path.view,
                mode: .readWrite,
                permissions: .ownerReadWrite,
                options: [.create]
            )
        }
    }

    private func bytes(_ values: UInt8...) -> [Byte] {
        values.map { Byte(bitPattern: $0) }
    }

    @Suite
    struct `POSIX.Kernel.File Tests` {
        @Test
        func `opening a missing file without create fails`() throws {
            let directory = try Directory()
            let path = directory.path("missing")

            #expect(throws: POSIX.Kernel.File.Open.Error.self) {
                _ = try POSIX.Kernel.File.Open.open(path: path.view, mode: .read, permissions: .none, options: [])
            }
        }

        @Test
        func `bytes written through each write call are read back through each read call`() throws {
            let directory = try Directory()
            let descriptor = try directory.open("data")
            let source = bytes(1, 2, 3, 4)
            let raw: [UInt8] = [5, 6]

            #expect(try POSIX.Kernel.IO.Write.write(descriptor, from: source.span) == 4)
            try POSIX.Kernel.IO.Write.all(descriptor, from: source.span)
            try raw.withUnsafeBytes { buffer in
                let written = unsafe try POSIX.Kernel.IO.Write.write(descriptor, from: buffer)
                #expect(written == 2)
                unsafe try POSIX.Kernel.IO.Write.all(descriptor, from: buffer)
                let positioned = unsafe try POSIX.Kernel.IO.Write.pwrite(descriptor, from: buffer, at: 0)
                #expect(positioned == 2)
            }
            #expect(try POSIX.Kernel.IO.Write.pwrite(descriptor, from: source.span, at: 12) == 4)
            try POSIX.Kernel.File.Flush.flush(descriptor)
            #expect(directory.size("data") == 16)

            let reader = try directory.open("data")
            var first = bytes(0, 0)
            var mutable = first.mutableSpan
            #expect(try POSIX.Kernel.IO.Read.read(reader, into: &mutable) == 2)
            #expect(first == bytes(5, 6))

            var rest = [UInt8](repeating: 0, count: 2)
            try rest.withUnsafeMutableBytes { buffer in
                let read = unsafe try POSIX.Kernel.IO.Read.read(reader, into: buffer)
                #expect(read == 2)
            }
            #expect(rest == [3, 4])

            let appended = [Byte](capacity: 2) { output in
                do throws(POSIX.Kernel.IO.Read.Error) {
                    _ = try POSIX.Kernel.IO.Read.read(reader, into: &output)
                } catch {
                    Issue.record(error)
                }
            }
            #expect(appended == bytes(1, 2))

            var at = bytes(0, 0)
            var positioned = at.mutableSpan
            #expect(try POSIX.Kernel.IO.Read.pread(reader, into: &positioned, at: 12) == 2)
            #expect(at == bytes(1, 2))

            var tail = [UInt8](repeating: 0, count: 32)
            try tail.withUnsafeMutableBytes { buffer in
                let positioned = unsafe try POSIX.Kernel.IO.Read.pread(reader, into: buffer, at: 14)
                #expect(positioned == 2)
                let read = unsafe try POSIX.Kernel.IO.Read.all(reader, into: buffer)
                #expect(read == 10)
            }
        }

        @Test
        func `a handle writes every byte it is given`() throws {
            let directory = try Directory()
            let handle = ISO.`9945`.Kernel.File.Handle(descriptor: try directory.open("handle"))
            let source = bytes(1, 2, 3)
            let raw: [UInt8] = [4, 5]

            try handle.write(all: source.span)
            try raw.withUnsafeBytes { buffer in
                unsafe try handle.write(all: buffer)
            }

            #expect(directory.size("handle") == 5)
        }

        @Test
        func `permissions change through a path and through a descriptor`() throws {
            let directory = try Directory()
            let descriptor = try directory.open("mode")
            let path = directory.path("mode")

            try POSIX.Kernel.File.Attributes.set(.ownerRead, at: path.view)
            #expect(directory.mode("mode") == 0o400)
            try POSIX.Kernel.File.Attributes.set(.ownerAll, on: descriptor)
            #expect(directory.mode("mode") == 0o700)
        }

        @Test
        func `a descriptor switches between blocking and not blocking`() throws {
            let directory = try Directory()
            let descriptor = try directory.open("blocking")

            try POSIX.Kernel.File.Control.set(descriptor, blocking: .disabled)
            #expect(fcntl(descriptor._rawValue, F_GETFL) & O_NONBLOCK == O_NONBLOCK)
            try POSIX.Kernel.File.Control.set(descriptor, blocking: .enabled)
            #expect(fcntl(descriptor._rawValue, F_GETFL) & O_NONBLOCK == 0)
        }

        @Test
        func `a file is moved by each move call and then deleted`() throws {
            let directory = try Directory()
            _ = try directory.open("a")
            let a = directory.path("a")
            let b = directory.path("b")

            try POSIX.Kernel.File.Move.move(from: a.view, to: b.view)
            #expect(directory.size("b") == 0)

            let from = directory.bytes("b")
            let to = directory.bytes("c")
            try from.withUnsafeBufferPointer { from in
                try to.withUnsafeBufferPointer { to in
                    unsafe try POSIX.Kernel.File.Move.move(from: from.baseAddress!, to: to.baseAddress!)
                }
            }
            #expect(directory.size("c") == 0)

            let here = try directory.open("here")
            let back = directory.bytes("a")
            try to.withUnsafeBufferPointer { from in
                try back.withUnsafeBufferPointer { to in
                    unsafe try POSIX.Kernel.File.Move.move(
                        from: here,
                        oldPath: from.baseAddress!,
                        to: here,
                        newPath: to.baseAddress!
                    )
                }
            }
            #expect(directory.size("a") == 0)

            try POSIX.Kernel.File.Delete.delete(a.view)
            #expect(directory.size("a") == -1)
            #expect(throws: POSIX.Kernel.File.Move.Error.self) {
                try POSIX.Kernel.File.Move.move(from: a.view, to: b.view)
            }
        }

        @Test
        func `a file is truncated through a descriptor and through a path`() throws {
            let directory = try Directory()
            let descriptor = try directory.open("size")

            try POSIX.Kernel.File.Truncate.truncate(descriptor, to: 8)
            #expect(directory.size("size") == 8)
            try (directory.name + "/size").withCString { path in
                unsafe try POSIX.Kernel.File.Truncate.truncate(path: path, to: 3)
            }
            #expect(directory.size("size") == 3)
        }

        @Test
        func `times are set through a path and through a descriptor`() throws {
            let directory = try Directory()
            let descriptor = try directory.open("times")
            let path = directory.path("times")
            let first = Time.Instant(secondsSinceUnixEpoch: 1_000)
            let second = Time.Instant(secondsSinceUnixEpoch: 2_000)

            try POSIX.Kernel.File.Times.set(access: first, modification: first, at: path.view)
            #expect(directory.modified("times") == 1_000)
            try POSIX.Kernel.File.Times.set(access: second, modification: second, on: descriptor)
            #expect(directory.modified("times") == 2_000)

            let link = directory.path("link")
            try POSIX.Kernel.Link.Symbolic.create(target: path.view, at: link.view)
            try POSIX.Kernel.File.Times.set(access: first, modification: first, at: link.view, symbolicLink: .unfollowed)
            #expect(directory.modified("link") == 1_000)
            #expect(directory.modified("times") == 2_000)
        }

        @Test
        func `links are created and a symbolic link gives its target`() throws {
            let directory = try Directory()
            _ = try directory.open("target")
            let target = directory.path("target")
            let hard = directory.path("hard")
            let symbolic = directory.path("symbolic")

            try POSIX.Kernel.Link.create(at: hard.view, to: target.view)
            #expect(directory.size("hard") == 0)

            try POSIX.Kernel.Link.Symbolic.create(target: target.view, at: symbolic.view)
            let length = directory.name.utf8.count + "/target".utf8.count
            #expect(try POSIX.Kernel.Link.Symbolic.target(at: symbolic.view, bytes: { $0.count }) == length)
            #expect(try POSIX.Kernel.Link.Symbolic.target(at: symbolic.view, string: { _ in true }))
            #expect(throws: Never.self) {
                _ = try POSIX.Kernel.Link.Symbolic.target(at: symbolic.view)
            }
        }
    }

#endif

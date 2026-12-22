#if !os(Windows)

    import ISO_9945
    import ISO_9945_C_Library
    import POSIX_Kernel_File
    import Testing

    @Suite
    struct `POSIX.Kernel.File.Chown Tests` {
        @Test
        func `chown follows a link and lchown takes the link itself`() throws {
            let uid = ISO.`9945`.Kernel.User.ID(_unchecked: getuid())
            let gid = ISO.`9945`.Kernel.Group.ID(_unchecked: getgid())
            var template = Array("/tmp/posix-chown-XXXXXX".utf8CString)
            let made = template.withUnsafeMutableBufferPointer { unsafe mkdtemp($0.baseAddress!) != nil }
            try #require(made)
            let directory = Swift.String(decoding: template.prefix { $0 != 0 }.map { UInt8(bitPattern: $0) }, as: UTF8.self)
            try #require(unsafe symlink(directory + "/missing", directory + "/link") == 0)
            let link = Path(Array((directory + "/link").utf8).span)

            try POSIX.Kernel.File.Chown.lchown(path: link.view, uid: uid, gid: gid)
            #expect(throws: POSIX.Kernel.File.Chown.Error.path(.notFound)) {
                try POSIX.Kernel.File.Chown.chown(path: link.view, uid: uid, gid: gid)
            }

            let file = Path(Array((directory + "/file").utf8).span)
            let descriptor = try POSIX.Kernel.File.Open.open(
                path: file.view,
                mode: .readWrite,
                permissions: .ownerReadWrite,
                options: [.create]
            )
            try POSIX.Kernel.File.Chown.chown(path: file.view, uid: uid, gid: gid)
            try POSIX.Kernel.File.Chown.fchown(descriptor, uid: uid, gid: gid)
        }
    }

#endif

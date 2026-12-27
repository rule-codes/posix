#if Glob && !os(Windows)

    import Testing

    import POSIX_Test_Support
    @testable import POSIX_Kernel_Glob

    import ISO_9945_C_Library

    extension Glob {
        enum Test {
            @Suite struct Unit {}
            @Suite struct `Edge Case` {}
            @Suite struct Integration {}
            @Suite(.serialized) struct Performance {}
        }
    }

    private func removeDirectoryRecursively(_ path: Swift.String) {
        guard let dir = unsafe opendir(path) else { return }
        defer { unsafe closedir(dir) }

        while let entry = unsafe readdir(dir) {
            let name = unsafe withUnsafePointer(to: entry.pointee.d_name) { ptr in
                unsafe ptr.withMemoryRebound(to: CChar.self, capacity: Int(NAME_MAX)) { cstr in
                    unsafe Swift.String(cString: cstr)
                }
            }

            if name == "." || name == ".." { continue }

            let fullPath = path + "/" + name
            var st = stat()
            if unsafe lstat(fullPath, &st) == 0 {
                if (st.st_mode & S_IFMT) == S_IFDIR {
                    removeDirectoryRecursively(fullPath)
                } else {
                    unsafe unlink(fullPath)
                }
            }
        }
        unsafe rmdir(path)
    }

    private func parentDirectory(of path: Swift.String) -> Swift.String {
        var components = path.split(separator: "/", omittingEmptySubsequences: false)
        if components.count > 1 {
            components.removeLast()
        }
        if components.isEmpty || (components.count == 1 && components[0].isEmpty) {
            return "/"
        }
        return components.joined(separator: "/")
    }

    private func withTestDirectory(
        _ body: (Swift.String) throws(Glob.Error) -> Void
    ) throws(Glob.Error) {
        let template = "/tmp/glob-test-XXXXXX"
        var templateBytes = Array(template.utf8CString)
        guard let dir = unsafe mkdtemp(&templateBytes) else {
            throw Glob.Error.io(path: template, category: .other)
        }
        let tempDir = unsafe Swift.String(cString: dir)

        defer {
            removeDirectoryRecursively(tempDir)
        }

        try body(tempDir)
    }

    private func createTestFiles(in directory: Swift.String) {

        let files = [
            "file1.txt",
            "file2.txt",
            "file3.md",
            ".hidden.txt",
            "src/main.swift",
            "src/test.swift",
            "src/util.swift",
            "docs/readme.md",
            "docs/guide.md",
            ".config/settings.json",
        ]

        for file in files {
            let fullPath = directory + "/" + file
            let dirPath = parentDirectory(of: fullPath)

            unsafe mkdir(dirPath, 0o755)

            let fd = unsafe open(fullPath, O_CREAT | O_WRONLY, 0o644)
            if fd >= 0 {
                close(fd)
            }
        }
    }

    extension Glob.Test.Unit {
        @Test(.timeLimit(.minutes(1)))
        func `Match simple wildcard pattern`() throws {
            try withTestDirectory { (dir: Swift.String) throws(Glob.Error) in
                createTestFiles(in: dir)

                let pattern = try Glob.Pattern("*.txt")
                let results = try Glob.match(pattern: pattern, in: dir)

                #expect(results.count == 2)
                #expect(results.contains(dir + "/file1.txt"))
                #expect(results.contains(dir + "/file2.txt"))
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `Match question mark wildcard`() throws {
            try withTestDirectory { (dir: Swift.String) throws(Glob.Error) in
                createTestFiles(in: dir)

                let pattern = try Glob.Pattern("file?.txt")
                let results = try Glob.match(pattern: pattern, in: dir)

                #expect(results.count == 2)
                #expect(results.contains(dir + "/file1.txt"))
                #expect(results.contains(dir + "/file2.txt"))
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `Match literal pattern`() throws {
            try withTestDirectory { (dir: Swift.String) throws(Glob.Error) in
                createTestFiles(in: dir)

                let pattern = try Glob.Pattern("file1.txt")
                let results = try Glob.match(pattern: pattern, in: dir)

                #expect(results.count == 1)
                #expect(results.contains(dir + "/file1.txt"))
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `Match with path segments`() throws {
            try withTestDirectory { (dir: Swift.String) throws(Glob.Error) in
                createTestFiles(in: dir)

                let pattern = try Glob.Pattern("src/*.swift")
                let results = try Glob.match(pattern: pattern, in: dir)

                #expect(results.count == 3)
                #expect(results.contains(dir + "/src/main.swift"))
                #expect(results.contains(dir + "/src/test.swift"))
                #expect(results.contains(dir + "/src/util.swift"))
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `Match returns empty for no matches`() throws {
            try withTestDirectory { (dir: Swift.String) throws(Glob.Error) in
                createTestFiles(in: dir)

                let pattern = try Glob.Pattern("*.xyz")
                let results = try Glob.match(pattern: pattern, in: dir)

                #expect(results.isEmpty)
            }
        }
    }

    extension Glob.Test.Unit {
        @Test(.timeLimit(.minutes(1)))
        func `Match double star recursive`() throws {
            try withTestDirectory { (dir: Swift.String) throws(Glob.Error) in
                createTestFiles(in: dir)

                let pattern = try Glob.Pattern("**/*.swift")
                let results = try Glob.match(pattern: pattern, in: dir)

                #expect(results.count == 3)
                #expect(results.contains(dir + "/src/main.swift"))
                #expect(results.contains(dir + "/src/test.swift"))
                #expect(results.contains(dir + "/src/util.swift"))
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `Match double star finds all md files`() throws {
            try withTestDirectory { (dir: Swift.String) throws(Glob.Error) in
                createTestFiles(in: dir)

                let pattern = try Glob.Pattern("**/*.md")
                let results = try Glob.match(pattern: pattern, in: dir)

                #expect(results.count == 3)
                #expect(results.contains(dir + "/file3.md"))
                #expect(results.contains(dir + "/docs/readme.md"))
                #expect(results.contains(dir + "/docs/guide.md"))
            }
        }
    }

    extension Glob.Test.Unit {
        @Test(.timeLimit(.minutes(1)))
        func `Match character class`() throws {
            try withTestDirectory { (dir: Swift.String) throws(Glob.Error) in
                createTestFiles(in: dir)

                let pattern = try Glob.Pattern("file[12].txt")
                let results = try Glob.match(pattern: pattern, in: dir)

                #expect(results.count == 2)
                #expect(results.contains(dir + "/file1.txt"))
                #expect(results.contains(dir + "/file2.txt"))
            }
        }
    }

    extension Glob.Test.Unit {
        @Test(.timeLimit(.minutes(1)))
        func `Dotfiles explicit policy excludes hidden files`() throws {
            try withTestDirectory { (dir: Swift.String) throws(Glob.Error) in
                createTestFiles(in: dir)

                let pattern = try Glob.Pattern("*.txt")
                let options = Glob.Options(dotfiles: .explicit)
                let results = try Glob.match(pattern: pattern, in: dir, options: options)

                #expect(results.count == 2)
                #expect(!results.contains(dir + "/.hidden.txt"))
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `Dotfiles always policy includes hidden files`() throws {
            try withTestDirectory { (dir: Swift.String) throws(Glob.Error) in
                createTestFiles(in: dir)

                let pattern = try Glob.Pattern("*.txt")
                let options = Glob.Options(dotfiles: .always)
                let results = try Glob.match(pattern: pattern, in: dir, options: options)

                #expect(results.count == 3)
                #expect(results.contains(dir + "/.hidden.txt"))
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `Dotfiles never policy excludes hidden files`() throws {
            try withTestDirectory { (dir: Swift.String) throws(Glob.Error) in
                createTestFiles(in: dir)

                let pattern = try Glob.Pattern(".*")
                let options = Glob.Options(dotfiles: .never)
                let results = try Glob.match(pattern: pattern, in: dir, options: options)

                #expect(results.isEmpty)
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `Explicit dotfile pattern matches hidden files`() throws {
            try withTestDirectory { (dir: Swift.String) throws(Glob.Error) in
                createTestFiles(in: dir)

                let pattern = try Glob.Pattern(".*.txt")
                let options = Glob.Options(dotfiles: .explicit)
                let results = try Glob.match(pattern: pattern, in: dir, options: options)

                #expect(results.count == 1)
                #expect(results.contains(dir + "/.hidden.txt"))
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `Deterministic ordering sorts results`() throws {
            try withTestDirectory { (dir: Swift.String) throws(Glob.Error) in
                createTestFiles(in: dir)

                let pattern = try Glob.Pattern("*.txt")
                let options = Glob.Options(ordering: .deterministic)
                let results = try Glob.match(pattern: pattern, in: dir, options: options)

                #expect(results == results.sorted())
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `Case insensitive matching`() throws {
            try withTestDirectory { (dir: Swift.String) throws(Glob.Error) in

                let upperPath = dir + "/FILE.TXT"
                let fd = unsafe open(upperPath, O_CREAT | O_WRONLY, 0o644)
                if fd >= 0 { close(fd) }

                let pattern = try Glob.Pattern("*.txt")
                let options = Glob.Options(caseInsensitive: true)
                let results = try Glob.match(pattern: pattern, in: dir, options: options)

                #expect(results.contains(upperPath))
            }
        }
    }

    extension Glob.Test.Unit {
        @Test(.timeLimit(.minutes(1)))
        func `Match with exclusion pattern`() throws {
            try withTestDirectory { (dir: Swift.String) throws(Glob.Error) in
                createTestFiles(in: dir)

                let include = try [Glob.Pattern("*.txt")]
                let exclude = try [Glob.Pattern("file1.txt")]
                let results = try Glob.match(
                    include: include,
                    excluding: exclude,
                    in: dir
                )

                #expect(results.count == 1)
                #expect(results.contains(dir + "/file2.txt"))
                #expect(!results.contains(dir + "/file1.txt"))
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `Exclude pattern handles directory names containing spaces`() throws {

            try withTestDirectory { (dir: Swift.String) throws(Glob.Error) in

                let docDir = dir + "/Sources/Foo/Foo Module.docc/Resources"
                unsafe mkdir(dir + "/Sources", 0o755)
                unsafe mkdir(dir + "/Sources/Foo", 0o755)
                unsafe mkdir(dir + "/Sources/Foo/Foo Module.docc", 0o755)
                unsafe mkdir(docDir, 0o755)

                let mainFile = dir + "/Sources/Foo/Main.swift"
                unsafe close(open(mainFile, O_CREAT | O_WRONLY, 0o644))

                let stepFile = docDir + "/step-01-imports.swift"
                unsafe close(open(stepFile, O_CREAT | O_WRONLY, 0o644))

                let include = try [Glob.Pattern("**/*.swift")]
                let exclude = try [Glob.Pattern("**/*.docc/**")]
                let results = try Glob.match(
                    include: include,
                    excluding: exclude,
                    in: dir
                )

                #expect(results.contains(mainFile), "Main.swift outside .docc must be included")
                #expect(
                    !results.contains(stepFile),
                    "step-01-imports.swift inside `Foo Module.docc/Resources` must be excluded by **/*.docc/**"
                )
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `Exclude pattern with trailing doublestar excludes files inside (no space control)`()
            throws
        {

            try withTestDirectory { (dir: Swift.String) throws(Glob.Error) in
                let docDir = dir + "/Sources/Foo/Foo.docc/Resources"
                unsafe mkdir(dir + "/Sources", 0o755)
                unsafe mkdir(dir + "/Sources/Foo", 0o755)
                unsafe mkdir(dir + "/Sources/Foo/Foo.docc", 0o755)
                unsafe mkdir(docDir, 0o755)

                let stepFile = docDir + "/step-01-imports.swift"
                unsafe close(open(stepFile, O_CREAT | O_WRONLY, 0o644))

                let include = try [Glob.Pattern("**/*.swift")]
                let exclude = try [Glob.Pattern("**/*.docc/**")]
                let results = try Glob.match(
                    include: include,
                    excluding: exclude,
                    in: dir
                )

                #expect(
                    !results.contains(stepFile),
                    "step-01-imports.swift inside `Foo.docc/Resources` must be excluded by **/*.docc/**"
                )
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `Match with multiple include patterns`() throws {
            try withTestDirectory { (dir: Swift.String) throws(Glob.Error) in
                createTestFiles(in: dir)

                let include = try [
                    Glob.Pattern("*.txt"),
                    Glob.Pattern("*.md"),
                ]
                let results = try Glob.match(include: include, in: dir)

                #expect(results.count == 3)
                #expect(results.contains(dir + "/file1.txt"))
                #expect(results.contains(dir + "/file2.txt"))
                #expect(results.contains(dir + "/file3.md"))
            }
        }
    }

    extension Glob.Test.Unit {
        @Test(.timeLimit(.minutes(1)))
        func `Match non-existent directory throws notFound`() throws {
            let pattern = try Glob.Pattern("*.txt")

            #expect(throws: Glob.Error.self) {
                _ = try Glob.match(
                    pattern: pattern,
                    in: "/nonexistent/path/that/does/not/exist"
                )
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `Match with skip error policy continues on error`() throws {
            try withTestDirectory { (dir: Swift.String) throws(Glob.Error) in
                createTestFiles(in: dir)

                let restrictedDir = dir + "/restricted"
                unsafe mkdir(restrictedDir, 0o000)
                defer { unsafe chmod(restrictedDir, 0o755) }

                let pattern = try Glob.Pattern("**/*.txt")
                let options = Glob.Options(onError: .skip)

                let results = try Glob.match(pattern: pattern, in: dir, options: options)
                #expect(results.count >= 2)
            }
        }
    }

    extension Glob.Test.`Edge Case` {
        @Test(.timeLimit(.minutes(1)))
        func `Match empty pattern`() throws {
            try withTestDirectory { (dir: Swift.String) throws(Glob.Error) in
                let pattern = try Glob.Pattern("")
                let results = try Glob.match(pattern: pattern, in: dir)

                #expect(results.count == 1)
                let result = results[0]
                #expect(result == dir || result == dir + "/")
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `Match pattern with only star`() throws {
            try withTestDirectory { (dir: Swift.String) throws(Glob.Error) in
                createTestFiles(in: dir)

                let pattern = try Glob.Pattern("*")
                let results = try Glob.match(pattern: pattern, in: dir)

                #expect(results.count >= 4)
            }
        }
    }

    extension Glob.Test.`Edge Case` {
        @Test
        func `an entry of unknown type is a directory through a link only when links are followed`() throws {
            var template = Array("/tmp/glob-link-XXXXXX".utf8CString)
            let made = template.withUnsafeMutableBufferPointer { unsafe mkdtemp($0.baseAddress!) != nil }
            try #require(made)
            let root = Swift.String(decoding: template.prefix { $0 != 0 }.map { UInt8(bitPattern: $0) }, as: UTF8.self)
            defer { removeDirectoryRecursively(root) }
            try #require(unsafe symlink(root, root + "/link") == 0)
            let directory = Path(Array(root.utf8).span)
            let link = Path(Array((root + "/link").utf8).span)
            let missing = Path(Array((root + "/missing").utf8).span)

            let plain = Glob.isDirectory(directory.view, followSymlinks: false)
            let followed = Glob.isDirectory(link.view, followSymlinks: true)
            let unfollowed = Glob.isDirectory(link.view, followSymlinks: false)
            let absent = Glob.isDirectory(missing.view, followSymlinks: true)
            #expect(plain)
            #expect(followed)
            #expect(!unfollowed)
            #expect(!absent)
        }
    }

    extension Glob.Test.`Edge Case` {
        @Test(arguments: [("*", 2), ("a", 2), ("a/b", 1), ("a", 0)])
        func `a pattern whose text and segments differ in number is refused`(_ raw: Swift.String, _ count: Int) {
            let pattern = Glob.Pattern(raw: raw, segments: Array(repeating: .pattern([.star]), count: count))
            #expect(throws: Glob.Error.invalidPattern(pattern: raw, position: 0, reason: .unexpectedEnd)) {
                _ = try Glob.match(pattern: pattern, in: "/")
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `a pattern text with a null byte matches nothing`() throws {
            try withTestDirectory { (dir: Swift.String) throws(Glob.Error) in
                createTestFiles(in: dir)
                #expect(try Glob.match(pattern: Glob.Pattern("*\0"), in: dir).isEmpty)
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `a missing literal matches nothing and a slant at the end of the directory is not doubled`() throws {
            try withTestDirectory { (dir: Swift.String) throws(Glob.Error) in
                createTestFiles(in: dir)
                #expect(try Glob.match(pattern: Glob.Pattern("missing"), in: dir).isEmpty)
                #expect(try Glob.match(pattern: Glob.Pattern("src/main.swift"), in: dir + "/") == [dir + "/src/main.swift"])
                #expect(try Glob.match(pattern: Glob.Pattern("*.md"), in: dir + "/") == [dir + "/file3.md"])
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `the depth is the number of directories a double star goes down`() throws {
            try withTestDirectory { (dir: Swift.String) throws(Glob.Error) in
                unsafe mkdir(dir + "/a", 0o755)
                unsafe mkdir(dir + "/a/b", 0o755)
                for file in ["/0", "/a/1", "/a/b/2"] {
                    close(unsafe open(dir + file, O_CREAT | O_WRONLY, 0o644))
                }
                let pattern = try Glob.Pattern("**/[012]")
                let all = [dir + "/0", dir + "/a/1", dir + "/a/b/2"]
                for (depth, count) in [(Cardinal.zero, 1), (1, 2), (2, 3), (Cardinal(UInt.max), 3)] {
                    #expect(try Glob.match(pattern: pattern, in: dir, options: .init(depth: depth)) == Array(all.prefix(count)))
                }
                #expect(try Glob.match(pattern: pattern, in: dir) == all)
                #expect(try Set(Glob.match(pattern: pattern, in: dir, options: .init(depth: 1, ordering: .filesystemOrder))) == Set(all.prefix(2)))
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `matches without an order are the same matches`() throws {
            try withTestDirectory { (dir: Swift.String) throws(Glob.Error) in
                createTestFiles(in: dir)
                let pattern = try Glob.Pattern("*.txt")
                let options = Glob.Options(ordering: .filesystemOrder)
                let expected: Set = [dir + "/file1.txt", dir + "/file2.txt"]
                #expect(try Set(Glob.match(pattern: pattern, in: dir, options: options)) == expected)
                #expect(try Set(Glob.match(include: [pattern], in: dir, options: options)) == expected)
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `a file searched as a directory is an error or skipped`() throws {
            try withTestDirectory { (dir: Swift.String) throws(Glob.Error) in
                createTestFiles(in: dir)
                let pattern = try Glob.Pattern("file1.txt/*")
                #expect(throws: Glob.Error.notDirectory(path: dir + "/file1.txt")) {
                    _ = try Glob.match(pattern: pattern, in: dir)
                }
                #expect(try Glob.match(pattern: pattern, in: dir, options: .init(onError: .skip)).isEmpty)
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `each failure of a directory has its glob error`() {
            let path = Path(Array("/a".utf8).span)
            func error(_ error: ISO.`9945`.Kernel.Directory.Error) -> Glob.Error { .init(from: error, pathView: path.view) }

            #expect(error(.permission) == .accessDenied(path: "/a"))
            #expect(error(.notFound) == .notFound(path: "/a"))
            #expect(error(.notDirectory) == .notDirectory(path: "/a"))
            #expect(error(.tooManyOpenFiles) == .io(path: "/a", category: .tooManyOpenFiles))
            #expect(error(.io) == .io(path: "/a", category: .read))
            #expect(error(.platform(.init(code: .EIO))) == .io(path: "/a", category: .read))
            #expect(error(.closed) == .io(path: "/a", category: .other))
        }

        @Test(.timeLimit(.minutes(1)))
        func `an entry whose type is known is not looked up`() {
            let path = Path(Array("/tmp".utf8).span)
            let unknown = Glob.isDirectory(path.view, type: nil, followSymlinks: false)
            let regular = Glob.isDirectory(path.view, type: .regular, followSymlinks: false)
            let directory = Glob.isDirectory(path.view, type: .directory, followSymlinks: false)
            #expect(unknown)
            #expect(!regular)
            #expect(directory)
        }
    }

    extension Glob.Test.`Edge Case` {
        @Test(.timeLimit(.minutes(1)))
        func `the matches of several patterns are given in order`() throws {
            try withTestDirectory { (dir: Swift.String) throws(Glob.Error) in
                let names = (10..<40).map { dir + "/\($0)" }
                for name in names { close(unsafe open(name, O_CREAT | O_WRONLY, 0o644)) }

                #expect(try Glob.match(include: [Glob.Pattern("*")], in: dir) == names)
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `a double star goes into hidden directories only when asked`() throws {
            try withTestDirectory { (dir: Swift.String) throws(Glob.Error) in
                createTestFiles(in: dir)
                let pattern = try Glob.Pattern("**/*.json")

                #expect(try Glob.match(pattern: pattern, in: dir).isEmpty)
                #expect(try Glob.match(pattern: pattern, in: dir, options: .init(dotfiles: .always)) == [dir + "/.config/settings.json"])
            }
        }
    }

#endif

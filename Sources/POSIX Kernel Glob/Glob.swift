#if Glob
    public import Glob
    internal import ISO_9945_Glob
    internal import ISO_9945_Kernel_Directory
    @_spi(Syscall) internal import ISO_9945_Kernel_File
    public import Path
    public import String

    extension Glob {

        public static func match(
            pattern: Pattern,
            in directory: borrowing Path.Borrowed,
            options: Options = .init(),
            body: (Swift.String) -> Void
        ) throws(Error) {
            let root = Path(directory.span)
            let texts = pattern.raw.split(separator: "/", omittingEmptySubsequences: false)
            guard texts.count == pattern.segments.count else {
                throw .invalidPattern(pattern: pattern.raw, position: 0, reason: .unexpectedEnd)
            }
            let steps = zip(pattern.segments, texts).map { Step(segment: $0, text: Swift.String($1)) }

            if options.ordering == .deterministic {
                var results: [Swift.String] = []
                try matchSteps(
                    steps[...],
                    currentPath: root,
                    depth: options.depth.map { Int(clamping: $0) },
                    options: options
                ) { results.append($0) }

                results.sort()
                for result in results {
                    body(result)
                }
            } else {
                try matchSteps(
                    steps[...],
                    currentPath: root,
                    depth: options.depth.map { Int(clamping: $0) },
                    options: options,
                    body: body
                )
            }
        }

        public static func match(
            include: [Pattern],
            excluding: [Pattern] = [],
            in directory: borrowing Path.Borrowed,
            options: Options = .init(),
            body: (Swift.String) -> Void
        ) throws(Error) {
            var allMatches: Set<Swift.String> = []

            for pattern in include {
                try match(pattern: pattern, in: directory, options: options) { path in
                    allMatches.insert(path)
                }
            }

            for pattern in excluding {
                try match(pattern: pattern, in: directory, options: options) { path in
                    allMatches.remove(path)
                }
            }

            if options.ordering == .deterministic {
                for result in allMatches.sorted() {
                    body(result)
                }
            } else {
                for result in allMatches {
                    body(result)
                }
            }
        }

        public static func match(
            pattern: Pattern,
            in directory: borrowing Path.Borrowed,
            options: Options = .init()
        ) throws(Error) -> [Swift.String] {
            var results: [Swift.String] = []
            try match(pattern: pattern, in: directory, options: options) { results.append($0) }
            return results
        }

        public static func match(
            include: [Pattern],
            excluding: [Pattern] = [],
            in directory: borrowing Path.Borrowed,
            options: Options = .init()
        ) throws(Error) -> [Swift.String] {
            var results: [Swift.String] = []
            try match(include: include, excluding: excluding, in: directory, options: options) {
                results.append($0)
            }
            return results
        }
    }

    extension Glob {

        private static func matchSteps(
            _ steps: ArraySlice<Step>,
            currentPath: borrowing Path,
            depth: Int?,
            options: Options,
            body: (Swift.String) -> Void
        ) throws(Error) {
            guard let step = steps.first else {

                body(
                    unsafe Swift.String(
                        cString: UnsafeRawPointer(currentPath.view.pointer).assumingMemoryBound(
                            to: CChar.self
                        )
                    )
                )
                return
            }

            let following = steps.dropFirst()

            switch step.segment {
            case .literal(let name):
                let nextPath = appendPath(currentPath, name)
                if pathExists(nextPath.view) {
                    try matchSteps(
                        following,
                        currentPath: nextPath,
                        depth: depth,
                        options: options,
                        body: body
                    )
                }

            case .pattern:
                let entries = try listDirectory(currentPath.view, options: options)

                var fnmatchFlags: ISO.`9945`.Glob.Fnmatch.Options = [.pathname]
                if options.caseInsensitive { fnmatchFlags.insert(.casefold) }
                if options.dotfiles == .explicit { fnmatchFlags.insert(.period) }

                let matchedEntries: [ISO.`9945`.Kernel.Directory.Entry]
                do throws(Path.String.Conversion.Error) {
                    matchedEntries = try Path.scope(step.text) { segmentView in
                        entries.filter { entry in
                            if shouldSkipEntry(entry, forDoubleStar: false, options: options) {
                                return false
                            }
                            return entry.withName { name in
                                do throws(ISO.`9945`.Glob.Fnmatch.Error) {
                                    return try ISO.`9945`.Glob.fnmatch(pattern: segmentView, name: name, options: fnmatchFlags)
                                } catch {
                                    return false
                                }
                            }
                        }
                    }
                } catch {
                    matchedEntries = []
                }

                for entry in matchedEntries {
                    let nextPath = appendPath(currentPath, entry)
                    try matchSteps(
                        following,
                        currentPath: nextPath,
                        depth: depth,
                        options: options,
                        body: body
                    )
                }

            case .doubleStar:
                try matchSteps(
                    following,
                    currentPath: currentPath,
                    depth: depth,
                    options: options,
                    body: body
                )

                let entries = try listDirectory(currentPath.view, options: options)
                let isDeepest = depth == 0
                let left = depth.flatMap { $0 > 0 ? $0 - 1 : nil }

                for entry in entries {
                    if shouldSkipEntry(entry, forDoubleStar: true, options: options) {
                        continue
                    }

                    let nextPath = appendPath(currentPath, entry)

                    if isDirectory(nextPath.view, type: entry.type, followSymlinks: options.followSymlinks) {
                        if isDeepest { continue }
                        try matchSteps(
                            steps,
                            currentPath: nextPath,
                            depth: left,
                            options: options,
                            body: body
                        )
                    } else if following.isEmpty {
                        body(
                            unsafe Swift.String(
                                cString: UnsafeRawPointer(nextPath.view.pointer).assumingMemoryBound(
                                    to: CChar.self
                                )
                            )
                        )
                    }
                }
            }
        }

        private static func shouldSkipEntry(
            _ entry: ISO.`9945`.Kernel.Directory.Entry,
            forDoubleStar: Bool,
            options: Options
        ) -> Bool {
            let startsWithPeriod = entry.withName { name in
                unsafe Byte(bitPattern: name.pointer[0]) == ASCII.Code.period.byte
            }
            guard startsWithPeriod else { return false }

            switch options.dotfiles {
            case .always:
                return false

            case .never:
                return true

            case .explicit:
                return forDoubleStar
            }
        }
    }

    extension Glob {

        private static func listDirectory(
            _ path: borrowing Path.Borrowed,
            options: Options
        ) throws(Error) -> [ISO.`9945`.Kernel.Directory.Entry] {
            var entries: [ISO.`9945`.Kernel.Directory.Entry] = []
            do throws(ISO.`9945`.Kernel.Directory.Error) {
                let stream = try ISO.`9945`.Kernel.Directory.open(at: path)
                while let entry = try stream.next() {
                    guard !entry.isDotOrDotDot else { continue }
                    entries.append(entry)
                }
            } catch {
                if options.onError != .skip {
                    throw Self.Error(from: error, pathView: path)
                }
            }

            return entries
        }

        private static func pathExists(_ path: borrowing Path.Borrowed) -> Bool {
            do throws(ISO.`9945`.Kernel.File.Stats.Error) {
                _ = try ISO.`9945`.Kernel.File.Stats.get(path: path)
                return true
            } catch {
                return false
            }
        }

        static func isDirectory(
            _ path: borrowing Path.Borrowed,
            type: ISO.`9945`.Kernel.File.Stats.Kind?,
            followSymlinks: Bool
        ) -> Bool {
            guard let type else { return isDirectory(path, followSymlinks: followSymlinks) }
            return type == .directory
        }

        static func isDirectory(_ path: borrowing Path.Borrowed, followSymlinks: Bool) -> Bool {
            let stats: ISO.`9945`.Kernel.File.Stats?
            do throws(ISO.`9945`.Kernel.File.Stats.Error) {
                stats =
                    followSymlinks
                    ? try ISO.`9945`.Kernel.File.Stats.get(path: path)
                    : try ISO.`9945`.Kernel.File.Stats.lget(path: path)
            } catch {
                stats = nil
            }
            return stats?.type == .directory
        }

        private static func appendPath(
            _ base: borrowing Path,
            _ entry: ISO.`9945`.Kernel.Directory.Entry
        ) -> Path {
            let separator = separator(after: base)
            return entry.withName { name in
                Path.joining(base.view, separator: separator, name)
            }
        }

        private static func appendPath(
            _ base: borrowing Path,
            _ component: [Byte]
        ) -> Path {
            let separator = separator(after: base)
            let gap = separator == nil ? 0 : 1
            let baseCount = base.count
            let content = base.content
            return unsafe Path(
                count: Cardinal(UInt(baseCount + gap + component.count)),
                initializingWith: { buffer in
                    for index in content.indices {
                        unsafe buffer[index] = content[index]
                    }
                    if let separator {
                        unsafe buffer[baseCount] = separator
                    }
                    for (index, byte) in component.enumerated() {
                        unsafe buffer[baseCount + gap + index] = byte.bitPattern
                    }
                }
            )
        }

        private static func separator(after base: borrowing Path) -> Path.Char? {
            let count = base.count
            let slant = ASCII.Code.slant.byte.bitPattern
            let endsWithSlant = unsafe count > 0 && base.view.pointer[count - 1] == slant
            return endsWithSlant ? nil : slant
        }
    }
#endif

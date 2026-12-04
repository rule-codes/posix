#if Glob
    internal import ISO_9945_Kernel_Directory
    internal import Glob
    internal import Path

    extension Glob.Error {

        init(from error: ISO.`9945`.Kernel.Directory.Error, pathView: borrowing Path.Borrowed) {
            let path = unsafe Swift.String(
                cString: UnsafeRawPointer(pathView.pointer).assumingMemoryBound(to: CChar.self)
            )
            self.init(from: error, path: path)
        }

        init(from error: ISO.`9945`.Kernel.Directory.Error, path: Swift.String) {
            switch error {
            case .permission:
                self = .accessDenied(path: path)

            case .notFound:
                self = .notFound(path: path)

            case .notDirectory:
                self = .notDirectory(path: path)

            case .tooManyOpenFiles:
                self = .io(path: path, category: .tooManyOpenFiles)

            case .io, .platform:
                self = .io(path: path, category: .read)

            case .closed:
                self = .io(path: path, category: .other)
            }
        }
    }
#endif

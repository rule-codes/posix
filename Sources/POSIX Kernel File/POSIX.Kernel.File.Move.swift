public import ISO_9945_Kernel_File

extension POSIX.Kernel.File {

    public enum Move {}
}

extension POSIX.Kernel.File.Move {

    public typealias Error = ISO.`9945`.Kernel.File.Move.Error
}

extension POSIX.Kernel.File.Move {

    @inlinable
    public static func move(
        from oldPath: borrowing Path.Borrowed,
        to newPath: borrowing Path.Borrowed
    ) throws(ISO.`9945`.Kernel.File.Move.Error) {
        while true {
            do throws(ISO.`9945`.Kernel.File.Move.Error) {
                try ISO.`9945`.Kernel.File.Move.move(from: oldPath, to: newPath)
                return
            } catch {

                if case .platform(let primitiveError) = error,
                    primitiveError.code.isInterrupted
                {
                    continue
                }
                throw error
            }
        }
    }

    @unsafe
    @inlinable
    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: this declaration binds a POSIX call whose C signature takes a pointer; the caller owns that memory and keeps it valid for the call.
    public static func move(
        from oldPath: UnsafePointer<Path.Char>,
        to newPath: UnsafePointer<Path.Char>
    ) throws(ISO.`9945`.Kernel.File.Move.Error) {
        while true {
            do throws(ISO.`9945`.Kernel.File.Move.Error) {
                try unsafe ISO.`9945`.Kernel.File.Move.move(from: oldPath, to: newPath)
                return
            } catch {
                if case .platform(let primitiveError) = error,
                    primitiveError.code.isInterrupted
                {
                    continue
                }
                throw error
            }
        }
    }

    @inlinable
    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: this declaration binds a POSIX call whose C signature takes a pointer; the caller owns that memory and keeps it valid for the call.
    public static func move(
        from oldDescriptor: borrowing ISO.`9945`.Kernel.Descriptor,
        oldPath: UnsafePointer<Path.Char>,
        to newDescriptor: borrowing ISO.`9945`.Kernel.Descriptor,
        newPath: UnsafePointer<Path.Char>
    ) throws(ISO.`9945`.Kernel.File.Move.Error) {
        while true {
            do throws(ISO.`9945`.Kernel.File.Move.Error) {
                try unsafe ISO.`9945`.Kernel.File.Move.move(
                    from: oldDescriptor,
                    oldPath: oldPath,
                    to: newDescriptor,
                    newPath: newPath
                )
                return
            } catch {
                if case .platform(let primitiveError) = error,
                    primitiveError.code.isInterrupted
                {
                    continue
                }
                throw error
            }
        }
    }
}

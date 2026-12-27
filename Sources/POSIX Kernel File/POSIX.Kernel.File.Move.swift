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
        try POSIX.Kernel.uninterrupted { () throws(ISO.`9945`.Kernel.File.Move.Error) in
            try ISO.`9945`.Kernel.File.Move.move(from: oldPath, to: newPath)
        }
    }

    @unsafe
    @inlinable
    public static func move(
        from oldPath: UnsafePointer<Path.Char>,
        to newPath: UnsafePointer<Path.Char>
    ) throws(ISO.`9945`.Kernel.File.Move.Error) {
        try POSIX.Kernel.uninterrupted { () throws(ISO.`9945`.Kernel.File.Move.Error) in
            try unsafe ISO.`9945`.Kernel.File.Move.move(from: oldPath, to: newPath)
        }
    }

    @inlinable
    @unsafe
    public static func move(
        from oldDescriptor: borrowing ISO.`9945`.Kernel.Descriptor,
        oldPath: UnsafePointer<Path.Char>,
        to newDescriptor: borrowing ISO.`9945`.Kernel.Descriptor,
        newPath: UnsafePointer<Path.Char>
    ) throws(ISO.`9945`.Kernel.File.Move.Error) {
        try POSIX.Kernel.uninterrupted { () throws(ISO.`9945`.Kernel.File.Move.Error) in
            try unsafe ISO.`9945`.Kernel.File.Move.move(
                from: oldDescriptor,
                oldPath: oldPath,
                to: newDescriptor,
                newPath: newPath
            )
        }
    }
}

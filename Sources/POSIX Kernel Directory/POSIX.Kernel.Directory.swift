public import ISO_9945_Kernel_Directory

extension POSIX.Kernel {

    public enum Directory: Sendable {}
}

extension POSIX.Kernel.Directory {

    public typealias Error = ISO.`9945`.Kernel.Directory.Error
}

extension POSIX.Kernel.Directory {

    @unsafe
    @inlinable
    public static func open(
        at path: UnsafePointer<Path.Char>
    ) throws(ISO.`9945`.Kernel.Directory.Error) -> ISO.`9945`.Kernel.Directory.Stream {
        try POSIX.Kernel.uninterrupted { () throws(ISO.`9945`.Kernel.Directory.Error) in
            try unsafe ISO.`9945`.Kernel.Directory.open(at: path)
        }
    }

    @inlinable
    public static func open(
        at path: borrowing Path.Borrowed
    ) throws(ISO.`9945`.Kernel.Directory.Error) -> ISO.`9945`.Kernel.Directory.Stream {
        try POSIX.Kernel.uninterrupted { () throws(ISO.`9945`.Kernel.Directory.Error) in
            try ISO.`9945`.Kernel.Directory.open(at: path)
        }
    }
}

extension POSIX.Kernel.Directory {

    public typealias Entry = ISO.`9945`.Kernel.Directory.Entry
}

extension POSIX.Kernel.Directory {

    public typealias Stream = ISO.`9945`.Kernel.Directory.Stream
}

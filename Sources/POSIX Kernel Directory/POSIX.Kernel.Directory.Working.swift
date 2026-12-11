public import ISO_9945_Kernel_Directory

extension POSIX.Kernel.Directory {

    public enum Working: Sendable {}
}

extension POSIX.Kernel.Directory.Working {

    public typealias Error = ISO.`9945`.Kernel.Directory.Working.Error
}

extension POSIX.Kernel.Directory.Working {

    @inlinable
    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: this declaration binds a POSIX call whose C signature takes a pointer; the caller owns that memory and keeps it valid for the call.
    public static func current(
        into buffer: UnsafeMutableBufferPointer<CChar>
    ) throws(ISO.`9945`.Kernel.Directory.Working.Error) -> Cardinal {
        try unsafe ISO.`9945`.Kernel.Directory.Working.current(into: buffer)
    }

    @inlinable
    public static func current<R: ~Copyable>(
        bytes body: (Swift.Span<Path.Char>) -> R
    ) throws(ISO.`9945`.Kernel.Directory.Working.Error) -> R {
        try ISO.`9945`.Kernel.Directory.Working.withCurrentBytes(body)
    }

    @inlinable
    public static func current<R: ~Copyable>(
        string body: (borrowing String.Borrowed) -> R
    ) throws(ISO.`9945`.Kernel.Directory.Working.Error) -> R {
        try ISO.`9945`.Kernel.Directory.Working.withCurrent(body)
    }

    @inlinable
    public static func current() throws(ISO.`9945`.Kernel.Directory.Working.Error) -> String {
        try ISO.`9945`.Kernel.Directory.Working.current()
    }
}

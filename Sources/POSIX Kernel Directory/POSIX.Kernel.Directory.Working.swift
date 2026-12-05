public import ISO_9945_Kernel_Directory

extension POSIX.Kernel.Directory {

    public enum Working: Sendable {}
}

extension POSIX.Kernel.Directory.Working {

    public typealias Error = ISO.`9945`.Kernel.Directory.Working.Error
}

extension POSIX.Kernel.Directory.Working {

    @inlinable
    public static func current(
        into buffer: UnsafeMutableBufferPointer<CChar>
    ) throws(ISO.`9945`.Kernel.Directory.Working.Error) -> Int {
        try unsafe Int(clamping: ISO.`9945`.Kernel.Directory.Working.current(into: buffer))
    }

    /// Calls `body` with the bytes of the working directory's path.
    @inlinable
    public static func current<R: ~Copyable>(
        bytes body: (Swift.Span<Path.Char>) -> R
    ) throws(ISO.`9945`.Kernel.Directory.Working.Error) -> R {
        try ISO.`9945`.Kernel.Directory.Working.withCurrentBytes(body)
    }

    /// Calls `body` with the working directory's path, borrowed as a string.
    @inlinable
    public static func current<R: ~Copyable>(
        string body: (borrowing String.Borrowed) -> R
    ) throws(ISO.`9945`.Kernel.Directory.Working.Error) -> R {
        try ISO.`9945`.Kernel.Directory.Working.withCurrent(body)
    }

    @available(*, deprecated, renamed: "current(bytes:)")
    @inlinable
    public static func withCurrentBytes<R: ~Copyable>(
        _ body: (Swift.Span<Path.Char>) -> R
    ) throws(ISO.`9945`.Kernel.Directory.Working.Error) -> R {
        try current(bytes: body)
    }

    @available(*, deprecated, renamed: "current(string:)")
    @inlinable
    public static func withCurrent<R: ~Copyable>(
        _ body: (borrowing String.Borrowed) -> R
    ) throws(ISO.`9945`.Kernel.Directory.Working.Error) -> R {
        try current(string: body)
    }

    @inlinable
    public static func current() throws(ISO.`9945`.Kernel.Directory.Working.Error) -> String {
        try ISO.`9945`.Kernel.Directory.Working.current()
    }
}

public import ISO_9945_Kernel_File

extension POSIX.Kernel.Link {

    public enum Symbolic {}
}

extension POSIX.Kernel.Link.Symbolic {

    public typealias Error = ISO.`9945`.Kernel.Link.Symbolic.Error
}

extension POSIX.Kernel.Link.Symbolic {

    @inlinable
    public static func create(
        target: borrowing Path.Borrowed,
        at linkPath: borrowing Path.Borrowed
    ) throws(ISO.`9945`.Kernel.Link.Symbolic.Error) {
        try ISO.`9945`.Kernel.Link.Symbolic.create(target: target, at: linkPath)
    }

    /// Calls `body` with the bytes of the link's target.
    @inlinable
    public static func target<R: ~Copyable>(
        at path: borrowing Path.Borrowed,
        bytes body: (Swift.Span<Path.Char>) -> R
    ) throws(ISO.`9945`.Kernel.Link.Symbolic.Error) -> R {
        try ISO.`9945`.Kernel.Link.Symbolic.withTargetBytes(at: path, body)
    }

    /// Calls `body` with the link's target, borrowed as a string.
    @inlinable
    public static func target<R: ~Copyable>(
        at path: borrowing Path.Borrowed,
        string body: (borrowing String.Borrowed) -> R
    ) throws(ISO.`9945`.Kernel.Link.Symbolic.Error) -> R {
        try ISO.`9945`.Kernel.Link.Symbolic.withTarget(at: path, body)
    }

    /// The link's target.
    @inlinable
    public static func target(
        at path: borrowing Path.Borrowed
    ) throws(ISO.`9945`.Kernel.Link.Symbolic.Error) -> String {
        try ISO.`9945`.Kernel.Link.Symbolic.readTarget(at: path)
    }

    @available(*, deprecated, renamed: "target(at:bytes:)")
    @inlinable
    public static func withTargetBytes<R: ~Copyable>(
        at path: borrowing Path.Borrowed,
        _ body: (Swift.Span<Path.Char>) -> R
    ) throws(ISO.`9945`.Kernel.Link.Symbolic.Error) -> R {
        try target(at: path, bytes: body)
    }

    @available(*, deprecated, renamed: "target(at:string:)")
    @inlinable
    public static func withTarget<R: ~Copyable>(
        at path: borrowing Path.Borrowed,
        _ body: (borrowing String.Borrowed) -> R
    ) throws(ISO.`9945`.Kernel.Link.Symbolic.Error) -> R {
        try target(at: path, string: body)
    }

    @available(*, deprecated, renamed: "target(at:)")
    @inlinable
    public static func readTarget(
        at path: borrowing Path.Borrowed
    ) throws(ISO.`9945`.Kernel.Link.Symbolic.Error) -> String {
        try target(at: path)
    }
}

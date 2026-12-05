public import ISO_9945_Kernel_Environment

extension POSIX.Kernel {

    public enum Environment: Sendable {}
}

extension POSIX.Kernel.Environment {

    public typealias Error = ISO.`9945`.Kernel.Environment.Error

    public typealias Entry = ISO.`9945`.Kernel.Environment.Entry

    public typealias Entries = ISO.`9945`.Kernel.Environment.Entries
}

extension POSIX.Kernel.Environment {

    @inlinable
    @_lifetime(immortal)
    public static func entries() -> ISO.`9945`.Kernel.Environment.Entries {
        ISO.`9945`.Kernel.Environment.entries()
    }

    /// Calls `body` with the bytes of the variable's value; `nil` when the variable is not set.
    @inlinable
    public static func get<R: ~Copyable>(
        _ name: UnsafePointer<String.Char>,
        bytes body: (Swift.Span<String.Char>) -> R
    ) -> R? {
        unsafe ISO.`9945`.Kernel.Environment.withValueBytes(name, body)
    }

    /// Calls `body` with the variable's value, borrowed as a string; `nil` when the variable is not set.
    @inlinable
    public static func get<R: ~Copyable>(
        _ name: UnsafePointer<String.Char>,
        string body: (borrowing String.Borrowed) -> R
    ) -> R? {
        unsafe ISO.`9945`.Kernel.Environment.withValue(name, body)
    }

    @available(*, deprecated, renamed: "get(_:bytes:)")
    @inlinable
    public static func withValueBytes<R: ~Copyable>(
        _ name: UnsafePointer<String.Char>,
        _ body: (Swift.Span<String.Char>) -> R
    ) -> R? {
        unsafe get(name, bytes: body)
    }

    @available(*, deprecated, renamed: "get(_:string:)")
    @inlinable
    public static func withValue<R: ~Copyable>(
        _ name: UnsafePointer<String.Char>,
        _ body: (borrowing String.Borrowed) -> R
    ) -> R? {
        unsafe get(name, string: body)
    }

    @inlinable
    public static func get(_ name: UnsafePointer<String.Char>) -> String? {
        unsafe ISO.`9945`.Kernel.Environment.get(name)
    }

    /// Sets the variable; an existing value is replaced, or kept when `existing` is `.kept`.
    @inlinable
    public static func set(
        _ name: UnsafePointer<String.Char>,
        to value: UnsafePointer<String.Char>,
        existing: Existing = .replaced
    ) throws(ISO.`9945`.Kernel.Environment.Error) {
        try unsafe ISO.`9945`.Kernel.Environment.set(name, to: value, existing: existing == .replaced ? .replaced : .kept)
    }

    @available(*, deprecated, message: "rewrite: set($0, to: $1, existing: $2 ? .replaced : .kept)")
    @inlinable
    public static func set(
        _ name: UnsafePointer<String.Char>,
        to value: UnsafePointer<String.Char>,
        overwrite: Bool
    ) throws(ISO.`9945`.Kernel.Environment.Error) {
        try unsafe set(name, to: value, existing: overwrite ? .replaced : .kept)
    }

    @inlinable
    public static func unset(
        _ name: UnsafePointer<String.Char>
    ) throws(ISO.`9945`.Kernel.Environment.Error) {
        try unsafe ISO.`9945`.Kernel.Environment.unset(name)
    }
}

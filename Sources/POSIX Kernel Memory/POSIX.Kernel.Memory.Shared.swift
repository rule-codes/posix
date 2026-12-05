public import ISO_9945_Kernel_Memory

extension POSIX.Kernel.Memory {

    public enum Shared: Sendable {}
}

extension POSIX.Kernel.Memory.Shared {

    public typealias Error = Memory.Shared.Error

    public typealias Access = Memory.Shared.Access

    public typealias Options = Memory.Shared.Options
}

extension POSIX.Kernel.Memory.Shared {

    @unsafe
    @inlinable
    public static func open(
        name: UnsafePointer<CChar>,
        access: Memory.Shared.Access,
        permissions: ISO.`9945`.Kernel.File.Permissions = .ownerReadWrite,
        options: Memory.Shared.Options = []
    ) throws(Memory.Shared.Error) -> ISO.`9945`.Kernel.Descriptor {
        try unsafe Memory.Shared.open(
            name: name,
            access: access,
            options: options,
            permissions: permissions
        )
    }

    @available(*, deprecated, message: "rewrite: open(name: $0, access: $1, permissions: $3, options: $2)")
    @unsafe
    @inlinable
    public static func open(
        name: UnsafePointer<CChar>,
        access: Memory.Shared.Access,
        options: Memory.Shared.Options,
        permissions: ISO.`9945`.Kernel.File.Permissions
    ) throws(Memory.Shared.Error) -> ISO.`9945`.Kernel.Descriptor {
        try unsafe open(name: name, access: access, permissions: permissions, options: options)
    }

    @unsafe
    @inlinable
    public static func unlink(name: UnsafePointer<CChar>) throws(Memory.Shared.Error) {
        try unsafe Memory.Shared.unlink(name: name)
    }
}

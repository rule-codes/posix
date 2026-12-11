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
    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: this declaration binds a POSIX call whose C signature takes a pointer; the caller owns that memory and keeps it valid for the call.
    public static func open(
        name: UnsafePointer<CChar>,
        access: Memory.Shared.Access,
        permissions: ISO.`9945`.Kernel.File.Permissions = .ownerReadWrite,
        options: Memory.Shared.Options = []
    ) throws(Memory.Shared.Error) -> ISO.`9945`.Kernel.Descriptor {
        try unsafe Memory.Shared.open(
            name: name,
            access: access,
            permissions: permissions,
            options: options
        )
    }

    @unsafe
    @inlinable
    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: this declaration binds a POSIX call whose C signature takes a pointer; the caller owns that memory and keeps it valid for the call.
    public static func unlink(name: UnsafePointer<CChar>) throws(Memory.Shared.Error) {
        try unsafe Memory.Shared.unlink(name: name)
    }
}

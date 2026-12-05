public import ISO_9945_Kernel_File

extension POSIX.Kernel.File {

    public enum Times {}
}

extension POSIX.Kernel.File.Times {

    public typealias Error = ISO.`9945`.Kernel.File.Times.Error
}

extension POSIX.Kernel.File.Times {

    /// Sets the times of the file at `path`; of the link itself when `symbolicLink` is `.unfollowed`.
    @inlinable
    public static func set(
        access accessTime: ISO.`9945`.Kernel.Time,
        modification modificationTime: ISO.`9945`.Kernel.Time,
        at path: borrowing Path.Borrowed,
        symbolicLink: POSIX.Kernel.Link.Symbolic.Following = .followed
    ) throws(ISO.`9945`.Kernel.File.Times.Error) {
        try ISO.`9945`.Kernel.File.Times.set(
            access: accessTime,
            modification: modificationTime,
            at: path,
            followSymlinks: symbolicLink == .followed
        )
    }

    @available(*, deprecated, message: "rewrite: set(access: $0, modification: $1, at: $2, symbolicLink: $3 ? .followed : .unfollowed)")
    @inlinable
    public static func set(
        access accessTime: ISO.`9945`.Kernel.Time,
        modification modificationTime: ISO.`9945`.Kernel.Time,
        at path: borrowing Path.Borrowed,
        followSymlinks: Bool
    ) throws(ISO.`9945`.Kernel.File.Times.Error) {
        try set(
            access: accessTime,
            modification: modificationTime,
            at: path,
            symbolicLink: followSymlinks ? .followed : .unfollowed
        )
    }

    @inlinable
    public static func set(
        access accessTime: ISO.`9945`.Kernel.Time,
        modification modificationTime: ISO.`9945`.Kernel.Time,
        on descriptor: borrowing ISO.`9945`.Kernel.Descriptor
    ) throws(ISO.`9945`.Kernel.File.Times.Error) {
        try ISO.`9945`.Kernel.File.Times.set(
            access: accessTime,
            modification: modificationTime,
            on: descriptor
        )
    }
}

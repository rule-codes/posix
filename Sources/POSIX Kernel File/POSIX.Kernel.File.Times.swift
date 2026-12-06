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
        access accessTime: Time.Instant,
        modification modificationTime: Time.Instant,
        at path: borrowing Path.Borrowed,
        symbolicLink: POSIX.Kernel.Link.Symbolic.Following = .followed
    ) throws(ISO.`9945`.Kernel.File.Times.Error) {
        try ISO.`9945`.Kernel.File.Times.set(access: accessTime, modification: modificationTime, at: path, symbolicLink: symbolicLink == .followed ? .followed : .unfollowed)
    }

    @inlinable
    public static func set(
        access accessTime: Time.Instant,
        modification modificationTime: Time.Instant,
        on descriptor: borrowing ISO.`9945`.Kernel.Descriptor
    ) throws(ISO.`9945`.Kernel.File.Times.Error) {
        try ISO.`9945`.Kernel.File.Times.set(
            access: accessTime,
            modification: modificationTime,
            on: descriptor
        )
    }
}

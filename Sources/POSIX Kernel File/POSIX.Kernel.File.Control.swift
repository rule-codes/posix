public import ISO_9945_Kernel_File

extension POSIX.Kernel.File {

    public enum Control {}
}

extension POSIX.Kernel.File.Control {

    public typealias Error = ISO.`9945`.Kernel.File.Control.Error
}

extension POSIX.Kernel.File.Control {

    /// Sets or clears `O_NONBLOCK` on the descriptor.
    @inlinable
    public static func set(
        _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
        blocking: Blocking
    ) throws(ISO.`9945`.Kernel.File.Control.Error) {
        switch blocking {
        case .enabled:
            try ISO.`9945`.Kernel.File.Control.setBlocking(descriptor)

        case .disabled:
            try ISO.`9945`.Kernel.File.Control.setNonBlocking(descriptor)
        }
    }

    @available(*, deprecated, message: "rewrite: set($0, blocking: .disabled)")
    @inlinable
    public static func setNonBlocking(
        _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor
    ) throws(ISO.`9945`.Kernel.File.Control.Error) {
        try set(descriptor, blocking: .disabled)
    }

    @available(*, deprecated, message: "rewrite: set($0, blocking: .enabled)")
    @inlinable
    public static func setBlocking(
        _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor
    ) throws(ISO.`9945`.Kernel.File.Control.Error) {
        try set(descriptor, blocking: .enabled)
    }
}

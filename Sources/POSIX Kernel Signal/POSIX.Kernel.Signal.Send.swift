public import ISO_9945_Kernel_Signal

extension POSIX.Kernel.Signal {

    public enum Send: Sendable {}
}

extension POSIX.Kernel.Signal.Send {

    @inlinable
    public static func to(
        _ signal: ISO.`9945`.Kernel.Signal.Number,
        process: ISO.`9945`.Kernel.Process.ID
    ) throws(ISO.`9945`.Kernel.Signal.Error) {
        try ISO.`9945`.Kernel.Signal.Send.toProcess(signal, pid: process)
    }

    @inlinable
    public static func to(
        _ signal: ISO.`9945`.Kernel.Signal.Number,
        group: ISO.`9945`.Kernel.Process.Group.ID
    ) throws(ISO.`9945`.Kernel.Signal.Error) {
        try ISO.`9945`.Kernel.Signal.Send.toGroup(signal, pgid: group)
    }

    @inlinable
    public static func raise(
        _ signal: ISO.`9945`.Kernel.Signal.Number
    ) throws(ISO.`9945`.Kernel.Signal.Error) {
        try ISO.`9945`.Kernel.Signal.Send.toSelf(signal)
    }
}

public import ISO_9945_Kernel_Signal

extension POSIX.Kernel.Signal {

    public enum Send: Sendable {}
}

extension POSIX.Kernel.Signal.Send {

    /// Sends `signal` to a process: `kill`.
    @inlinable
    public static func to(
        _ signal: ISO.`9945`.Kernel.Signal.Number,
        process: ISO.`9945`.Kernel.Process.ID
    ) throws(ISO.`9945`.Kernel.Signal.Error) {
        try ISO.`9945`.Kernel.Signal.Send.toProcess(signal, pid: process)
    }

    /// Sends `signal` to every process of a process group: `killpg`.
    @inlinable
    public static func to(
        _ signal: ISO.`9945`.Kernel.Signal.Number,
        group: ISO.`9945`.Kernel.Process.Group.ID
    ) throws(ISO.`9945`.Kernel.Signal.Error) {
        try ISO.`9945`.Kernel.Signal.Send.toGroup(signal, pgid: group)
    }

    /// Sends `signal` to the calling thread: `raise`.
    @inlinable
    public static func raise(
        _ signal: ISO.`9945`.Kernel.Signal.Number
    ) throws(ISO.`9945`.Kernel.Signal.Error) {
        try ISO.`9945`.Kernel.Signal.Send.toSelf(signal)
    }

    @available(*, deprecated, renamed: "to(_:process:)")
    @inlinable
    public static func toProcess(
        _ signal: ISO.`9945`.Kernel.Signal.Number,
        pid: ISO.`9945`.Kernel.Process.ID
    ) throws(ISO.`9945`.Kernel.Signal.Error) {
        try to(signal, process: pid)
    }

    @available(*, deprecated, renamed: "raise(_:)")
    @inlinable
    public static func toSelf(
        _ signal: ISO.`9945`.Kernel.Signal.Number
    ) throws(ISO.`9945`.Kernel.Signal.Error) {
        try raise(signal)
    }

    @available(*, deprecated, renamed: "to(_:group:)")
    @inlinable
    public static func toGroup(
        _ signal: ISO.`9945`.Kernel.Signal.Number,
        pgid: ISO.`9945`.Kernel.Process.Group.ID
    ) throws(ISO.`9945`.Kernel.Signal.Error) {
        try to(signal, group: pgid)
    }
}

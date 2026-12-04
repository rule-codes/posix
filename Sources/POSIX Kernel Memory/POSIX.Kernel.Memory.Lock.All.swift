public import ISO_9945_Kernel_Memory

extension POSIX.Kernel.Memory.Lock {

    /// Every page of the process's address space: `mlockall` and `munlockall`.
    public enum All: Sendable {}
}

extension POSIX.Kernel.Memory.Lock.All {

    public typealias Options = Memory.Lock.All.Options
}

extension POSIX.Kernel.Memory.Lock.All {

    @inlinable
    public static func lock(_ options: Memory.Lock.All.Options) throws(Memory.Lock.Error) {
        try Memory.Lock.lockAll(options)
    }

    @inlinable
    public static func unlock() throws(Memory.Lock.Error) {
        try Memory.Lock.unlockAll()
    }
}

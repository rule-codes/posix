public import ISO_9945_Kernel_Memory

extension POSIX.Kernel.Memory {

    public enum Lock: Sendable {}
}

extension POSIX.Kernel.Memory.Lock {

    public typealias Error = Memory.Lock.Error
}

extension POSIX.Kernel.Memory.Lock {

    @unsafe
    @inlinable
    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: this declaration binds a POSIX call whose C signature takes a pointer; the caller owns that memory and keeps it valid for the call.
    public static func lock(
        address: UnsafeRawPointer,
        length: Memory.Address.Count
    ) throws(Memory.Lock.Error) {
        try unsafe Memory.Lock.lock(address: address, length: length)
    }

    @unsafe
    @inlinable
    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: this declaration binds a POSIX call whose C signature takes a pointer; the caller owns that memory and keeps it valid for the call.
    public static func unlock(
        address: UnsafeRawPointer,
        length: Memory.Address.Count
    ) throws(Memory.Lock.Error) {
        try unsafe Memory.Lock.unlock(address: address, length: length)
    }
}

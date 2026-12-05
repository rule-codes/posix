public import ISO_9945_Kernel_Memory

extension POSIX.Kernel.Memory.Map {

    public enum Anonymous {}
}

extension POSIX.Kernel.Memory.Map.Anonymous {

    public static func map(
        length: Memory.Address.Count,
        protection: Memory.Map.Protection = [.read, .write],
        sharing: Memory.Map.Sharing = .private
    ) throws(Memory.Map.Error) -> Memory.Map.Region {
        try Memory.Map.Anonymous.map(length: length, protection: protection, sharing: sharing == .shared ? .shared : .private)
    }

    @available(*, deprecated, message: "rewrite: map(length: $0, protection: $1, sharing: $2 ? .shared : .private)")
    public static func map(
        length: Memory.Address.Count,
        protection: Memory.Map.Protection = [.read, .write],
        shared: Bool
    ) throws(Memory.Map.Error) -> Memory.Map.Region {
        try map(length: length, protection: protection, sharing: shared ? .shared : .private)
    }
}

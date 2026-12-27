import ISO_9945_Kernel_Thread

extension POSIX.Kernel {

    public enum Thread: Sendable {}
}

extension POSIX.Kernel.Thread {

    public typealias Attributes = ISO.`9945`.Kernel.Thread.Attributes
}

extension POSIX.Kernel.Thread {

    public typealias Condition = ISO.`9945`.Kernel.Thread.Condition
}

extension POSIX.Kernel.Thread {

    public typealias Error = ISO.`9945`.Kernel.Thread.Error
}

extension POSIX.Kernel.Thread {

    public typealias Handle = ISO.`9945`.Kernel.Thread.Handle
}

extension POSIX.Kernel.Thread {

    public typealias Key = ISO.`9945`.Kernel.Thread.Key
}

extension POSIX.Kernel.Thread {

    public typealias Mutex = ISO.`9945`.Kernel.Thread.Mutex
}

extension POSIX.Kernel.Thread {

    public typealias Scheduling = ISO.`9945`.Kernel.Thread.Scheduling
}

extension POSIX.Kernel.Thread {

    @inlinable
    public static func create(
        _ attributes: ISO.`9945`.Kernel.Thread.Attributes = ISO.`9945`.Kernel.Thread.Attributes(),
        _ body: @escaping @Sendable () -> Void
    ) throws(ISO.`9945`.Kernel.Thread.Error) -> ISO.`9945`.Kernel.Thread.Handle {
        try ISO.`9945`.Kernel.Thread.create(attributes, body)
    }
}

extension POSIX.Kernel.Thread {

    public static func sleep(_ duration: Swift.Duration) {
        sleep(duration) { ISO.`9945`.Kernel.Thread.sleep($0) }
    }

    package static func sleep(_ duration: Swift.Duration, by call: (Swift.Duration) -> Swift.Duration?) {
        var remaining = duration
        while let unslept = call(remaining) {
            remaining = unslept
        }
    }
}

extension POSIX.Kernel.Thread {

    @inlinable
    public static func yield() {
        ISO.`9945`.Kernel.Thread.yield()
    }
}

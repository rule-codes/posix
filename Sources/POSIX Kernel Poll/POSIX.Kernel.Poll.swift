public import ISO_9945_Kernel_Clock
public import ISO_9945_Kernel_Poll

extension POSIX.Kernel {

    public enum Poll: Sendable {}
}

extension POSIX.Kernel.Poll {

    public typealias Events = ISO.`9945`.Kernel.Poll.Events

    public typealias Entry = ISO.`9945`.Kernel.Poll.Entry
}

extension POSIX.Kernel.Poll {

    @inlinable
    public static func poll(
        _ entries: inout [ISO.`9945`.Kernel.Poll.Entry],
        timeout: Int32
    ) throws(Error::Error) -> Cardinal {
        try poll(
            timeout: timeout,
            now: { Clock.Monotonic.now.offset },
            by: { (remaining: Int32) throws(Error::Error) in
                try ISO.`9945`.Kernel.Poll.poll(&entries, timeout: remaining)
            }
        )
    }

    @inlinable
    package static func poll(
        timeout: Int32,
        now: () -> Duration,
        by call: (Int32) throws(Error::Error) -> Cardinal
    ) throws(Error::Error) -> Cardinal {
        guard timeout > 0 else {
            return try POSIX.Kernel.uninterrupted { () throws(Error::Error) in try call(timeout) }
        }

        let start = now()
        var remaining = timeout
        while true {
            do throws(Error::Error) {
                return try call(remaining)
            } catch  where error.isInterrupted {
                let elapsed = max(.zero, now() - start)
                guard elapsed < .milliseconds(timeout) else { return .zero }
                remaining = timeout - Int32(elapsed / .milliseconds(1))
            }
        }
    }
}

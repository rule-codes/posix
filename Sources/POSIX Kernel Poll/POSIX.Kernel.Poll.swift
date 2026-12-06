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

        guard timeout > 0 else {
            while true {
                do throws(Error::Error) {
                    return Cardinal(UInt(try ISO.`9945`.Kernel.Poll.poll(&entries, timeout: timeout)))
                } catch  where error.code.isInterrupted {
                    continue
                }
            }
        }

        let start = Clock.Continuous.now
        var remaining = timeout
        while true {
            do throws(Error::Error) {
                return Cardinal(UInt(try ISO.`9945`.Kernel.Poll.poll(&entries, timeout: remaining)))
            } catch  where error.code.isInterrupted {
                let elapsedMilliseconds = UInt64((Clock.Continuous.now.offset - start.offset) / .milliseconds(1))
                guard elapsedMilliseconds < UInt64(timeout) else {
                    return .zero
                }
                remaining = timeout - Int32(elapsedMilliseconds)
            }
        }
    }
}

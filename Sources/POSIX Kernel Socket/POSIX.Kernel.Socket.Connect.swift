@_spi(Syscall) public import ISO_9945_Kernel_Poll
@_spi(Syscall) public import ISO_9945_Kernel_Socket

extension POSIX.Kernel.Socket {

    public enum Connect {}
}

extension POSIX.Kernel.Socket.Connect {

    public static func start(
        _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
        address: ISO.`9945`.Kernel.Socket.Address.Storage,
        length: ISO.`9945`.Kernel.Socket.Address.Length
    ) throws(ISO.`9945`.Kernel.Socket.Error) -> Start {
        do throws(ISO.`9945`.Kernel.Socket.Error) {
            try ISO.`9945`.Kernel.Socket.Connect.connect(descriptor, address: address, length: length)
            return .connected
        } catch  where error.code.isInProgress || error.code.isInterrupted {
            return .pending
        }
    }

    public static func finish(
        _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor
    ) throws(ISO.`9945`.Kernel.Socket.Error) {
        let code = try ISO.`9945`.Kernel.Socket.getError(descriptor)
        guard code == .posix(0) else {
            throw ISO.`9945`.Kernel.Socket.Error(code: code)
        }
    }

    /// Waits until the descriptor is writable, then throws the connection's error, if any.
    public static func wait(
        _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor
    ) throws(ISO.`9945`.Kernel.Socket.Error) {
        var entries = [ISO.`9945`.Kernel.Poll.Entry(descriptor, requested: .output)]

        while true {
            do throws(Error::Error) {
                let ready = try ISO.`9945`.Kernel.Poll.poll(&entries, timeout: -1)
                if ready > 0 { break }
            } catch  where error.code.isInterrupted {
                continue
            } catch {
                throw .platform(error)
            }
        }

        let code = try ISO.`9945`.Kernel.Socket.getError(descriptor)
        guard code == .posix(0) else {
            throw .platform(Error::Error(code: code))
        }
    }

    @available(*, deprecated, renamed: "wait(_:)")
    public static func awaitCompletion(
        _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor
    ) throws(ISO.`9945`.Kernel.Socket.Error) {
        try wait(descriptor)
    }
}

extension POSIX.Kernel.Socket.Connect {

    public static func connect(
        _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
        address: ISO.`9945`.Kernel.Socket.Address.Storage,
        length: ISO.`9945`.Kernel.Socket.Address.Length
    ) throws(ISO.`9945`.Kernel.Socket.Error) {
        do throws(ISO.`9945`.Kernel.Socket.Error) {
            try ISO.`9945`.Kernel.Socket.Connect.connect(descriptor, address: address, length: length)
        } catch  where error.code.isInterrupted {
            try wait(descriptor)
        }
    }

    public static func connect(
        _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
        address: ISO.`9945`.Kernel.Socket.Address.IPv4
    ) throws(ISO.`9945`.Kernel.Socket.Error) {
        do throws(ISO.`9945`.Kernel.Socket.Error) {
            try ISO.`9945`.Kernel.Socket.Connect.connect(descriptor, address: address)
        } catch  where error.code.isInterrupted {
            try wait(descriptor)
        }
    }

    public static func connect(
        _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
        address: ISO.`9945`.Kernel.Socket.Address.IPv6
    ) throws(ISO.`9945`.Kernel.Socket.Error) {
        do throws(ISO.`9945`.Kernel.Socket.Error) {
            try ISO.`9945`.Kernel.Socket.Connect.connect(descriptor, address: address)
        } catch  where error.code.isInterrupted {
            try wait(descriptor)
        }
    }

    public static func connect(
        _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
        address: ISO.`9945`.Kernel.Socket.Address.Unix
    ) throws(ISO.`9945`.Kernel.Socket.Error) {
        do throws(ISO.`9945`.Kernel.Socket.Error) {
            try ISO.`9945`.Kernel.Socket.Connect.connect(descriptor, address: address)
        } catch  where error.code.isInterrupted {
            try wait(descriptor)
        }
    }
}

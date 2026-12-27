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

    public static func wait(
        _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor
    ) throws(ISO.`9945`.Kernel.Socket.Error) {
        var entries = [ISO.`9945`.Kernel.Poll.Entry(descriptor, requested: .output)]
        do throws(Error::Error) {
            _ = try POSIX.Kernel.uninterrupted { () throws(Error::Error) in
                try ISO.`9945`.Kernel.Poll.poll(&entries, timeout: -1)
            }
        } catch {
            throw .platform(error)
        }
        try finish(descriptor)
    }

    package static func connect(
        _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
        by call: () throws(ISO.`9945`.Kernel.Socket.Error) -> Void
    ) throws(ISO.`9945`.Kernel.Socket.Error) {
        do throws(ISO.`9945`.Kernel.Socket.Error) {
            try call()
        } catch  where error.isInterrupted {
            try wait(descriptor)
        }
    }
}

extension POSIX.Kernel.Socket.Connect {

    public static func connect(
        _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
        address: ISO.`9945`.Kernel.Socket.Address.Storage,
        length: ISO.`9945`.Kernel.Socket.Address.Length
    ) throws(ISO.`9945`.Kernel.Socket.Error) {
        try connect(descriptor) { () throws(ISO.`9945`.Kernel.Socket.Error) in
            try ISO.`9945`.Kernel.Socket.Connect.connect(descriptor, address: address, length: length)
        }
    }

    public static func connect(
        _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
        address: ISO.`9945`.Kernel.Socket.Address.IPv4
    ) throws(ISO.`9945`.Kernel.Socket.Error) {
        try connect(descriptor) { () throws(ISO.`9945`.Kernel.Socket.Error) in
            try ISO.`9945`.Kernel.Socket.Connect.connect(descriptor, address: address)
        }
    }

    public static func connect(
        _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
        address: ISO.`9945`.Kernel.Socket.Address.IPv6
    ) throws(ISO.`9945`.Kernel.Socket.Error) {
        try connect(descriptor) { () throws(ISO.`9945`.Kernel.Socket.Error) in
            try ISO.`9945`.Kernel.Socket.Connect.connect(descriptor, address: address)
        }
    }

    public static func connect(
        _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
        address: ISO.`9945`.Kernel.Socket.Address.Unix
    ) throws(ISO.`9945`.Kernel.Socket.Error) {
        try connect(descriptor) { () throws(ISO.`9945`.Kernel.Socket.Error) in
            try ISO.`9945`.Kernel.Socket.Connect.connect(descriptor, address: address)
        }
    }
}

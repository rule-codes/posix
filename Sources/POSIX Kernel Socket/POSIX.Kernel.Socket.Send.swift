public import ISO_9945_Kernel_Socket

extension POSIX.Kernel.Socket {

    public enum Send {}
}

extension POSIX.Kernel.Socket.Send {

    public static func send(
        _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
        from span: Swift.Span<Byte>,
        options: ISO.`9945`.Kernel.Socket.Message.Options = []
    ) throws(ISO.`9945`.Kernel.Socket.Error) -> Int {
        while true {
            do throws(ISO.`9945`.Kernel.Socket.Error) {
                return try ISO.`9945`.Kernel.Socket.Send.send(
                    descriptor,
                    from: span,
                    options: options
                )
            } catch  where error.code.isInterrupted {
                continue
            }
        }
    }

    public static func to(
        _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
        from span: Swift.Span<Byte>,
        address: ISO.`9945`.Kernel.Socket.Address.Storage,
        addressLength: ISO.`9945`.Kernel.Socket.Address.Length,
        options: ISO.`9945`.Kernel.Socket.Message.Options = []
    ) throws(ISO.`9945`.Kernel.Socket.Error) -> Int {
        while true {
            do throws(ISO.`9945`.Kernel.Socket.Error) {
                return try ISO.`9945`.Kernel.Socket.Send.to(
                    descriptor,
                    from: span,
                    options: options,
                    address: address,
                    addressLength: addressLength
                )
            } catch  where error.code.isInterrupted {
                continue
            }
        }
    }

    @available(*, deprecated, message: "rewrite: to($0, from: $1, address: $3, addressLength: $4, options: $2)")
    public static func to(
        _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
        from span: Swift.Span<Byte>,
        options: ISO.`9945`.Kernel.Socket.Message.Options,
        address: ISO.`9945`.Kernel.Socket.Address.Storage,
        addressLength: ISO.`9945`.Kernel.Socket.Address.Length
    ) throws(ISO.`9945`.Kernel.Socket.Error) -> Int {
        try to(descriptor, from: span, address: address, addressLength: addressLength, options: options)
    }

    public static func message(
        _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
        header: inout ISO.`9945`.Kernel.Socket.Message.Header,
        options: ISO.`9945`.Kernel.Socket.Message.Options = []
    ) throws(ISO.`9945`.Kernel.Socket.Error) -> Int {
        while true {
            do throws(ISO.`9945`.Kernel.Socket.Error) {
                return try ISO.`9945`.Kernel.Socket.Send.message(
                    descriptor,
                    header: &header,
                    options: options
                )
            } catch  where error.code.isInterrupted {
                continue
            }
        }
    }
}

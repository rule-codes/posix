public import ISO_9945_Kernel_Socket
public import Standard_Library_Extensions_Span

extension POSIX.Kernel.Socket {

    public enum Receive {}
}

extension POSIX.Kernel.Socket.Receive {

    public static func receive(
        _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
        into span: inout Span<Byte>.Mutable,
        options: ISO.`9945`.Kernel.Socket.Message.Options = []
    ) throws(ISO.`9945`.Kernel.Socket.Error) -> Cardinal {
        while true {
            do throws(ISO.`9945`.Kernel.Socket.Error) {
                return Cardinal(
                    UInt(
                        try ISO.`9945`.Kernel.Socket.Receive.receive(
                            descriptor,
                            into: &span,
                            options: options
                        )
                    )
                )
            } catch  where error.code.isInterrupted {
                continue
            }
        }
    }

    public static func from(
        _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
        into span: inout Span<Byte>.Mutable,
        options: ISO.`9945`.Kernel.Socket.Message.Options = []
    ) throws(ISO.`9945`.Kernel.Socket.Error) -> (
        count: Int, address: ISO.`9945`.Kernel.Socket.Address.Storage,
        addressLength: ISO.`9945`.Kernel.Socket.Address.Length
    ) {
        while true {
            do throws(ISO.`9945`.Kernel.Socket.Error) {
                return try ISO.`9945`.Kernel.Socket.Receive.from(
                    descriptor,
                    into: &span,
                    options: options
                )
            } catch  where error.code.isInterrupted {
                continue
            }
        }
    }

    public static func receive(
        _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
        into output: inout Span<Byte>.Output,
        options: ISO.`9945`.Kernel.Socket.Message.Options = []
    ) throws(ISO.`9945`.Kernel.Socket.Error) -> Cardinal {
        try unsafe output.withUnsafeMutableBufferPointer {
            (
                buffer: UnsafeMutableBufferPointer<Byte>,
                initializedCount: inout Int
            ) throws(ISO.`9945`.Kernel.Socket.Error) -> Cardinal in
            let free = unsafe UnsafeMutableBufferPointer(rebasing: buffer[initializedCount...])
            var span = unsafe Span<Byte>.Mutable(_unsafeElements: free)
            let count = try receive(descriptor, into: &span, options: options)
            initializedCount += Int(clamping: count)
            return count
        }
    }

    public static func from(
        _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
        into output: inout Span<Byte>.Output,
        options: ISO.`9945`.Kernel.Socket.Message.Options = []
    ) throws(ISO.`9945`.Kernel.Socket.Error) -> (
        count: Int, address: ISO.`9945`.Kernel.Socket.Address.Storage,
        addressLength: ISO.`9945`.Kernel.Socket.Address.Length
    ) {
        try unsafe output.withUnsafeMutableBufferPointer {
            (
                buffer: UnsafeMutableBufferPointer<Byte>,
                initializedCount: inout Int
            ) throws(ISO.`9945`.Kernel.Socket.Error) -> (
                count: Int, address: ISO.`9945`.Kernel.Socket.Address.Storage,
                addressLength: ISO.`9945`.Kernel.Socket.Address.Length
            ) in
            let free = unsafe UnsafeMutableBufferPointer(rebasing: buffer[initializedCount...])
            var span = unsafe Span<Byte>.Mutable(_unsafeElements: free)
            let result = try from(descriptor, into: &span, options: options)
            initializedCount += result.count
            return result
        }
    }

    public static func message(
        _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
        header: inout ISO.`9945`.Kernel.Socket.Message.Header,
        options: ISO.`9945`.Kernel.Socket.Message.Options = []
    ) throws(ISO.`9945`.Kernel.Socket.Error) -> Cardinal {
        while true {
            do throws(ISO.`9945`.Kernel.Socket.Error) {
                return Cardinal(
                    UInt(
                        try ISO.`9945`.Kernel.Socket.Receive.message(
                            descriptor,
                            header: &header,
                            options: options
                        )
                    )
                )
            } catch  where error.code.isInterrupted {
                continue
            }
        }
    }
}

public import ISO_9945_Kernel_Socket

extension POSIX.Kernel.Socket {

    public enum Accept {}
}

extension POSIX.Kernel.Socket.Accept {

    public static func accept(
        _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor
    ) throws(ISO.`9945`.Kernel.Socket.Error) -> ISO.`9945`.Kernel.Socket.Accept.Result {
        try POSIX.Kernel.uninterrupted { () throws(ISO.`9945`.Kernel.Socket.Error) in
            try ISO.`9945`.Kernel.Socket.Accept.accept(descriptor)
        }
    }

    public static func accept(
        _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
        options: ISO.`9945`.Kernel.Socket.Options
    ) throws(ISO.`9945`.Kernel.Socket.Error) -> ISO.`9945`.Kernel.Descriptor {
        try POSIX.Kernel.uninterrupted { () throws(ISO.`9945`.Kernel.Socket.Error) in
            try ISO.`9945`.Kernel.Socket.Accept.accept(descriptor, options: options)
        }
    }

}

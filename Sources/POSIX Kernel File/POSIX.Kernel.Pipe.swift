public import ISO_9945_Kernel_File

extension POSIX.Kernel {

    public enum Pipe {}
}

extension POSIX.Kernel.Pipe {

    public typealias Descriptors = ISO.`9945`.Kernel.Pipe.Descriptors

    public typealias Error = ISO.`9945`.Kernel.Pipe.Error
}

extension POSIX.Kernel.Pipe {

    @inlinable
    public static func pipe() throws(ISO.`9945`.Kernel.Pipe.Error) -> ISO.`9945`.Kernel.Pipe.Descriptors {
        try POSIX.Kernel.uninterrupted { () throws(ISO.`9945`.Kernel.Pipe.Error) in
            try ISO.`9945`.Kernel.Pipe.pipe()
        }
    }
}

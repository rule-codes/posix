public import ISO_9945_Kernel_File

extension POSIX.Kernel.File {

    public enum Truncate {}
}

extension POSIX.Kernel.File.Truncate {

    @inlinable
    public static func truncate(
        _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
        to length: ISO.`9945`.Kernel.File.Size
    ) throws(Error::Error) {
        try POSIX.Kernel.uninterrupted { () throws(Error::Error) in
            try ISO.`9945`.Kernel.File.Truncate.truncate(descriptor, to: length)
        }
    }

    @inlinable
    @unsafe
    public static func truncate(
        path: UnsafePointer<CChar>,
        to length: ISO.`9945`.Kernel.File.Size
    ) throws(Error::Error) {
        try POSIX.Kernel.uninterrupted { () throws(Error::Error) in
            try unsafe ISO.`9945`.Kernel.File.Truncate.truncate(path: path, to: length)
        }
    }
}

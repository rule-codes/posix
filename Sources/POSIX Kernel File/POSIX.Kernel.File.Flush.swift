public import ISO_9945_Kernel_File
public import Path

extension POSIX.Kernel.File {

    public enum Flush {}
}

extension POSIX.Kernel.File.Flush {

    public typealias Error = ISO.`9945`.Kernel.File.Flush.Error
}

extension POSIX.Kernel.File.Flush {

    @inlinable
    public static func flush(
        _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor
    ) throws(ISO.`9945`.Kernel.File.Flush.Error) {
        try POSIX.Kernel.uninterrupted { () throws(ISO.`9945`.Kernel.File.Flush.Error) in
            try ISO.`9945`.Kernel.File.Flush.fsync(descriptor)
        }
    }
}

extension POSIX.Kernel.File.Flush {

    @inlinable
    public static func directory(
        path: borrowing Path.Borrowed
    ) throws(ISO.`9945`.Kernel.File.Flush.Error) {
        let descriptor: ISO.`9945`.Kernel.Descriptor
        do throws(ISO.`9945`.Kernel.File.Open.Error) {
            descriptor = try POSIX.Kernel.File.Open.open(
                path: path,
                mode: .read,
                permissions: .none,
                options: [.execClose]
            )
        } catch {
            throw .platform(Error::Error(code: error.code))
        }
        try flush(descriptor)
    }
}

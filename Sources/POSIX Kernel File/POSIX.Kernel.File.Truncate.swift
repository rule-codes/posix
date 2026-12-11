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
        while true {
            do throws(Error::Error) {
                try ISO.`9945`.Kernel.File.Truncate.truncate(descriptor, to: length)
                return
            } catch  where error.code.isInterrupted {
                continue
            }
        }
    }

    @inlinable
    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: this declaration binds a POSIX call whose C signature takes a pointer; the caller owns that memory and keeps it valid for the call.
    public static func truncate(
        path: UnsafePointer<CChar>,
        to length: ISO.`9945`.Kernel.File.Size
    ) throws(Error::Error) {
        while true {
            do throws(Error::Error) {
                try unsafe ISO.`9945`.Kernel.File.Truncate.truncate(path: path, to: length)
                return
            } catch  where error.code.isInterrupted {
                continue
            }
        }
    }
}

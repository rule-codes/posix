public import ISO_9945_Kernel_File

extension POSIX.Kernel.IO {

    public enum Write {}
}

extension POSIX.Kernel.IO.Write {

    public typealias Error = ISO.`9945`.Kernel.IO.Write.Error
}

extension POSIX.Kernel.IO.Write {

    @inlinable
    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: this declaration binds a POSIX call whose C signature takes a pointer; the caller owns that memory and keeps it valid for the call.
    public static func write(
        _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
        from buffer: UnsafeRawBufferPointer
    ) throws(ISO.`9945`.Kernel.IO.Write.Error) -> Cardinal {
        while true {
            do throws(ISO.`9945`.Kernel.IO.Write.Error) {
                return unsafe try ISO.`9945`.Kernel.IO.Write.write(descriptor, from: buffer)
            } catch  where error.code.isInterrupted {
                continue
            }
        }
    }

    @inlinable
    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: this declaration binds a POSIX call whose C signature takes a pointer; the caller owns that memory and keeps it valid for the call.
    public static func pwrite(
        _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
        from buffer: UnsafeRawBufferPointer,
        at offset: ISO.`9945`.Kernel.File.Offset
    ) throws(ISO.`9945`.Kernel.IO.Write.Error) -> Cardinal {
        while true {
            do throws(ISO.`9945`.Kernel.IO.Write.Error) {
                return unsafe try ISO.`9945`.Kernel.IO.Write.pwrite(
                    descriptor,
                    from: buffer,
                    at: offset
                )
            } catch  where error.code.isInterrupted {
                continue
            }
        }
    }

    @inlinable
    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: this declaration binds a POSIX call whose C signature takes a pointer; the caller owns that memory and keeps it valid for the call.
    public static func all(
        _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
        from buffer: UnsafeRawBufferPointer
    ) throws(ISO.`9945`.Kernel.IO.Write.Error) {
        var written = 0
        while written < buffer.count {
            let remaining = unsafe UnsafeRawBufferPointer(rebasing: buffer[written...])
            let count = Int(clamping: unsafe try write(descriptor, from: remaining))
            if count == 0 {

                throw .platform(Error::Error(code: .EIO))
            }
            written += count
        }
    }
}

extension POSIX.Kernel.IO.Write {

    @inlinable
    public static func write(
        _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
        from span: Swift.Span<Byte>
    ) throws(ISO.`9945`.Kernel.IO.Write.Error) -> Cardinal {
        try span.withUnsafeBytes { buffer throws(ISO.`9945`.Kernel.IO.Write.Error) in
            unsafe try write(descriptor, from: buffer)
        }
    }

    @inlinable
    public static func pwrite(
        _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
        from span: Swift.Span<Byte>,
        at offset: ISO.`9945`.Kernel.File.Offset
    ) throws(ISO.`9945`.Kernel.IO.Write.Error) -> Cardinal {
        try span.withUnsafeBytes { buffer throws(ISO.`9945`.Kernel.IO.Write.Error) in
            unsafe try pwrite(descriptor, from: buffer, at: offset)
        }
    }

    @inlinable
    public static func all(
        _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
        from span: Swift.Span<Byte>
    ) throws(ISO.`9945`.Kernel.IO.Write.Error) {
        try span.withUnsafeBytes { buffer throws(ISO.`9945`.Kernel.IO.Write.Error) in
            unsafe try all(descriptor, from: buffer)
        }
    }
}

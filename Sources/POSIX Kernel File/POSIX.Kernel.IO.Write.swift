public import ISO_9945_Kernel_File

extension POSIX.Kernel.IO {

    public enum Write {}
}

extension POSIX.Kernel.IO.Write {

    public typealias Error = ISO.`9945`.Kernel.IO.Write.Error
}

extension POSIX.Kernel.IO.Write {

    @inlinable
    public static func write(
        _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
        from buffer: UnsafeRawBufferPointer
    ) throws(ISO.`9945`.Kernel.IO.Write.Error) -> Int {
        while true {
            do throws(ISO.`9945`.Kernel.IO.Write.Error) {
                return unsafe try ISO.`9945`.Kernel.IO.Write.write(descriptor, from: buffer)
            } catch  where error.code.isInterrupted {
                continue
            }
        }
    }

    @inlinable
    public static func pwrite(
        _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
        from buffer: UnsafeRawBufferPointer,
        at offset: ISO.`9945`.Kernel.File.Offset
    ) throws(ISO.`9945`.Kernel.IO.Write.Error) -> Int {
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

    /// Writes every byte of `buffer`, and throws `EIO` when a write makes no progress.
    @inlinable
    public static func all(
        _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
        from buffer: UnsafeRawBufferPointer
    ) throws(ISO.`9945`.Kernel.IO.Write.Error) {
        var written = 0
        while written < buffer.count {
            let remaining = unsafe UnsafeRawBufferPointer(rebasing: buffer[written...])
            let n = unsafe try write(descriptor, from: remaining)
            if n == 0 {

                throw .platform(Error::Error(code: .EIO))
            }
            written += n
        }
    }

    @available(*, deprecated, renamed: "all(_:from:)")
    @inlinable
    public static func writeAll(
        _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
        from buffer: UnsafeRawBufferPointer
    ) throws(ISO.`9945`.Kernel.IO.Write.Error) {
        unsafe try all(descriptor, from: buffer)
    }
}

extension POSIX.Kernel.IO.Write {

    @inlinable
    public static func write(
        _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
        from span: Swift.Span<Byte>
    ) throws(ISO.`9945`.Kernel.IO.Write.Error) -> Int {
        try span.withUnsafeBytes { buffer throws(ISO.`9945`.Kernel.IO.Write.Error) in
            unsafe try write(descriptor, from: buffer)
        }
    }

    @inlinable
    public static func pwrite(
        _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
        from span: Swift.Span<Byte>,
        at offset: ISO.`9945`.Kernel.File.Offset
    ) throws(ISO.`9945`.Kernel.IO.Write.Error) -> Int {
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

    @available(*, deprecated, renamed: "all(_:from:)")
    @inlinable
    public static func writeAll(
        _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
        from span: Swift.Span<Byte>
    ) throws(ISO.`9945`.Kernel.IO.Write.Error) {
        try all(descriptor, from: span)
    }
}

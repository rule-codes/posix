internal import Either
internal import ISO_9945_Kernel_File

extension ISO.`9945`.Kernel.File.Handle {

    @inlinable
    @unsafe
    public borrowing func write(
        all buffer: UnsafeRawBufferPointer
    ) throws(Either<Self.Error, ISO.`9945`.Kernel.Interrupt>) {
        try unsafe Self.write(all: buffer) { (remaining: UnsafeRawBufferPointer) throws(ISO.`9945`.Kernel.IO.Write.Error) -> Int in
            Int(clamping: try unsafe ISO.`9945`.Kernel.IO.Write.write(descriptor, from: remaining))
        }
    }

    @inlinable
    @unsafe
    package static func write(
        all buffer: UnsafeRawBufferPointer,
        by write: (UnsafeRawBufferPointer) throws(ISO.`9945`.Kernel.IO.Write.Error) -> Int
    ) throws(Either<Self.Error, ISO.`9945`.Kernel.Interrupt>) {
        var written = 0
        while written < buffer.count {
            let remaining = unsafe UnsafeRawBufferPointer(rebasing: buffer[written...])
            let n: Int
            do throws(ISO.`9945`.Kernel.IO.Write.Error) {
                n = unsafe try write(remaining)
            } catch {
                if error.code.isInterrupted {
                    if written > 0 { continue }
                    throw .right(.occurred)
                }
                throw .left(Self.Error(from: error, operation: .write))
            }
            if n == 0 {

                throw .left(
                    Self.Error(
                        from: ISO.`9945`.Kernel.IO.Write.Error.platform(
                            Error::Error(code: .EIO)
                        ),
                        operation: .write
                    )
                )
            }
            written += n
        }
    }
}

extension ISO.`9945`.Kernel.File.Handle {

    @inlinable
    public borrowing func write(
        all span: Swift.Span<Byte>
    ) throws(Either<Self.Error, ISO.`9945`.Kernel.Interrupt>) {
        try span.withUnsafeBytes {
            (buffer: UnsafeRawBufferPointer) throws(Either<Self.Error, ISO.`9945`.Kernel.Interrupt>) in
            try unsafe write(all: buffer)
        }
    }
}

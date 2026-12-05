internal import Either
internal import ISO_9945_Kernel_File

extension ISO.`9945`.Kernel.File.Handle {

    /// Writes every byte of `buffer`; an interrupted write is thrown as `.right(.occurred)`.
    @inlinable
    public borrowing func write(
        all buffer: UnsafeRawBufferPointer
    ) throws(Either<Self.Error, ISO.`9945`.Kernel.Interrupt>) {
        var written = 0
        while written < buffer.count {
            let remaining = unsafe UnsafeRawBufferPointer(rebasing: buffer[written...])
            let n: Int
            do throws(ISO.`9945`.Kernel.IO.Write.Error) {
                n = try unsafe ISO.`9945`.Kernel.IO.Write.write(descriptor, from: remaining)
            } catch {
                if error.code.isInterrupted {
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

    @available(*, deprecated, renamed: "write(all:)")
    @inlinable
    public borrowing func writeAll(
        from buffer: UnsafeRawBufferPointer
    ) throws(Either<Self.Error, ISO.`9945`.Kernel.Interrupt>) {
        try unsafe write(all: buffer)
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

    @available(*, deprecated, renamed: "write(all:)")
    @inlinable
    public borrowing func writeAll(
        from span: Swift.Span<Byte>
    ) throws(Either<Self.Error, ISO.`9945`.Kernel.Interrupt>) {
        try write(all: span)
    }
}

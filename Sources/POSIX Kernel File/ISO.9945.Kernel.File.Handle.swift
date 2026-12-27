internal import Either
internal import ISO_9945_Kernel_File

extension ISO.`9945`.Kernel.File.Handle {

    @inlinable
    @unsafe
    public borrowing func write(
        all buffer: UnsafeRawBufferPointer
    ) throws(Either<Self.Error, ISO.`9945`.Kernel.Interrupt>) {
        try unsafe Self.write(all: buffer) { (remaining: UnsafeRawBufferPointer) throws(ISO.`9945`.Kernel.IO.Write.Error) -> Cardinal in
            try unsafe ISO.`9945`.Kernel.IO.Write.write(descriptor, from: remaining)
        }
    }

    @inlinable
    @unsafe
    package static func write(
        all buffer: UnsafeRawBufferPointer,
        by write: (UnsafeRawBufferPointer) throws(ISO.`9945`.Kernel.IO.Write.Error) -> Cardinal
    ) throws(Either<Self.Error, ISO.`9945`.Kernel.Interrupt>) {
        var rest = unsafe buffer[...]
        while unsafe !rest.isEmpty {
            let count: Int
            do throws(ISO.`9945`.Kernel.IO.Write.Error) {
                count = Int(clamping: unsafe try write(UnsafeRawBufferPointer(rebasing: rest)))
            } catch {
                if error.code.isInterrupted {
                    if unsafe rest.startIndex > 0 { continue }
                    throw .right(.occurred)
                }
                throw .left(Self.Error(from: error, operation: .write))
            }
            guard count > 0 else {
                throw .left(
                    Self.Error(
                        from: ISO.`9945`.Kernel.IO.Write.Error.platform(
                            Error::Error(code: .EIO)
                        ),
                        operation: .write
                    )
                )
            }
            unsafe rest = rest.dropFirst(count)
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

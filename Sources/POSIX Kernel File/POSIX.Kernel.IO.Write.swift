public import ISO_9945_Kernel_File

extension POSIX.Kernel.IO {

    public enum Write {}
}

extension POSIX.Kernel.IO.Write {

    public typealias Error = ISO.`9945`.Kernel.IO.Write.Error
}

extension POSIX.Kernel.IO.Write {

    @inlinable
    @unsafe
    public static func write(
        _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
        from buffer: UnsafeRawBufferPointer
    ) throws(ISO.`9945`.Kernel.IO.Write.Error) -> Cardinal {
        try POSIX.Kernel.uninterrupted { () throws(ISO.`9945`.Kernel.IO.Write.Error) in
            unsafe try ISO.`9945`.Kernel.IO.Write.write(descriptor, from: buffer)
        }
    }

    @inlinable
    @unsafe
    public static func pwrite(
        _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
        from buffer: UnsafeRawBufferPointer,
        at offset: ISO.`9945`.Kernel.File.Offset
    ) throws(ISO.`9945`.Kernel.IO.Write.Error) -> Cardinal {
        try POSIX.Kernel.uninterrupted { () throws(ISO.`9945`.Kernel.IO.Write.Error) in
            unsafe try ISO.`9945`.Kernel.IO.Write.pwrite(
                descriptor,
                from: buffer,
                at: offset
            )
        }
    }

    @inlinable
    @unsafe
    public static func all(
        _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
        from buffer: UnsafeRawBufferPointer
    ) throws(ISO.`9945`.Kernel.IO.Write.Error) {
        try unsafe all(from: buffer) { (rest: UnsafeRawBufferPointer) throws(ISO.`9945`.Kernel.IO.Write.Error) in
            try unsafe write(descriptor, from: rest)
        }
    }

    @inlinable
    @unsafe
    package static func all(
        from buffer: UnsafeRawBufferPointer,
        by write: (UnsafeRawBufferPointer) throws(ISO.`9945`.Kernel.IO.Write.Error) -> Cardinal
    ) throws(ISO.`9945`.Kernel.IO.Write.Error) {
        var rest = unsafe buffer[...]
        while unsafe !rest.isEmpty {
            let count = Int(clamping: unsafe try write(UnsafeRawBufferPointer(rebasing: rest)))
            guard count > 0 else { throw .platform(Error::Error(code: .EIO)) }
            unsafe rest = rest.dropFirst(count)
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

public import ISO_9945_Kernel_File
public import Standard_Library_Extensions_Span

extension POSIX.Kernel.IO {

    public enum Read {}
}

extension POSIX.Kernel.IO.Read {

    public typealias Error = ISO.`9945`.Kernel.IO.Read.Error
}

extension POSIX.Kernel.IO.Read {

    @inlinable
    @unsafe
    public static func read(
        _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
        into buffer: UnsafeMutableRawBufferPointer
    ) throws(ISO.`9945`.Kernel.IO.Read.Error) -> Cardinal {
        try POSIX.Kernel.uninterrupted { () throws(ISO.`9945`.Kernel.IO.Read.Error) in
            unsafe try ISO.`9945`.Kernel.IO.Read.read(descriptor, into: buffer)
        }
    }

    @inlinable
    @unsafe
    public static func pread(
        _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
        into buffer: UnsafeMutableRawBufferPointer,
        at offset: ISO.`9945`.Kernel.File.Offset
    ) throws(ISO.`9945`.Kernel.IO.Read.Error) -> Cardinal {
        try POSIX.Kernel.uninterrupted { () throws(ISO.`9945`.Kernel.IO.Read.Error) in
            unsafe try ISO.`9945`.Kernel.IO.Read.pread(
                descriptor,
                into: buffer,
                at: offset
            )
        }
    }

    @inlinable
    @unsafe
    public static func all(
        _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
        into buffer: UnsafeMutableRawBufferPointer
    ) throws(ISO.`9945`.Kernel.IO.Read.Error) -> Cardinal {
        var rest = unsafe buffer[...]
        while unsafe !rest.isEmpty {
            let count = Int(clamping: unsafe try read(descriptor, into: UnsafeMutableRawBufferPointer(rebasing: rest)))
            guard count > 0 else { break }
            unsafe rest = rest.dropFirst(count)
        }
        return Cardinal(UInt(bitPattern: unsafe rest.startIndex))
    }
}

extension POSIX.Kernel.IO.Read {

    @inlinable
    public static func read(
        _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
        into output: inout Span<Byte>.Output
    ) throws(ISO.`9945`.Kernel.IO.Read.Error) -> Cardinal {
        try POSIX.Kernel.uninterrupted { () throws(ISO.`9945`.Kernel.IO.Read.Error) in
            try ISO.`9945`.Kernel.IO.Read.read(descriptor, into: &output)
        }
    }

    @inlinable
    public static func read(
        _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
        into span: inout Span<Byte>.Mutable
    ) throws(ISO.`9945`.Kernel.IO.Read.Error) -> Cardinal {
        try span.withUnsafeMutableBytes {
            (buffer: UnsafeMutableRawBufferPointer) throws(ISO.`9945`.Kernel.IO.Read.Error) -> Cardinal in
            unsafe try read(descriptor, into: buffer)
        }
    }

    @inlinable
    public static func read(
        _ lent: ISO.`9945`.Kernel.Descriptor.Lent,
        into span: inout Span<Byte>.Mutable
    ) throws(ISO.`9945`.Kernel.IO.Read.Error) -> Cardinal {
        try POSIX.Kernel.uninterrupted { () throws(ISO.`9945`.Kernel.IO.Read.Error) in
            try ISO.`9945`.Kernel.IO.Read.read(lent, into: &span)
        }
    }

    @inlinable
    public static func pread(
        _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
        into span: inout Span<Byte>.Mutable,
        at offset: ISO.`9945`.Kernel.File.Offset
    ) throws(ISO.`9945`.Kernel.IO.Read.Error) -> Cardinal {
        try span.withUnsafeMutableBytes {
            (buffer: UnsafeMutableRawBufferPointer) throws(ISO.`9945`.Kernel.IO.Read.Error) -> Cardinal in
            unsafe try pread(descriptor, into: buffer, at: offset)
        }
    }
}

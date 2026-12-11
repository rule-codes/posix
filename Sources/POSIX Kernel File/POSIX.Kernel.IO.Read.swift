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
    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: this declaration binds a POSIX call whose C signature takes a pointer; the caller owns that memory and keeps it valid for the call.
    public static func read(
        _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
        into buffer: UnsafeMutableRawBufferPointer
    ) throws(ISO.`9945`.Kernel.IO.Read.Error) -> Cardinal {
        while true {
            do throws(ISO.`9945`.Kernel.IO.Read.Error) {
                return unsafe try ISO.`9945`.Kernel.IO.Read.read(descriptor, into: buffer)
            } catch  where error.code.isInterrupted {
                continue
            }
        }
    }

    @inlinable
    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: this declaration binds a POSIX call whose C signature takes a pointer; the caller owns that memory and keeps it valid for the call.
    public static func pread(
        _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
        into buffer: UnsafeMutableRawBufferPointer,
        at offset: ISO.`9945`.Kernel.File.Offset
    ) throws(ISO.`9945`.Kernel.IO.Read.Error) -> Cardinal {
        while true {
            do throws(ISO.`9945`.Kernel.IO.Read.Error) {
                return unsafe try ISO.`9945`.Kernel.IO.Read.pread(
                    descriptor,
                    into: buffer,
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
        into buffer: UnsafeMutableRawBufferPointer
    ) throws(ISO.`9945`.Kernel.IO.Read.Error) -> Cardinal {
        var totalRead = 0
        while totalRead < buffer.count {
            let remaining = unsafe UnsafeMutableRawBufferPointer(rebasing: buffer[totalRead...])
            let count = Int(clamping: unsafe try read(descriptor, into: remaining))
            if count == 0 {
                break
            }
            totalRead += count
        }
        return Cardinal(UInt(totalRead))
    }
}

extension POSIX.Kernel.IO.Read {

    @inlinable
    public static func read(
        _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
        into output: inout Span<Byte>.Output
    ) throws(ISO.`9945`.Kernel.IO.Read.Error) -> Cardinal {
        while true {
            do throws(ISO.`9945`.Kernel.IO.Read.Error) {
                return try ISO.`9945`.Kernel.IO.Read.read(descriptor, into: &output)
            } catch  where error.code.isInterrupted {
                continue
            }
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

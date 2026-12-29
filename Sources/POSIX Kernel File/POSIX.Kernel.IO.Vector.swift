public import ISO_9945_Kernel_File

extension POSIX.Kernel.IO {

    public enum Vector {}
}

extension POSIX.Kernel.IO.Vector {

    public typealias Segment = ISO.`9945`.Kernel.IO.Vector.Segment
}

extension POSIX.Kernel.IO.Vector {

    @inlinable
    @unsafe
    public static func read(
        _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
        into segments: UnsafeBufferPointer<Segment>
    ) throws(ISO.`9945`.Kernel.IO.Read.Error) -> Cardinal {
        try POSIX.Kernel.uninterrupted { () throws(ISO.`9945`.Kernel.IO.Read.Error) in
            unsafe try ISO.`9945`.Kernel.IO.Vector.read(descriptor, into: segments)
        }
    }

    @inlinable
    @unsafe
    public static func write(
        _ descriptor: borrowing ISO.`9945`.Kernel.Descriptor,
        from segments: UnsafeBufferPointer<Segment>
    ) throws(ISO.`9945`.Kernel.IO.Write.Error) -> Cardinal {
        try POSIX.Kernel.uninterrupted { () throws(ISO.`9945`.Kernel.IO.Write.Error) in
            unsafe try ISO.`9945`.Kernel.IO.Vector.write(descriptor, from: segments)
        }
    }
}

#if !os(Windows)

    import ISO_9945_Kernel_File
    import POSIX_Kernel_File
    import Testing

    @Suite
    struct `POSIX.Kernel.IO.Vector Tests` {
        typealias Vector = POSIX.Kernel.IO.Vector

        @Test
        func `segments of the caller are written and read in order`() throws {
            let pipe = try ISO.`9945`.Kernel.Pipe.pipe()
            var bytes: [UInt8] = [1, 2, 3]
            let written = try bytes.withUnsafeMutableBytes { bytes in
                let segments = unsafe [
                    Vector.Segment(UnsafeMutableRawBufferPointer(rebasing: bytes[..<1])),
                    Vector.Segment(UnsafeMutableRawBufferPointer(rebasing: bytes[1...])),
                ]
                return try segments.withUnsafeBufferPointer { try unsafe Vector.write(pipe.write, from: $0) }
            }
            #expect(written == 3)
            var room: [UInt8] = [0, 0, 0, 0]
            let count = try room.withUnsafeMutableBytes { room in
                let segments = unsafe [
                    Vector.Segment(UnsafeMutableRawBufferPointer(rebasing: room[2...])),
                    Vector.Segment(UnsafeMutableRawBufferPointer(rebasing: room[..<2])),
                ]
                return try segments.withUnsafeBufferPointer { try unsafe Vector.read(pipe.read, into: $0) }
            }
            #expect(count == 3)
            #expect(room == [3, 0, 1, 2])
        }
    }

#endif

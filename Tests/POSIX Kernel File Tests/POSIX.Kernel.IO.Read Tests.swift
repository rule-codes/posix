#if !os(Windows)

    import POSIX_Kernel_File
    import Tagged
    import Testing

    @Suite
    struct `POSIX.Kernel.IO.Read Tests` {

        @Test
        func `a lent read end gives the bytes of the pipe`() throws {
            let pipe = try ISO.`9945`.Kernel.Pipe.pipe()
            let lent = ISO.`9945`.Kernel.Descriptor.Lent(pipe.read)
            let written = try [UInt8(1), 2, 3].withUnsafeBytes { bytes in
                try unsafe ISO.`9945`.Kernel.IO.Write.write(pipe.write, from: bytes)
            }
            #expect(written == 3)

            var chunk = [Byte](repeating: Byte(bitPattern: 0), count: 16)
            var span = chunk.mutableSpan
            let count = try POSIX.Kernel.IO.Read.read(lent, into: &span)

            #expect(count == 3)
            #expect(chunk.prefix(3).map(\.bitPattern) == [1, 2, 3])
        }
    }
#endif

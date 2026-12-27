#if !os(Windows)

    import POSIX_Kernel_File
    import Testing

    @Suite
    struct `POSIX.Kernel.IO.Write Tests` {
        @Test
        func `short writes go on where they stopped and a write that takes nothing is an EIO`() throws {
            var taken: [UInt8] = []
            var counts: [Int] = [2, 1, 2]
            func write(_ rest: UnsafeRawBufferPointer) -> Cardinal {
                let count = counts.isEmpty ? 0 : counts.removeFirst()
                unsafe taken.append(contentsOf: rest.prefix(count))
                return Cardinal(UInt(count))
            }

            try [UInt8(1), 2, 3, 4, 5].withUnsafeBytes { try unsafe POSIX.Kernel.IO.Write.all(from: $0, by: write) }
            #expect(taken == [1, 2, 3, 4, 5])

            let error = #expect(throws: POSIX.Kernel.IO.Write.Error.self) {
                try [UInt8(1)].withUnsafeBytes { try unsafe POSIX.Kernel.IO.Write.all(from: $0, by: write) }
            }
            #expect(error?.code == .EIO)
        }
    }

#endif

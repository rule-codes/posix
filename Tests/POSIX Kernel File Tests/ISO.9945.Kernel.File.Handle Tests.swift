#if !os(Windows)

    import Either
    import POSIX_Kernel_File
    import Testing

    @Suite
    struct `ISO.9945.Kernel.File.Handle Tests` {

        static func write(
            _ bytes: [UInt8],
            giving outcomes: [Int?],
            into file: inout [UInt8]
        ) throws(Either<ISO.`9945`.Kernel.File.Handle.Error, ISO.`9945`.Kernel.Interrupt>) {
            var next = outcomes.makeIterator()
            var taken: [UInt8] = []
            defer { file += taken }
            try bytes.span.withUnsafeBytes {
                (buffer: UnsafeRawBufferPointer) throws(Either<ISO.`9945`.Kernel.File.Handle.Error, ISO.`9945`.Kernel.Interrupt>) in
                try unsafe ISO.`9945`.Kernel.File.Handle.write(all: buffer) {
                    (remaining: UnsafeRawBufferPointer) throws(ISO.`9945`.Kernel.IO.Write.Error) -> Int in
                    guard let count = next.next() ?? remaining.count else { throw .platform(.init(code: .EINTR)) }
                    let written = min(count, remaining.count)
                    unsafe taken.append(contentsOf: remaining.prefix(written))
                    return written
                }
            }
        }

        @Test
        func `a write interrupted halfway leaves the buffer in the file exactly once`() throws {
            var file: [UInt8] = []
            try Self.write([1, 2, 3, 4, 5], giving: [2, nil, nil, 1, nil], into: &file)
            #expect(file == [1, 2, 3, 4, 5])
        }

        @Test
        func `an interrupt before the first byte is thrown and nothing is written`() {
            var file: [UInt8] = []
            #expect(throws: Either<ISO.`9945`.Kernel.File.Handle.Error, ISO.`9945`.Kernel.Interrupt>.right(.occurred)) {
                try Self.write([1, 2, 3], giving: [nil], into: &file)
            }
            #expect(file.isEmpty)
        }
    }

#endif

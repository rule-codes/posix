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
                    (remaining: UnsafeRawBufferPointer) throws(ISO.`9945`.Kernel.IO.Write.Error) -> Cardinal in
                    guard let count = next.next() ?? remaining.count else { throw .platform(.init(code: .EINTR)) }
                    let written = min(count, remaining.count)
                    unsafe taken.append(contentsOf: remaining.prefix(written))
                    return Cardinal(UInt(written))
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

    extension `ISO.9945.Kernel.File.Handle Tests` {
        @Test
        func `a write that takes nothing or fails is an error of the handle`() {
            var file: [UInt8] = []
            let nothing = #expect(throws: Either<ISO.`9945`.Kernel.File.Handle.Error, ISO.`9945`.Kernel.Interrupt>.self) {
                try Self.write([1, 2, 3], giving: [2, 0], into: &file)
            }
            #expect(file == [1, 2])
            #expect(nothing != .right(.occurred))

            let failed = #expect(throws: Either<ISO.`9945`.Kernel.File.Handle.Error, ISO.`9945`.Kernel.Interrupt>.self) {
                try [UInt8(1)].span.withUnsafeBytes {
                    (buffer: UnsafeRawBufferPointer) throws(Either<ISO.`9945`.Kernel.File.Handle.Error, ISO.`9945`.Kernel.Interrupt>) in
                    try unsafe ISO.`9945`.Kernel.File.Handle.write(all: buffer) {
                        (_: UnsafeRawBufferPointer) throws(ISO.`9945`.Kernel.IO.Write.Error) -> Cardinal in
                        throw .platform(.init(code: .ENOSPC))
                    }
                }
            }
            #expect(failed != nil)
            #expect(failed != nothing)
        }
    }

#endif

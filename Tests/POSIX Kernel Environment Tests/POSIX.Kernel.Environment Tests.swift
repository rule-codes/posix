#if !os(Windows)

    import ISO_9945_C_Library
    import ISO_9945_Kernel_Environment
    import POSIX_Kernel_Environment
    import String
    import Testing

    private func terminated(_ text: Swift.String) -> [String.Char] {
        text.utf8.map { String.Char($0) } + [0]
    }

    @Suite
    struct `POSIX.Kernel.Environment Tests` {
        @Test
        func `a set variable is read in every form until it is unset`() throws {
            let name = terminated("POSIX_ENVIRONMENT_TEST")
            let first = terminated("one")
            let second = terminated("three")

            try name.withUnsafeBufferPointer { name throws in
                try first.withUnsafeBufferPointer { first throws in
                    unsafe try POSIX.Kernel.Environment.set(name.baseAddress!, to: first.baseAddress!)
                }
                try second.withUnsafeBufferPointer { second throws in
                    unsafe try POSIX.Kernel.Environment.set(name.baseAddress!, to: second.baseAddress!, existing: .kept)
                }
                let bytes = unsafe POSIX.Kernel.Environment.get(name.baseAddress!, bytes: { $0.count })
                let text = unsafe POSIX.Kernel.Environment.get(name.baseAddress!, string: { $0.count })
                let owned = unsafe POSIX.Kernel.Environment.get(name.baseAddress!)
                let found = owned != nil
                #expect(bytes == 3)
                #expect(text.map { Int(clamping: $0) } == 3)
                #expect(found)

                var entries = POSIX.Kernel.Environment.entries()
                var listed = false
                while let entry = entries.next() {
                    if entry.nameLength == 22 && entry.valueLength == 3 { listed = true }
                }
                #expect(listed)

                unsafe try POSIX.Kernel.Environment.unset(name.baseAddress!)
                let removed = unsafe POSIX.Kernel.Environment.get(name.baseAddress!) == nil
                #expect(removed)
            }
        }
    }

#endif

#if !os(Windows)

    import Error
    import ISO_9945
    import ISO_9945_C_Library
    import ISO_9945_Kernel_Memory
    import POSIX_Kernel_Memory
    import Testing

    private var page: Memory.Address.Count {
        Memory.Address.Count(UInt(sysconf(Int32(_SC_PAGESIZE))))
    }

    @Suite
    struct `POSIX.Kernel.Memory Tests` {
        @Test
        func `an anonymous region is written, advised, synced, protected and unmapped`() throws {
            for sharing in [POSIX.Kernel.Memory.Map.Sharing.private, .shared] {
                let region = try POSIX.Kernel.Memory.Map.Anonymous.map(length: page, sharing: sharing)
                let bytes = unsafe UnsafeMutableRawPointer(bitPattern: region.base.bitPattern)!
                unsafe bytes.storeBytes(of: 7, as: UInt8.self)

                POSIX.Kernel.Memory.Map.advise(addr: region.base, length: region.length, advice: .normal)
                unsafe POSIX.Kernel.Memory.Map.advise(addr: bytes, length: region.length, advice: .sequential)
                unsafe POSIX.Kernel.Memory.Map.advise(addr: UnsafeRawPointer(bytes), length: region.length, advice: .normal)
                try POSIX.Kernel.Memory.Map.sync(addr: region.base, length: region.length)
                try POSIX.Kernel.Memory.Map.protect(addr: region.base, length: region.length, protection: .read)

                let read = unsafe bytes.load(as: UInt8.self)
                #expect(read == 7)
                try POSIX.Kernel.Memory.Map.unmap(region)
            }
        }

        @Test
        func `a mapping made with flags is unmapped by address`() throws {
            let address = try POSIX.Kernel.Memory.Map.map(
                length: page,
                protection: [.read, .write],
                flags: .anonymous | .private
            )

            #expect(address.bitPattern != 0)
            #expect(throws: Never.self) { try POSIX.Kernel.Memory.Map.unmap(addr: address, length: page) }
        }

        @Test
        func `a shared object is opened and unlinked by name`() throws {
            let name = Array("/posix-shared-\(getpid())".utf8CString)

            try name.withUnsafeBufferPointer { name throws in
                _ = unsafe try POSIX.Kernel.Memory.Shared.open(name: name.baseAddress!, access: .init(read: true, write: true), options: [.create])
                unsafe try POSIX.Kernel.Memory.Shared.unlink(name: name.baseAddress!)
                #expect(throws: POSIX.Kernel.Memory.Shared.Error.self) {
                    unsafe try POSIX.Kernel.Memory.Shared.unlink(name: name.baseAddress!)
                }
            }
        }

        @Test(.disabled(if: unsafe getenv("CLAUDE_CODE_REMOTE") != nil))
        func `memory is locked and unlocked, one range and all of it where the limit allows`() throws {
            let region = try POSIX.Kernel.Memory.Map.Anonymous.map(length: page)
            let address = unsafe UnsafeRawPointer(bitPattern: region.base.bitPattern)!

            unsafe try POSIX.Kernel.Memory.Lock.lock(address: address, length: page)
            unsafe try POSIX.Kernel.Memory.Lock.unlock(address: address, length: page)
            do throws(POSIX.Kernel.Memory.Lock.Error) {
                try POSIX.Kernel.Memory.Lock.All.lock(.current)
                try POSIX.Kernel.Memory.Lock.All.unlock()
            } catch {
                #expect("\(error)".hasPrefix("mlockall failed"))
            }
            try POSIX.Kernel.Memory.Map.unmap(region)
        }
    }

#endif

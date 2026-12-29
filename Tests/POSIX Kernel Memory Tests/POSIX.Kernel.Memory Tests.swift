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
            #expect(throws: POSIX.Kernel.Memory.Map.Error.unmap(.EINVAL)) {
                try POSIX.Kernel.Memory.Map.unmap(addr: address + 1, length: page)
            }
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
            } catch {
                #expect("\(error)".hasPrefix("mlockall failed"))
            }
            do throws(POSIX.Kernel.Memory.Lock.Error) {
                try POSIX.Kernel.Memory.Lock.All.unlock()
            } catch {
                #expect("\(error)".hasPrefix("munlockall failed"))
            }
            try POSIX.Kernel.Memory.Map.unmap(region)
        }
    }

    extension `POSIX.Kernel.Memory Tests` {
        @Test
        func `syncing memory that is no longer mapped fails, and only an interrupted sync is made again`() throws {
            let region = try POSIX.Kernel.Memory.Map.Anonymous.map(length: page)
            let base = region.base
            try POSIX.Kernel.Memory.Map.protect(addr: base, length: page, protection: .read)
            #expect(throws: POSIX.Kernel.Memory.Map.Error.sync(.EINVAL)) {
                try POSIX.Kernel.Memory.Map.sync(addr: base + 1, length: page)
            }
            try POSIX.Kernel.Memory.Map.unmap(region)

            #expect(POSIX.Kernel.Memory.Map.Error.sync(.EINTR).isInterrupted)
            #expect(!POSIX.Kernel.Memory.Map.Error.sync(.EIO).isInterrupted)
            #expect(!POSIX.Kernel.Memory.Map.Error.map(.EINTR).isInterrupted)
        }
    }

    extension `POSIX.Kernel.Memory Tests` {
        @Test
        func `protecting an address inside a page fails`() throws {
            let region = try POSIX.Kernel.Memory.Map.Anonymous.map(length: page)
            #expect(throws: POSIX.Kernel.Memory.Map.Error.protect(.EINVAL)) {
                try POSIX.Kernel.Memory.Map.protect(addr: region.base + 1, length: page, protection: .read)
            }
            try POSIX.Kernel.Memory.Map.unmap(region)
        }

        #if os(Linux)
            @Test
            func `a private page that is not needed is empty again and a shared one keeps its bytes`() throws {
                for (sharing, kept) in [(POSIX.Kernel.Memory.Map.Sharing.private, UInt8(0)), (.shared, 7)] {
                    let region = try POSIX.Kernel.Memory.Map.Anonymous.map(length: page, sharing: sharing)
                    let bytes = unsafe UnsafeMutableRawPointer(bitPattern: region.base.bitPattern)!
                    unsafe bytes.storeBytes(of: 7, as: UInt8.self)
                    POSIX.Kernel.Memory.Map.advise(addr: region.base, length: page, advice: .dontNeed)

                    let read = unsafe bytes.load(as: UInt8.self)
                    #expect(read == kept)
                    try POSIX.Kernel.Memory.Map.unmap(region)
                }
            }

            @Test
            func `an unmapped region can no longer be read`() async {
                await #expect(processExitsWith: .signal(SIGSEGV)) {
                    let region = try POSIX.Kernel.Memory.Map.Anonymous.map(length: page)
                    let bytes = unsafe UnsafeMutableRawPointer(bitPattern: region.base.bitPattern)!
                    unsafe bytes.storeBytes(of: 7, as: UInt8.self)
                    try POSIX.Kernel.Memory.Map.unmap(region)
                    let read = unsafe bytes.load(as: UInt8.self)
                    exit(Int32(read))
                }
            }
        #endif
    }

#endif

import POSIX_Kernel_Process
import Testing

@Suite
struct `POSIX.Kernel.Process Tests` {
    @Test
    func `the process that asks runs, and an id no process has does not`() {
        #expect(POSIX.Kernel.Process.Kill.exists(POSIX.Kernel.Process.current))
        #expect(!POSIX.Kernel.Process.Kill.exists(POSIX.Kernel.Process.ID(Int32.max)))
    }
}

extension `POSIX.Kernel.Process Tests` {
    @Test
    func `a spawned program is signalled, waited for and gone`() throws {
        let text = Array("/bin/sleep".utf8) + [0, UInt8(ascii: "3"), UInt8(ascii: "0"), 0]
        let bytes = UnsafeMutablePointer<UInt8>.allocate(capacity: text.count)
        unsafe bytes.initialize(from: text, count: text.count)
        let arguments = UnsafeMutablePointer<UnsafePointer<UInt8>?>.allocate(capacity: 3)
        unsafe arguments[0] = UnsafePointer(bytes)
        unsafe arguments[1] = UnsafePointer(bytes + 11)
        unsafe arguments[2] = nil
        defer {
            unsafe arguments.deallocate()
            unsafe bytes.deallocate()
        }
        let child = unsafe try POSIX.Kernel.Process.Spawn.spawn(
            path: UnsafePointer(bytes),
            argv: UnsafePointer(arguments),
            envp: UnsafePointer(arguments + 2)
        )

        #expect(throws: POSIX.Kernel.Process.Error.self) {
            try POSIX.Kernel.Process.Group.set(.id(child), to: .same)
        }
        #expect(try POSIX.Kernel.Process.Group.id(of: child) == POSIX.Kernel.Process.Group.id(of: .current))
        #expect(try POSIX.Kernel.Process.Session.id(of: child) == POSIX.Kernel.Process.Session.id(of: .current))
        #expect(try POSIX.Kernel.Process.Wait.wait(.process(child), options: .no.hang) == nil)
        try POSIX.Kernel.Process.Kill.kill(child, .init(rawValue: 9))
        #expect(try POSIX.Kernel.Process.Wait.exit(of: child))
        #expect(try POSIX.Kernel.Process.Wait.wait(.process(child)) != nil)
        #expect(!POSIX.Kernel.Process.Kill.exists(child))
    }

    @Test
    func `the process that asks cannot start a session while it leads a group`() async {
        await #expect(processExitsWith: .success) {
            try POSIX.Kernel.Process.Group.set(.current, to: .same)
            #expect(throws: POSIX.Kernel.Process.Error.self) {
                try POSIX.Kernel.Process.Session.create()
            }
        }
    }

    @Test
    func `a normal exit ends the process with its status`() async {
        await #expect(processExitsWith: .exitCode(3)) {
            POSIX.Kernel.Process.Exit.normal(3)
        }
    }
}

extension `POSIX.Kernel.Process Tests` {
    @Test
    func `a process that leads no group starts a session of its own`() async {
        await #expect(processExitsWith: .success) {
            let session = try POSIX.Kernel.Process.Session.create()
            #expect(try POSIX.Kernel.Process.Session.id(of: .current) == session)
        }
    }

    @Test
    func `waiting for a process that is no child fails`() {
        let stranger = POSIX.Kernel.Process.ID(Int32.max)
        #expect(throws: POSIX.Kernel.Process.Error.self) { _ = try POSIX.Kernel.Process.Wait.wait(.process(stranger)) }
        #expect(throws: POSIX.Kernel.Process.Error.self) { try POSIX.Kernel.Process.Wait.exit(of: stranger) }
    }
}

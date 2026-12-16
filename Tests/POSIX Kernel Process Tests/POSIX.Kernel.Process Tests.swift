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

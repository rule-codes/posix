#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import ISO_9945
    import ISO_9945_Kernel_Identity
    import POSIX_Kernel_Identity
    import Testing

    extension Allocations {
        #if os(Linux)
            @Test
            func `a database lookup allocates only inside the C library`() {
                Self.record("POSIX.Kernel.Group.Database.find(name:)", expected: 2) {
                    do throws(ISO.`9945`.Kernel.Group.Database.Error) {
                        Benchmark.consume(try POSIX.Kernel.Group.Database.find(name: "root"))
                    } catch {
                        preconditionFailure("root is found: \(error)")
                    }
                }
                Self.record("POSIX.Kernel.User.Database.find(name:)", expected: 2) {
                    do throws(ISO.`9945`.Kernel.User.Database.Error) {
                        Benchmark.consume(try POSIX.Kernel.User.Database.find(name: "root"))
                    } catch {
                        preconditionFailure("root is found: \(error)")
                    }
                }
            }
        #endif
    }
#endif

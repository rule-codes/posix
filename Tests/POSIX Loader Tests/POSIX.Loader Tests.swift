#if Loader

    import ISO_9945_Loader
    import Loader
    import POSIX_Loader
    import Testing

    @Suite
    struct `POSIX.Loader Tests` {
        @Test
        func `the running program opens and closes`() throws {
            let handle = unsafe try POSIX.Loader.Library.open(path: nil)

            #expect(throws: Never.self) { unsafe try POSIX.Loader.Library.close(handle) }
        }

        @Test
        func `a missing library is refused`() {
            #expect(throws: Loader.Error.self) {
                _ = try "/missing-library".withCString { path in
                    unsafe try POSIX.Loader.Library.open(path: path)
                }
            }
        }
    }

#endif

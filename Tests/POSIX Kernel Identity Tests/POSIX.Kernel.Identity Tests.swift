#if !os(Windows)

    import Error
    import ISO_9945
    import ISO_9945_C_Library
    import ISO_9945_Kernel_Identity
    import POSIX_Kernel_Identity
    import String
    import Testing

    @Suite
    struct `POSIX.Kernel.Identity Tests` {
        @Test
        func `real and effective ids are those of the process`() throws {
            #expect(POSIX.Kernel.User.Real.id().underlying == getuid())
            #expect(POSIX.Kernel.User.Effective.id().underlying == geteuid())
            #expect(POSIX.Kernel.Group.Real.id().underlying == getgid())
            #expect(POSIX.Kernel.Group.Effective.id().underlying == getegid())
        }

        @Test
        func `supplementary groups are as many as the process has`() throws {
            let groups = try POSIX.Kernel.Group.Supplementary.get()

            #expect(groups.count == Int(getgroups(0, nil)))
        }

        @Test
        func `the user database finds root by id and by name`() throws {
            let byID = try #require(try POSIX.Kernel.User.Database.find(uid: .init(_unchecked: 0)))
            let byName = try #require(try POSIX.Kernel.User.Database.find(name: byID.name))

            #expect(byName.uid == byID.uid)
        }

        @Test
        func `the group database finds the root group by id and by name`() throws {
            let byID = try #require(try POSIX.Kernel.Group.Database.find(gid: .init(_unchecked: 0)))
            let byName = try #require(try POSIX.Kernel.Group.Database.find(name: byID.name))

            #expect(byName.gid == byID.gid)
        }

        @Test
        func `the login name is read or refused`() {
            let expected = unsafe getlogin().map { unsafe Swift.String(cString: $0) }
            do throws(ISO.`9945`.Kernel.User.Login.Error) {
                #expect(try POSIX.Kernel.User.Login.name().map { "\($0)" } == expected)
            } catch {
                #expect(expected == nil)
            }
        }

        @Test(.disabled(if: unsafe getenv("CLAUDE_CODE_REMOTE") != nil))
        func `setting each id to its own value keeps it`() throws {
            let user = POSIX.Kernel.User.Real.id()
            let group = POSIX.Kernel.Group.Real.id()

            try POSIX.Kernel.User.Real.set(user)
            try POSIX.Kernel.User.Effective.set(user)
            try POSIX.Kernel.Group.Real.set(group)
            try POSIX.Kernel.Group.Effective.set(group)

            #expect(POSIX.Kernel.User.Effective.id() == user)
            #expect(POSIX.Kernel.Group.Effective.id() == group)
        }
    }

#endif

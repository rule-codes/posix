extension POSIX.Kernel.Link.Symbolic {

    /// Whether a call on a path that names a symbolic link acts on the link's target or on the link itself.
    public enum Following: Sendable, Equatable {

        case followed

        case unfollowed
    }
}

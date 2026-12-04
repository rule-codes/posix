extension POSIX.Kernel.File.Control {

    /// Whether reads and writes on a descriptor wait (`O_NONBLOCK` clear) or return at once.
    public enum Blocking: Sendable, Equatable {

        case enabled

        case disabled
    }
}

extension POSIX.Kernel.Environment {

    public enum Existing: Sendable, Equatable {

        case replaced

        case kept
    }
}

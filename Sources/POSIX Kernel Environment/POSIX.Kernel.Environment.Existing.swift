extension POSIX.Kernel.Environment {

    /// What `set(_:to:existing:)` does with a value the variable already has.
    public enum Existing: Sendable, Equatable {

        case replaced

        case kept
    }
}

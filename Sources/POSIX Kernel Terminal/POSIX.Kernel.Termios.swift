#if !os(Windows)

    extension POSIX.Kernel {

        public enum Termios: Sendable {}
    }

#endif

#if !os(Windows)

    @_spi(Syscall) public import ISO_9945_Kernel_Terminal
    @_spi(Syscall) public import POSIX_Kernel_Descriptor

    extension POSIX.Kernel {

        public enum TTY: Sendable {}
    }

    extension POSIX.Kernel.TTY {

        public static func isTTY(_ descriptor: borrowing POSIX.Kernel.Descriptor) -> Bool {
            ISO.`9945`.Kernel.TTY.isTTY(descriptor)
        }
    }

#endif

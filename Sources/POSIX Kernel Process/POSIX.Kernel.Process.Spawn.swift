public import ISO_9945_Kernel_Process

extension POSIX.Kernel.Process {

    public enum Spawn: Sendable {}
}

extension POSIX.Kernel.Process.Spawn {

    @unsafe
    @inlinable
    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: this declaration binds a POSIX call whose C signature takes a pointer; the caller owns that memory and keeps it valid for the call.
    public static func spawn(
        path: UnsafePointer<Path.Char>,
        argv: UnsafePointer<UnsafePointer<Path.Char>?>,
        envp: UnsafePointer<UnsafePointer<Path.Char>?>
    ) throws(ISO.`9945`.Kernel.Process.Error) -> ISO.`9945`.Kernel.Process.ID {
        try unsafe ISO.`9945`.Kernel.Process.Spawn.spawn(path: path, argv: argv, envp: envp)
    }
}

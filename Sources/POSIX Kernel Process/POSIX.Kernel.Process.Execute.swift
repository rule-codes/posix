public import ISO_9945_Kernel_Process

extension POSIX.Kernel.Process {

    public enum Execute: Sendable {}
}

extension POSIX.Kernel.Process.Execute {

    @unsafe
    @inlinable
    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: this declaration binds a POSIX call whose C signature takes a pointer; the caller owns that memory and keeps it valid for the call.
    public static func execve(
        path: UnsafePointer<CChar>,
        argv: UnsafePointer<UnsafePointer<CChar>?>,
        envp: UnsafePointer<UnsafePointer<CChar>?>
    ) throws(ISO.`9945`.Kernel.Process.Error) {
        try unsafe ISO.`9945`.Kernel.Process.Execute.execve(path: path, argv: argv, envp: envp)
    }
}

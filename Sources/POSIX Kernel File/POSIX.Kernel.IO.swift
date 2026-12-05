public import ISO_9945_Kernel_File

extension POSIX.Kernel {

    public enum IO {}
}

extension POSIX.Kernel.IO {

    public typealias Blocking = ISO.`9945`.Kernel.IO.Blocking
}

extension POSIX.Kernel.IO {

    public typealias Error = ISO.`9945`.Kernel.IO.Error
}

extension POSIX.Kernel {

    @usableFromInline
    package protocol Coded: Interruptible {

        var code: Error::Error.Code { get }
    }
}

extension POSIX.Kernel.Coded {

    @inlinable
    package var isInterrupted: Bool { code.isInterrupted }
}

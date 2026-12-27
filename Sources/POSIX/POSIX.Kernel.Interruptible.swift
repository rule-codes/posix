extension POSIX.Kernel {

    @usableFromInline
    package protocol Interruptible: Swift.Error {

        var isInterrupted: Bool { get }
    }
}

extension POSIX.Kernel {

    @inlinable
    package static func uninterrupted<Value: ~Copyable, Failure: Interruptible>(
        _ call: () throws(Failure) -> Value
    ) throws(Failure) -> Value {
        while true {
            do throws(Failure) {
                return try call()
            } catch  where error.isInterrupted {
                continue
            }
        }
    }
}

extension Error::Error: POSIX.Kernel.Coded {}

extension ISO.`9945`.Kernel.File.Flush.Error: POSIX.Kernel.Coded {}

extension ISO.`9945`.Kernel.File.Open.Error: POSIX.Kernel.Coded {}

extension ISO.`9945`.Kernel.IO.Read.Error: POSIX.Kernel.Coded {}

extension ISO.`9945`.Kernel.IO.Write.Error: POSIX.Kernel.Coded {}

extension ISO.`9945`.Kernel.Pipe.Error: POSIX.Kernel.Coded {}

extension ISO.`9945`.Kernel.Socket.Error: POSIX.Kernel.Coded {}

extension ISO.`9945`.Kernel.Directory.Error: POSIX.Kernel.Interruptible {

    @inlinable
    package var isInterrupted: Bool {
        if case .platform(let error) = self { error.code.isInterrupted } else { false }
    }
}

extension ISO.`9945`.Kernel.File.Move.Error: POSIX.Kernel.Interruptible {

    @inlinable
    package var isInterrupted: Bool {
        if case .platform(let error) = self { error.code.isInterrupted } else { false }
    }
}

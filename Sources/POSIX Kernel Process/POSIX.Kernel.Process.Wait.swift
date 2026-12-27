public import ISO_9945_Kernel_Process

extension POSIX.Kernel.Process {

    public enum Wait: Sendable {}
}

extension POSIX.Kernel.Process.Wait {

    public typealias Kind = ISO.`9945`.Kernel.Process.Wait.Kind

    public typealias Options = ISO.`9945`.Kernel.Process.Wait.Options

    public typealias Result = ISO.`9945`.Kernel.Process.Wait.Result

    public typealias Selector = ISO.`9945`.Kernel.Process.Wait.Selector
}

extension ISO.`9945`.Kernel.Process.Error: POSIX.Kernel.Interruptible {}

extension POSIX.Kernel.Process.Wait {

    @inlinable
    public static func wait(
        _ selector: ISO.`9945`.Kernel.Process.Wait.Selector,
        options: ISO.`9945`.Kernel.Process.Wait.Options = []
    ) throws(ISO.`9945`.Kernel.Process.Error) -> ISO.`9945`.Kernel.Process.Wait.Result? {
        try POSIX.Kernel.uninterrupted { () throws(ISO.`9945`.Kernel.Process.Error) in
            try ISO.`9945`.Kernel.Process.Wait.wait(selector, options: options)
        }
    }
}

extension POSIX.Kernel.Process.Wait {

    @discardableResult
    @inlinable
    public static func exit(
        of process: ISO.`9945`.Kernel.Process.ID,
        options: ISO.`9945`.Kernel.Process.Wait.Options = []
    ) throws(ISO.`9945`.Kernel.Process.Error) -> Bool {
        try POSIX.Kernel.uninterrupted { () throws(ISO.`9945`.Kernel.Process.Error) in
            try ISO.`9945`.Kernel.Process.Wait.exit(of: process, options: options)
        }
    }
}

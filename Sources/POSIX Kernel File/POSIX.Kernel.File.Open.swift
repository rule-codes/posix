public import ISO_9945_Kernel_File

extension POSIX.Kernel.File {

    public enum Open {}
}

extension POSIX.Kernel.File.Open {

    public typealias Error = ISO.`9945`.Kernel.File.Open.Error

    public typealias Mode = ISO.`9945`.Kernel.File.Open.Mode

    public typealias Options = ISO.`9945`.Kernel.File.Open.Options
}

extension POSIX.Kernel.File.Open {

    public static func open(
        path: borrowing Path.Borrowed,
        mode: ISO.`9945`.Kernel.File.Open.Mode,
        permissions: ISO.`9945`.Kernel.File.Permissions,
        options: ISO.`9945`.Kernel.File.Open.Options
    ) throws(ISO.`9945`.Kernel.File.Open.Error) -> ISO.`9945`.Kernel.Descriptor {
        while true {
            do throws(ISO.`9945`.Kernel.File.Open.Error) {
                return try ISO.`9945`.Kernel.File.Open.open(
                    path: path,
                    mode: mode,
                    options: options,
                    permissions: permissions
                )
            } catch {

                if case .platform(let primitiveError) = error,
                    primitiveError.code.isInterrupted
                {
                    continue
                }
                throw error
            }
        }
    }

    @available(*, deprecated, message: "rewrite: open(path: $0, mode: $1, permissions: $3, options: $2)")
    public static func open(
        path: borrowing Path.Borrowed,
        mode: ISO.`9945`.Kernel.File.Open.Mode,
        options: ISO.`9945`.Kernel.File.Open.Options,
        permissions: ISO.`9945`.Kernel.File.Permissions
    ) throws(ISO.`9945`.Kernel.File.Open.Error) -> ISO.`9945`.Kernel.Descriptor {
        try open(path: path, mode: mode, permissions: permissions, options: options)
    }
}

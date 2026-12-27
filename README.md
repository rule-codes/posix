# posix

Use this package when you make POSIX system calls from Swift and want calls that a signal interrupts to be finished for you.

Class: composition.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/posix", branch: "main")`
- `.product(name: "POSIX", package: "posix")`
- `.product(name: "POSIX Kernel Descriptor", package: "posix")`
- `.product(name: "POSIX Kernel File", package: "posix")`
- `.product(name: "POSIX Kernel Directory", package: "posix")`
- `.product(name: "POSIX Kernel Lock", package: "posix")`
- `.product(name: "POSIX Kernel Poll", package: "posix")`
- `.product(name: "POSIX Kernel Socket", package: "posix")`
- `.product(name: "POSIX Kernel Memory", package: "posix")`
- `.product(name: "POSIX Kernel Signal", package: "posix")`
- `.product(name: "POSIX Kernel Process", package: "posix")`
- `.product(name: "POSIX Kernel Thread", package: "posix")`
- `.product(name: "POSIX Kernel Terminal", package: "posix")`
- `.product(name: "POSIX Kernel Environment", package: "posix")`
- `.product(name: "POSIX Kernel System", package: "posix")`
- `.product(name: "POSIX Kernel Glob", package: "posix")`, which needs `traits: ["Glob"]` on the `.package` line
- `.product(name: "POSIX Kernel Identity", package: "posix")`
- `.product(name: "POSIX Loader", package: "posix")`, which needs `traits: ["Loader"]` on the `.package` line
- `.product(name: "POSIX Test Support", package: "posix")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Lazy` here has the same name as the one of guillermomuntaner/Burritos; to use both, write:

`.product(name: "Burritos", package: "Burritos", moduleAliases: ["Lazy": "BurritosLazy"])`

Module `Path` here has the same name as the one of mxcl/path.swift; to use both, write:

`.product(name: "Path", package: "path.swift", moduleAliases: ["Path": "MXPath"])`

Module `Path` here has the same name as the one of mxcl/swift-sh, and no alias is known to build both into one app.

Module `Storage` here has the same name as the one of supabase/supabase-swift; to use both, write:

`.product(name: "Storage", package: "supabase-swift", moduleAliases: ["Storage": "SupabaseStorage"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `POSIX` (library)
- `POSIX Kernel Descriptor` (library)
- `POSIX Kernel File` (library)
- `POSIX Kernel Directory` (library)
- `POSIX Kernel Lock` (library)
- `POSIX Kernel Poll` (library)
- `POSIX Kernel Socket` (library)
- `POSIX Kernel Memory` (library)
- `POSIX Kernel Signal` (library)
- `POSIX Kernel Process` (library)
- `POSIX Kernel Thread` (library)
- `POSIX Kernel Terminal` (library)
- `POSIX Kernel Environment` (library)
- `POSIX Kernel System` (library)
- `POSIX Kernel Glob` (library)
- `POSIX Kernel Identity` (library)
- `POSIX Loader` (library)
- `POSIX Test Support` (library)

## Traits

- `Loader`
- `Glob`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### POSIX

- `POSIX` (enum)
- `POSIX.Kernel` (enum)
- `POSIX.Kernel.File` (enum)
- `POSIX.Kernel.Permission` (typealias)
- `POSIX.Kernel.Storage` (typealias)

### POSIX_Kernel_Descriptor

- `ISO.9945.Kernel.Descriptor.Interest` (struct)
- `POSIX.Kernel.Close` (enum)
- `POSIX.Kernel.Close.Error` (enum)
- `POSIX.Kernel.Descriptor` (typealias)

### POSIX_Kernel_Directory

- `POSIX.Kernel.Directory` (enum)
- `POSIX.Kernel.Directory.Create` (enum)
- `POSIX.Kernel.Directory.Create.Error` (typealias)
- `POSIX.Kernel.Directory.Entry` (typealias)
- `POSIX.Kernel.Directory.Error` (typealias)
- `POSIX.Kernel.Directory.Remove` (enum)
- `POSIX.Kernel.Directory.Remove.Error` (typealias)
- `POSIX.Kernel.Directory.Stream` (typealias)
- `POSIX.Kernel.Directory.Working` (enum)
- `POSIX.Kernel.Directory.Working.Error` (typealias)

### POSIX_Kernel_Environment

- `POSIX.Kernel.Environment` (enum)
- `POSIX.Kernel.Environment.Entries` (typealias)
- `POSIX.Kernel.Environment.Entry` (typealias)
- `POSIX.Kernel.Environment.Error` (typealias)
- `POSIX.Kernel.Environment.Existing` (enum)

### POSIX_Kernel_File

- `POSIX.Kernel.Device` (typealias)
- `POSIX.Kernel.File.Attributes` (enum)
- `POSIX.Kernel.File.Attributes.Error` (typealias)
- `POSIX.Kernel.File.Chown` (enum)
- `POSIX.Kernel.File.Chown.Error` (typealias)
- `POSIX.Kernel.File.Control` (enum)
- `POSIX.Kernel.File.Control.Blocking` (enum)
- `POSIX.Kernel.File.Control.Error` (typealias)
- `POSIX.Kernel.File.Delete` (enum)
- `POSIX.Kernel.File.Delete.Error` (typealias)
- `POSIX.Kernel.File.Delta` (typealias)
- `POSIX.Kernel.File.Descriptor` (typealias)
- `POSIX.Kernel.File.Flush` (enum)
- `POSIX.Kernel.File.Flush.Error` (typealias)
- `POSIX.Kernel.File.Move` (enum)
- `POSIX.Kernel.File.Move.Error` (typealias)
- `POSIX.Kernel.File.Offset` (typealias)
- `POSIX.Kernel.File.Open` (enum)
- `POSIX.Kernel.File.Open.Error` (typealias)
- `POSIX.Kernel.File.Open.Mode` (typealias)
- `POSIX.Kernel.File.Open.Options` (typealias)
- `POSIX.Kernel.File.Permissions` (typealias)
- `POSIX.Kernel.File.Seek` (enum)
- `POSIX.Kernel.File.Seek.Error` (typealias)
- `POSIX.Kernel.File.Seek.Whence` (typealias)
- `POSIX.Kernel.File.Size` (typealias)
- `POSIX.Kernel.File.Stats` (typealias)
- `POSIX.Kernel.File.System` (typealias)
- `POSIX.Kernel.File.Times` (enum)
- `POSIX.Kernel.File.Times.Error` (typealias)
- `POSIX.Kernel.File.Truncate` (enum)
- `POSIX.Kernel.IO` (enum)
- `POSIX.Kernel.IO.Blocking` (typealias)
- `POSIX.Kernel.IO.Error` (typealias)
- `POSIX.Kernel.IO.Read` (enum)
- `POSIX.Kernel.IO.Read.Error` (typealias)
- `POSIX.Kernel.IO.Write` (enum)
- `POSIX.Kernel.IO.Write.Error` (typealias)
- `POSIX.Kernel.Inode` (typealias)
- `POSIX.Kernel.Link` (enum)
- `POSIX.Kernel.Link.Count` (typealias)
- `POSIX.Kernel.Link.Error` (typealias)
- `POSIX.Kernel.Link.Symbolic` (enum)
- `POSIX.Kernel.Link.Symbolic.Error` (typealias)
- `POSIX.Kernel.Link.Symbolic.Following` (enum)
- `POSIX.Kernel.Pipe` (enum)
- `POSIX.Kernel.Pipe.Descriptors` (typealias)
- `POSIX.Kernel.Pipe.Error` (typealias)

### POSIX_Kernel_Identity

- `POSIX.Kernel.Group` (enum)
- `POSIX.Kernel.Group.Database` (enum)
- `POSIX.Kernel.Group.Database.Entry` (typealias)
- `POSIX.Kernel.Group.Effective` (enum)
- `POSIX.Kernel.Group.ID` (typealias)
- `POSIX.Kernel.Group.Real` (enum)
- `POSIX.Kernel.Group.Supplementary` (enum)
- `POSIX.Kernel.User` (enum)
- `POSIX.Kernel.User.Database` (enum)
- `POSIX.Kernel.User.Database.Entry` (typealias)
- `POSIX.Kernel.User.Effective` (enum)
- `POSIX.Kernel.User.ID` (typealias)
- `POSIX.Kernel.User.Login` (enum)
- `POSIX.Kernel.User.Real` (enum)

### POSIX_Kernel_Lock

- `POSIX.Kernel.Lock` (enum)
- `POSIX.Kernel.Lock.Acquire` (typealias)
- `POSIX.Kernel.Lock.Error` (typealias)
- `POSIX.Kernel.Lock.Immediate` (enum)
- `POSIX.Kernel.Lock.Kind` (typealias)
- `POSIX.Kernel.Lock.Range` (typealias)
- `POSIX.Kernel.Lock.Scope` (typealias)
- `POSIX.Kernel.Lock.Token` (typealias)

### POSIX_Kernel_Memory

- `POSIX.Kernel.Memory` (enum)
- `POSIX.Kernel.Memory.Address` (typealias)
- `POSIX.Kernel.Memory.Allocation` (typealias)
- `POSIX.Kernel.Memory.Lock` (enum)
- `POSIX.Kernel.Memory.Lock.All` (enum)
- `POSIX.Kernel.Memory.Lock.All.Options` (typealias)
- `POSIX.Kernel.Memory.Lock.Error` (typealias)
- `POSIX.Kernel.Memory.Map` (enum)
- `POSIX.Kernel.Memory.Map.Access` (typealias)
- `POSIX.Kernel.Memory.Map.Advice` (typealias)
- `POSIX.Kernel.Memory.Map.Anonymous` (enum)
- `POSIX.Kernel.Memory.Map.Error` (typealias)
- `POSIX.Kernel.Memory.Map.Options` (typealias)
- `POSIX.Kernel.Memory.Map.Protection` (typealias)
- `POSIX.Kernel.Memory.Map.Region` (typealias)
- `POSIX.Kernel.Memory.Map.Safety` (typealias)
- `POSIX.Kernel.Memory.Map.Sharing` (typealias)
- `POSIX.Kernel.Memory.Map.Sync` (typealias)
- `POSIX.Kernel.Memory.Shared` (enum)
- `POSIX.Kernel.Memory.Shared.Access` (typealias)
- `POSIX.Kernel.Memory.Shared.Error` (typealias)
- `POSIX.Kernel.Memory.Shared.Options` (typealias)

### POSIX_Kernel_Poll

- `POSIX.Kernel.Poll` (enum)
- `POSIX.Kernel.Poll.Entry` (typealias)
- `POSIX.Kernel.Poll.Events` (typealias)

### POSIX_Kernel_Process

- `POSIX.Kernel.Process` (enum)
- `POSIX.Kernel.Process.Error` (typealias)
- `POSIX.Kernel.Process.Exit` (enum)
- `POSIX.Kernel.Process.Group` (enum)
- `POSIX.Kernel.Process.Group.ID` (typealias)
- `POSIX.Kernel.Process.Group.Process` (typealias)
- `POSIX.Kernel.Process.Group.Target` (typealias)
- `POSIX.Kernel.Process.ID` (typealias)
- `POSIX.Kernel.Process.Kill` (enum)
- `POSIX.Kernel.Process.Session` (enum)
- `POSIX.Kernel.Process.Session.ID` (typealias)
- `POSIX.Kernel.Process.Spawn` (enum)
- `POSIX.Kernel.Process.Status` (typealias)
- `POSIX.Kernel.Process.Wait` (enum)
- `POSIX.Kernel.Process.Wait.Kind` (typealias)
- `POSIX.Kernel.Process.Wait.Options` (typealias)
- `POSIX.Kernel.Process.Wait.Result` (typealias)
- `POSIX.Kernel.Process.Wait.Selector` (typealias)

### POSIX_Kernel_Signal

- `POSIX.Kernel.Signal` (enum)
- `POSIX.Kernel.Signal.Action` (enum)
- `POSIX.Kernel.Signal.Action.Configuration` (typealias)
- `POSIX.Kernel.Signal.Action.Handler` (typealias)
- `POSIX.Kernel.Signal.Action.Options` (typealias)
- `POSIX.Kernel.Signal.Error` (typealias)
- `POSIX.Kernel.Signal.Information` (typealias)
- `POSIX.Kernel.Signal.Mask` (enum)
- `POSIX.Kernel.Signal.Mask.How` (typealias)
- `POSIX.Kernel.Signal.Number` (typealias)
- `POSIX.Kernel.Signal.Send` (enum)
- `POSIX.Kernel.Signal.Set` (typealias)

### POSIX_Kernel_Socket

- `POSIX.Kernel.Socket` (enum)
- `POSIX.Kernel.Socket.Accept` (enum)
- `POSIX.Kernel.Socket.Address` (typealias)
- `POSIX.Kernel.Socket.Backlog` (typealias)
- `POSIX.Kernel.Socket.Bind` (typealias)
- `POSIX.Kernel.Socket.Connect` (enum)
- `POSIX.Kernel.Socket.Connect.Start` (enum)
- `POSIX.Kernel.Socket.Create` (typealias)
- `POSIX.Kernel.Socket.Descriptor` (typealias)
- `POSIX.Kernel.Socket.Error` (typealias)
- `POSIX.Kernel.Socket.Kind` (typealias)
- `POSIX.Kernel.Socket.Listen` (typealias)
- `POSIX.Kernel.Socket.Name` (typealias)
- `POSIX.Kernel.Socket.Receive` (enum)
- `POSIX.Kernel.Socket.Send` (enum)
- `POSIX.Kernel.Socket.Shutdown` (typealias)

### POSIX_Kernel_System

- `POSIX.Kernel.Resource` (typealias)

### POSIX_Kernel_Terminal

- `POSIX.Kernel.TTY` (enum)
- `POSIX.Kernel.TTY.Size` (enum)
- `POSIX.Kernel.Termios` (enum)
- `POSIX.Kernel.Termios.Attributes` (enum)
- `POSIX.Kernel.Termios.Attributes.Action` (typealias)
- `POSIX.Kernel.Termios.Attributes.Storage` (typealias)

### POSIX_Kernel_Thread

- `POSIX.Kernel.Thread` (enum)
- `POSIX.Kernel.Thread.Attributes` (typealias)
- `POSIX.Kernel.Thread.Condition` (typealias)
- `POSIX.Kernel.Thread.Error` (typealias)
- `POSIX.Kernel.Thread.Handle` (typealias)
- `POSIX.Kernel.Thread.Key` (typealias)
- `POSIX.Kernel.Thread.Mutex` (typealias)
- `POSIX.Kernel.Thread.Scheduling` (typealias)

### POSIX_Loader

- `POSIX.Loader` (enum)
- `POSIX.Loader.Error` (typealias)
- `POSIX.Loader.Library` (enum)
- `POSIX.Loader.Library.Handle` (typealias)
- `POSIX.Loader.Library.Options` (typealias)

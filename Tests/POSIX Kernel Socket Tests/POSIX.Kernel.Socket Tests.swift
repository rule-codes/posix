#if !os(Windows)

    import Error
    @_spi(Syscall) import ISO_9945
    import ISO_9945_C_Library
    import ISO_9945_Kernel_File
    import ISO_9945_Kernel_Socket
    import ISO_9945_Kernel_Socket_Address
    import POSIX_Kernel_Poll
    import POSIX_Kernel_Socket
    import Standard_Library_Extensions_Test_Support
    import Testing

    private typealias Socket = POSIX.Kernel.Socket

    private let payload: [Byte] = [1, 2, 3].map { Byte(bitPattern: UInt8($0)) }

    private let hasIPv6: Bool = {
        do {
            _ = try Socket.Create.create(domain: .inet6, kind: .datagram)
            return true
        } catch {
            return false
        }
    }()

    private func listener() throws -> ISO.`9945`.Kernel.Descriptor {
        let listener = try Socket.Create.create(domain: .inet, kind: .stream)
        try Socket.Bind.bind(listener, address: Socket.Address.IPv4.loopback(port: 0))
        try Socket.Listen.listen(listener, backlog: 1)
        return listener
    }

    private func sendAndAwaitRefusal(_ client: borrowing ISO.`9945`.Kernel.Descriptor) throws {
        _ = try POSIX.Kernel.Socket.Send.send(client, from: payload.span)
        var entries = [POSIX.Kernel.Poll.Entry(client, requested: .input)]
        #expect(try POSIX.Kernel.Poll.poll(&entries, timeout: -1) == 1)
    }

    @Suite
    struct `POSIX.Kernel.Socket Tests` {
        @Test
        func `bytes sent over an accepted connection are received`() throws {
            let listening = try listener()
            let local = try Socket.Name.local(listening)
            let client = try Socket.Create.create(domain: .inet, kind: .stream)
            try POSIX.Kernel.Socket.Connect.connect(client, address: local.address, length: local.length)
            let accepted = try POSIX.Kernel.Socket.Accept.accept(listening)
            try POSIX.Kernel.Socket.Connect.finish(client)

            #expect(try POSIX.Kernel.Socket.Send.send(client, from: payload.span) == 3)
            var first = [Byte](repeating: Byte(bitPattern: 0), count: 3)
            var target = first.mutableSpan
            #expect(try POSIX.Kernel.Socket.Receive.receive(accepted.descriptor, into: &target) == 3)
            #expect(first == payload)

            _ = try POSIX.Kernel.Socket.Send.send(client, from: payload.span)
            let second = try [Byte](capacity: 3) { output throws(ISO.`9945`.Kernel.Socket.Error) in
                _ = try POSIX.Kernel.Socket.Receive.receive(accepted.descriptor, into: &output)
            }
            #expect(second == payload)
        }

        @Test
        func `an accepted socket has the options it was accepted with`() throws {
            let listening = try listener()
            let local = try Socket.Name.local(listening)
            let client = try Socket.Create.create(domain: .inet, kind: .stream)
            try POSIX.Kernel.Socket.Connect.connect(client, address: local.address, length: local.length)
            let accepted = try Socket.Accept.accept(listening, options: .nonBlock)
            let status = fcntl(accepted._rawValue, F_GETFL)
            let inheritance = fcntl(accepted._rawValue, F_GETFD)
            #expect(status & O_NONBLOCK != 0)
            #expect(inheritance & FD_CLOEXEC == 0)
        }

        @Test
        func `the typed IPv4 connect and the started connect reach a listener`() throws {
            let listening = try listener()
            let local = try Socket.Name.local(listening)
            let port = try #require(local.address.ipv4?.port)
            let typed = try Socket.Create.create(domain: .inet, kind: .stream)
            try POSIX.Kernel.Socket.Connect.connect(typed, address: Socket.Address.IPv4.loopback(port: port))
            #expect(try Socket.Name.peer(typed).address.ipv4?.port == port)
            let accepted = try POSIX.Kernel.Socket.Accept.accept(listening)
            #expect(try Socket.Name.local(accepted.descriptor).address.ipv4?.port == port)

            let started = try Socket.Create.create(domain: .inet, kind: .stream)
            _ = try POSIX.Kernel.Socket.Connect.start(started, address: local.address, length: local.length)
            try POSIX.Kernel.Socket.Connect.wait(started)
            try POSIX.Kernel.Socket.Connect.finish(started)
            #expect(try Socket.Name.peer(started).address.ipv4?.port == port)
        }

        @Test
        func `the typed Unix connect reaches a listener and the IPv6 one passes a refusal on`() throws {
            let refusing = try Socket.Create.create(domain: .inet, kind: .stream)
            #expect(throws: Socket.Error.self) {
                try POSIX.Kernel.Socket.Connect.connect(refusing, address: Socket.Address.IPv6.loopback(port: 1))
            }

            let path = "/tmp/posix-socket-\(getpid())"
            let unix = try Socket.Address.Unix(path: .init(path))
            let server = try Socket.Create.create(domain: .unix, kind: .stream)
            try Socket.Bind.bind(server, address: unix)
            try Socket.Listen.listen(server, backlog: 1)
            let client = try Socket.Create.create(domain: .unix, kind: .stream)
            try POSIX.Kernel.Socket.Connect.connect(client, address: unix)
            #expect(try Socket.Name.peer(client).address.unix?.path.description == path)
        }

        @Test
        func `a started connect passes a refusal on`() throws {
            let bound = try Socket.Create.create(domain: .inet, kind: .stream)
            try Socket.Bind.bind(bound, address: Socket.Address.IPv4.loopback(port: 0))
            let local = try Socket.Name.local(bound)
            let client = try Socket.Create.create(domain: .inet, kind: .stream)

            #expect(throws: Socket.Error.self) {
                _ = try POSIX.Kernel.Socket.Connect.start(client, address: local.address, length: local.length)
            }
        }

        @Test
        func `a datagram sent to an address is received with its sender`() throws {
            let receiver = try Socket.Create.create(domain: .inet, kind: .datagram)
            try Socket.Bind.bind(receiver, address: Socket.Address.IPv4.loopback(port: 0))
            let local = try Socket.Name.local(receiver)
            let sender = try Socket.Create.create(domain: .inet, kind: .datagram)
            try Socket.Bind.bind(sender, address: Socket.Address.IPv4.loopback(port: 0))
            let from = try #require(try Socket.Name.local(sender).address.ipv4?.port)

            #expect(try POSIX.Kernel.Socket.Send.to(sender, from: payload.span, address: local.address, addressLength: local.length) == 3)
            var first = [Byte](repeating: Byte(bitPattern: 0), count: 3)
            var target = first.mutableSpan
            let received = try POSIX.Kernel.Socket.Receive.from(receiver, into: &target)
            #expect(received.address.ipv4?.port == from)
            #expect(first == payload)

            _ = try POSIX.Kernel.Socket.Send.to(sender, from: payload.span, address: local.address, addressLength: local.length)
            var sender2: Socket.Address.Storage?
            let second = try [Byte](capacity: 3) { output throws(ISO.`9945`.Kernel.Socket.Error) in
                sender2 = try POSIX.Kernel.Socket.Receive.from(receiver, into: &output).address
            }
            #expect(second == payload)
            #expect(sender2?.ipv4?.port == from)
        }

        @Test
        func `a message without a destination is refused and a message not yet sent is not received`() throws {
            let socket = try Socket.Create.create(domain: .inet, kind: .datagram)
            var header = ISO.`9945`.Kernel.Socket.Message.Header()

            #expect(throws: Socket.Error.self) {
                _ = try POSIX.Kernel.Socket.Send.message(socket, header: &header)
            }
            #expect(throws: Socket.Error.self) {
                _ = try POSIX.Kernel.Socket.Receive.message(socket, header: &header, options: .dontWait)
            }
        }
    }

    extension `POSIX.Kernel.Socket Tests` {
        @Test
        func `a datagram longer than the output fills it and gives its own length`() throws {
            let receiver = try Socket.Create.create(domain: .inet, kind: .datagram)
            try Socket.Bind.bind(receiver, address: Socket.Address.IPv4.loopback(port: 0))
            let local = try Socket.Name.local(receiver)
            let sender = try Socket.Create.create(domain: .inet, kind: .datagram)
            for _ in 0..<2 {
                _ = try POSIX.Kernel.Socket.Send.to(sender, from: payload.span, address: local.address, addressLength: local.length)
            }

            var counts: [Cardinal] = []
            let first = try [Byte](capacity: 2) { output throws(ISO.`9945`.Kernel.Socket.Error) in
                counts.append(try POSIX.Kernel.Socket.Receive.receive(receiver, into: &output, options: .truncate))
            }
            let second = try [Byte](capacity: 2) { output throws(ISO.`9945`.Kernel.Socket.Error) in
                counts.append(try POSIX.Kernel.Socket.Receive.from(receiver, into: &output, options: .truncate).count)
            }
            #expect(first == Array(payload.prefix(2)))
            #expect(second == Array(payload.prefix(2)))
            #if os(Linux)
                #expect(counts == [3, 3])
            #endif
        }

        @Test
        func `an interrupted connect waits for the connection and another failure is passed on`() throws {
            let listening = try listener()
            let local = try Socket.Name.local(listening)
            let client = try Socket.Create.create(domain: .inet, kind: .stream)
            try POSIX.Kernel.Socket.Connect.connect(client) { () throws(Socket.Error) in
                try ISO.`9945`.Kernel.Socket.Connect.connect(client, address: local.address, length: local.length)
                throw .interrupted
            }
            #expect(try Socket.Name.peer(client).address.ipv4?.port == local.address.ipv4?.port)

            #expect(throws: Socket.Error(code: .ECONNREFUSED)) {
                try POSIX.Kernel.Socket.Connect.connect(client) { () throws(Socket.Error) in
                    throw Socket.Error(code: .ECONNREFUSED)
                }
            }
        }

        @Test(.hang)
        func `finishing and waiting give the error the socket holds`() throws {
            let refusing = try Socket.Create.create(domain: .inet, kind: .datagram)
            try Socket.Bind.bind(refusing, address: Socket.Address.IPv4.loopback(port: 0))
            let local = try Socket.Name.local(refusing)
            try POSIX.Kernel.Socket.Connect.connect(refusing, address: Socket.Address.IPv4.loopback(port: 9))
            let client = try Socket.Create.create(domain: .inet, kind: .datagram)
            try POSIX.Kernel.Socket.Connect.connect(client, address: local.address, length: local.length)

            try sendAndAwaitRefusal(client)
            #expect(throws: Socket.Error(code: .ECONNREFUSED)) {
                try POSIX.Kernel.Socket.Connect.finish(client)
            }
            try sendAndAwaitRefusal(client)
            #expect(throws: Socket.Error(code: .ECONNREFUSED)) {
                try POSIX.Kernel.Socket.Connect.wait(client)
            }
            try sendAndAwaitRefusal(client)
            #expect(throws: Socket.Error(code: .ECONNREFUSED)) {
                try POSIX.Kernel.Socket.Connect.connect(client) { () throws(Socket.Error) in throw .interrupted }
            }
        }

        @Test
        func `waiting for a connection passes a refused poll on`() async {
            await #expect(processExitsWith: .success) {
                let client = try Socket.Create.create(domain: .inet, kind: .stream)
                #if os(Linux)
                    let files = __rlimit_resource_t(RLIMIT_NOFILE.rawValue)
                #else
                    let files = RLIMIT_NOFILE
                #endif
                var usual = rlimit()
                try #require(unsafe getrlimit(files, &usual) == 0)
                var none = rlimit(rlim_cur: 0, rlim_max: usual.rlim_max)
                try #require(unsafe setrlimit(files, &none) == 0)
                defer { unsafe setrlimit(files, &usual) }
                let error = #expect(throws: Socket.Error.self) {
                    try POSIX.Kernel.Socket.Connect.wait(client)
                }
                #expect(error?.code == .EINVAL)
            }
        }

        @Test
        func `a connect started when the listener is full is pending`() throws {
            let listening = try listener()
            let local = try Socket.Name.local(listening)
            var states: [POSIX.Kernel.Socket.Connect.Start] = []
            while states.count < 16, states.last != .pending {
                let client = try Socket.Create.create(domain: .inet, kind: .stream)
                try #require(fcntl(client._rawValue, F_SETFL, O_NONBLOCK) == 0)
                states.append(try POSIX.Kernel.Socket.Connect.start(client, address: local.address, length: local.length))
            }
            #expect(states.last == .pending)
        }
    }

    extension `POSIX.Kernel.Socket Tests` {
        @Test(.enabled(if: hasIPv6))
        func `the typed IPv6 connect gives a datagram socket its peer`() throws {
            let client = try Socket.Create.create(domain: .inet6, kind: .datagram)
            try POSIX.Kernel.Socket.Connect.connect(client, address: Socket.Address.IPv6.loopback(port: 9))
            #expect(try Socket.Name.peer(client).address.ipv6?.port == 9)
        }

        @Test
        func `a message without room for bytes is sent and received and counts none`() throws {
            let receiver = try Socket.Create.create(domain: .inet, kind: .datagram)
            try Socket.Bind.bind(receiver, address: Socket.Address.IPv4.loopback(port: 0))
            let local = try Socket.Name.local(receiver)
            let sender = try Socket.Create.create(domain: .inet, kind: .datagram)
            _ = try POSIX.Kernel.Socket.Send.to(sender, from: payload.span, address: local.address, addressLength: local.length)

            try POSIX.Kernel.Socket.Connect.connect(sender, address: local.address, length: local.length)

            var segment = unsafe ISO.`9945`.Kernel.IO.Vector.Segment(base: nil, length: 0)
            try withUnsafeMutablePointer(to: &segment) { segment throws in
                var header = ISO.`9945`.Kernel.Socket.Message.Header()
                header.vectors = unsafe .init(pointer: segment, count: 1)
                #expect(try POSIX.Kernel.Socket.Receive.message(receiver, header: &header) == 0)
                #expect(try POSIX.Kernel.Socket.Send.message(sender, header: &header) == 0)
                #expect(try POSIX.Kernel.Socket.Receive.message(receiver, header: &header) == 0)
            }
        }

        @Test
        func `a message without segments counts none on Linux and is refused on Darwin`() throws {
            let receiver = try Socket.Create.create(domain: .inet, kind: .datagram)
            try Socket.Bind.bind(receiver, address: Socket.Address.IPv4.loopback(port: 0))
            let local = try Socket.Name.local(receiver)
            let sender = try Socket.Create.create(domain: .inet, kind: .datagram)
            try POSIX.Kernel.Socket.Connect.connect(sender, address: local.address, length: local.length)

            var header = ISO.`9945`.Kernel.Socket.Message.Header()
            #if canImport(Darwin)
                #expect(throws: Socket.Error(code: .EMSGSIZE)) {
                    _ = try POSIX.Kernel.Socket.Send.message(sender, header: &header)
                }
                #expect(throws: Socket.Error(code: .EMSGSIZE)) {
                    _ = try POSIX.Kernel.Socket.Receive.message(receiver, header: &header)
                }
            #else
                #expect(try POSIX.Kernel.Socket.Send.message(sender, header: &header) == 0)
                #expect(try POSIX.Kernel.Socket.Receive.message(receiver, header: &header) == 0)
            #endif
        }
    }

#endif

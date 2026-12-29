#if HTTPClient
    import Akamai_Edge_Grid
    import Akamai_Edge_Grid_HTTP_Client
    import Byte
    import HTTP
    import HTTP_Client
    import IETF_RFC_3986
    import IETF_RFC_9110
    import Testing

    @Suite
    struct `HTTP.Client.signed Tests` {
        typealias Request = IETF.RFC.`9110`.Message.Request<[Byte]>

        actor Wire {
            var sent: [Request] = []
            func record(_ request: Request) { sent.append(request) }
        }

        static let host = "https://akaa-baseurl-xxxxxxxxxxx-xxxxxxxxxxxxx.luna.akamaiapis.net"

        static func client(over wire: Wire) -> HTTP.Client {
            let transport = HTTP.Client { request throws(HTTP.Client.Error) in
                await wire.record(request)
                return IETF.RFC.`9110`.Message.Response(status: .init(200))
            }
            return transport.signed(
                by: .init(
                    client: "akab-client-token-xxx-xxxxxxxxxxxxxxxx",
                    secret: "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx=",
                    access: "akab-access-token-xxx-xxxxxxxxxxxxxxxx"
                ),
                headers: ["X-Test1", "X-Test2", "X-Test3"].map { .init(unchecked: $0) },
                now: { 1_395_430_461 },
                nonce: { .init("nonce-xx-xxxx-xxxx-xxxx-xxxxxxxxxxxx") }
            )
        }

        static func sent(
            _ path: String,
            by method: IETF.RFC.`9110`.Method = .get,
            headers: [(String, String)] = [],
            body: String? = nil
        ) async throws -> Request {
            let wire = Wire()
            var request = Request(method: method, target: .resource(IETF.RFC.`3986`.URI(unchecked: host + path)))
            for (name, value) in headers { request.headers.append(.init(name: .init(unchecked: name), value: .init(unchecked: value))) }
            if let body { request.content = body.utf8.map { Byte($0) } }
            _ = try await client(over: wire).send(request)
            return try #require(await wire.sent.first)
        }

        static func signature(_ request: Request) -> String? {
            let fields = request.headers[.authorization]
            #expect(fields.count == 1)
            return fields.first?.text.split(separator: "signature=").last.map(String.init)
        }

        @Test(
            arguments: [
                ("/", "tL+y4hxyHxgWVD30X3pWnGKHcPzmrIF+LThiAOhMxYU="),
                ("", "tL+y4hxyHxgWVD30X3pWnGKHcPzmrIF+LThiAOhMxYU="),
                ("/testapi/v1/t1?p1=1&p2=2", "hKDH1UlnQySSHjvIcZpDMbQHihTQ0XyVAKZaApabdeA="),
                ("/testapi/v1/configs/111;222;333?from=12345&limit=200000", "pmQF7Is2+O4r/mMojPR4yeF58BrempNNoBX5/DT0Fxs="),
            ]
        )
        func `an address of Akamai's suite gets Akamai's signature, and is sent as it was signed`(path: String, signature: String) async throws {
            let request = try await Self.sent(path)
            #expect(Self.signature(request) == signature)
            #expect(request.target == .resource(IETF.RFC.`3986`.URI(unchecked: Self.host + (path.isEmpty ? "/" : path))))
        }

        @Test
        func `a body is signed for a POST alone, and an older signature is replaced`() async throws {
            let posted = try await Self.sent("/testapi/v1/t3", by: .post, headers: [("Authorization", "old")], body: String(repeating: "data", count: 8))
            #expect(Self.signature(posted) == "hXm4iCxtpN22m4cbZb4lVLW5rhX8Ca82vCFqXzSTPe4=")
            let put = try await Self.sent("/testapi/v1/t6", by: .put, body: String(repeating: "P", count: 31))
            #expect(Self.signature(put) == "GNBWEYSEWOLtu+7dD52da2C39aX/Jchpon3K/AmBqBU=")
        }

        @Test
        func `only the named headers are signed, in the order they were named in`() async throws {
            let headers = [("x-test2", "t2"), ("X-Test1", "t1"), ("X-Test3", "t3"), ("X-Extra", "this won't be included")]
            let request = try await Self.sent("/testapi/v1/t5", headers: headers)
            #expect(Self.signature(request) == "Knd/jc0A5Ghhizjayr0AUUvl2MZjBpS3FDSzvtq4Ixc=")
        }
    }
#endif

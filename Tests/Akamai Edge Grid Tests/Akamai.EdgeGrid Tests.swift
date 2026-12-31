import Akamai_Edge_Grid
import IETF_RFC_3986
import Testing

@Suite
struct `Akamai.EdgeGrid Tests` {
    struct Example: Sendable, CustomTestStringConvertible {
        let testDescription: String
        let method: String
        let path: String
        let headers: [Akamai.EdgeGrid.Header]
        let body: String
        let signature: String

        init(_ name: String, _ method: String, _ path: String, _ headers: [Akamai.EdgeGrid.Header], _ body: String, _ signature: String) {
            self.testDescription = name
            self.method = method
            self.path = path
            self.headers = headers
            self.body = body
            self.signature = signature
        }
    }

    static let credential = Akamai.EdgeGrid.Credential(
        client: "akab-client-token-xxx-xxxxxxxxxxxxxxxx",
        secret: "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx=",
        access: "akab-access-token-xxx-xxxxxxxxxxxxxxxx"
    )
    static let start =
        "EG1-HMAC-SHA256 client_token=akab-client-token-xxx-xxxxxxxxxxxxxxxx;access_token=akab-access-token-xxx-xxxxxxxxxxxxxxxx;"
        + "timestamp=20140321T19:34:21+0000;nonce=nonce-xx-xxxx-xxxx-xxxx-xxxxxxxxxxxx;signature="

    static func authorization(_ request: Akamai.EdgeGrid.Request) -> String {
        Akamai.EdgeGrid.authorization(
            of: request,
            at: .init(epoch: .seconds(1_395_430_461)),
            nonce: .init("nonce-xx-xxxx-xxxx-xxxx-xxxxxxxxxxxx"),
            credential: credential
        )
    }

    @Test(
        arguments: [
            .init("simple GET", "GET", "/", [], "", "tL+y4hxyHxgWVD30X3pWnGKHcPzmrIF+LThiAOhMxYU="),
            .init("GET with querystring", "GET", "/testapi/v1/t1?p1=1&p2=2", [], "", "hKDH1UlnQySSHjvIcZpDMbQHihTQ0XyVAKZaApabdeA="),
            .init("POST inside limit", "POST", "/testapi/v1/t3", [], String(repeating: "data", count: 8), "hXm4iCxtpN22m4cbZb4lVLW5rhX8Ca82vCFqXzSTPe4="),
            .init("POST too large", "POST", "/testapi/v1/t3", [], String(repeating: "d", count: 2049), "6Q6PiTipLae6n4GsSIDTCJ54bEbHUBp+4MUXrbQCBoY="),
            .init("POST length equals max_body", "POST", "/testapi/v1/t3", [], String(repeating: "d", count: 2048), "6Q6PiTipLae6n4GsSIDTCJ54bEbHUBp+4MUXrbQCBoY="),
            .init("POST empty body", "POST", "/testapi/v1/t6", [], "", "1gEDxeQGD5GovIkJJGcBaKnZ+VaPtrc4qBUHixjsPCQ="),
            .init("Simple header signing with GET", "GET", "/testapi/v1/t4", [.init("X-Test1", "test-simple-header")], "", "8F9AybcRw+PLxnvT+H0JRkjROrrUgsxJTnRXMzqvcwY="),
            .init("Header containing spaces", "GET", "/testapi/v1/t4", [.init("X-Test1", "\"     test-header-with-spaces     \"")], "", "ucq2AbjCNtobHfCTuS38fdkl5UDdWHZhQX46fYR8CqI="),
            .init("Header with leading and interior spaces", "GET", "/testapi/v1/t4", [.init("X-Test1", "     first-thing      second-thing")], "", "WtnneL539UadAAOJwnsXvPqT4Kt6z7HMgBEwAFpt3+c="),
            .init("Headers out of order", "GET", "/testapi/v1/t4", [.init("X-Test2", "t2"), .init("X-Test1", "t1"), .init("X-Test3", "t3")], "", "Wus73Nx8jOYM+kkBFF2q8D1EATRIMr0WLWwpLBgkBqY="),
            .init(
                "Extra header",
                "GET",
                "/testapi/v1/t5",
                [.init("X-Test2", "t2"), .init("X-Test1", "t1"), .init("X-Test3", "t3"), .init("X-Extra", "this won't be included")],
                "",
                "Knd/jc0A5Ghhizjayr0AUUvl2MZjBpS3FDSzvtq4Ixc="
            ),
            .init("PUT test", "PUT", "/testapi/v1/t6", [], String(repeating: "P", count: 31), "GNBWEYSEWOLtu+7dD52da2C39aX/Jchpon3K/AmBqBU="),
            .init("PATCH test", "PATCH", "/testapi/v1/t6", [], String(repeating: "P", count: 31), "JIl05ImY1AOnMtmw+9LKgaFA8mnzsEKabbnHmI8LsQ4="),
            .init("GET with query params", "GET", "/testapi/v1/configs/111?from=12345&limit=200000", [], "", "XM+hsuSs6nuy/5eDRty1IjtVCAdr8xPFRAZ/b8RXDm8="),
            .init("GET with query params and separator in path", "GET", "/testapi/v1/configs/111;222;333?from=12345&limit=200000", [], "", "pmQF7Is2+O4r/mMojPR4yeF58BrempNNoBX5/DT0Fxs="),
        ] as [Example]
    )
    func `a request of Akamai's own suite gets Akamai's signature`(example: Example) throws {
        let signed = ["X-Test1", "X-Test2", "X-Test3"].compactMap { name in example.headers.first { $0.name == name } }
        let request = try #require(
            Akamai.EdgeGrid.Request(
                method: example.method,
                url: IETF.RFC.`3986`.URI(unchecked: "https://akaa-baseurl-xxxxxxxxxxx-xxxxxxxxxxxxx.luna.akamaiapis.net" + example.path),
                headers: signed,
                content: Array(example.body.utf8),
                limit: 2_048
            )
        )
        #expect(Self.authorization(request) == Self.start + example.signature)
    }

    @Test
    func `a request is signed over the first 131,072 bytes`() throws {
        func request(_ count: Int) throws -> Akamai.EdgeGrid.Request {
            let url = IETF.RFC.`3986`.URI(unchecked: "https://h/")
            return try #require(Akamai.EdgeGrid.Request(method: "POST", url: url, content: [UInt8](repeating: 1, count: count)))
        }
        #expect(try request(131_072) == request(131_073))
        #expect(try request(131_072) != request(131_071))
    }

    @Test
    func `a request is signed with the port it names, and no URL without a host is a request`() throws {
        let port = try #require(Akamai.EdgeGrid.Request(method: "GET", url: IETF.RFC.`3986`.URI(unchecked: "https://h:8443/a?b=1")))
        let plain = try #require(Akamai.EdgeGrid.Request(method: "GET", url: IETF.RFC.`3986`.URI(unchecked: "https://h/a?b=1")))
        #expect(Self.authorization(port) != Self.authorization(plain))
        let large = try #require(Akamai.EdgeGrid.Request(method: "GET", url: IETF.RFC.`3986`.URI(unchecked: "https://h:99999/a?b=1")))
        #expect(Self.authorization(large) != Self.authorization(plain))
        #expect(Akamai.EdgeGrid.Request(method: "GET", url: IETF.RFC.`3986`.URI(unchecked: "/a")) == nil)
    }

    @Test
    func `a timestamp is written in UTC, before 1970 too`() {
        #expect(Akamai.EdgeGrid.Timestamp(epoch: .seconds(951_782_400)).description == "20000229T00:00:00+0000")
        #expect(Akamai.EdgeGrid.Timestamp(epoch: .seconds(-1)).description == "19691231T23:59:59+0000")
    }

    @Test
    func `a credential prints without its secret and its access token`() {
        var dumped = ""
        dump(Self.credential, to: &dumped)
        for text in ["\(Self.credential)", String(reflecting: Self.credential), dumped] {
            #expect(text.contains(Self.credential.client) && !text.contains(Self.credential.secret) && !text.contains(Self.credential.access))
        }
    }

    @Test
    func `a nonce prints as its text`() {
        #expect(Akamai.EdgeGrid.Nonce("nonce-1").description == "nonce-1")
    }
}

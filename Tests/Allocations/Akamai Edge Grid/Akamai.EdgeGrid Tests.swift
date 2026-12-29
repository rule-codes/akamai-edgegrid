#if (os(macOS) || os(Linux)) && !DEBUG
    import Akamai_Edge_Grid
    import Benchmark
    import IETF_RFC_3986
    import Testing

    extension Allocations {
        static let credential = Akamai.EdgeGrid.Credential(client: "akab-client-token", secret: "invented", access: "akab-access-token")
        static let timestamp = Akamai.EdgeGrid.Timestamp(epoch: .seconds(1_395_430_461))
        static let nonce = Akamai.EdgeGrid.Nonce("nonce-xx-xxxx-xxxx-xxxx-xxxxxxxxxxxx")
        static let content = [UInt8](repeating: 100, count: 32)
        static let url = IETF.RFC.`3986`.URI(unchecked: "https://akab-example.luna.akamaiapis.net/testapi/v1/t1?p1=1&p2=2")

        @Test
        func `Akamai.EdgeGrid.authorization(of:at:nonce:credential:) builds the header and what it signs`() throws {
            let request = try #require(Akamai.EdgeGrid.Request(method: "GET", url: Self.url))
            // CEILING: The stamp, the header and the signed text; and for each of the two codes its key, its message, the hash, the code and its text.
            Self.record("Akamai.EdgeGrid.authorization(of:at:nonce:credential:)", expected: 15) {
                Benchmark.consume(Akamai.EdgeGrid.authorization(of: request, at: Self.timestamp, nonce: Self.nonce, credential: Self.credential))
            }
        }

        @Test
        func `Akamai.EdgeGrid.Request.init(method:url:headers:content:) keeps the path and query it signs`() {
            Self.record("Akamai.EdgeGrid.Request.init(method:url:headers:content:)", expected: 2) {
                Benchmark.consume(Akamai.EdgeGrid.Request(method: "POST", url: Self.url, content: Self.content))
            }
        }
    }
#endif

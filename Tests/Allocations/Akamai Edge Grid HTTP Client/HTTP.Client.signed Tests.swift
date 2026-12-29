#if (os(macOS) || os(Linux)) && !DEBUG
    import Akamai_Edge_Grid
    import Akamai_Edge_Grid_HTTP_Client
    import Benchmark
    import HTTP
    import HTTP_Client
    import Testing

    extension Allocations {
        @Test
        func `HTTP.Client.signed(by:headers:now:nonce:) keeps what it signs with and both sends`() {
            let client = HTTP.Client(send: { _ throws(HTTP.Client.Error) in throw .unreachable })
            let credential = Akamai.EdgeGrid.Credential(client: "a", secret: "a", access: "a")
            // CEILING: What it signs with, the plain send, the streaming send, the upload, and one to keep the client it was made from.
            Self.record("HTTP.Client.signed(by:headers:now:nonce:)", expected: 5) {
                Benchmark.consume(client.signed(by: credential, now: { 1 }, nonce: { .init("a") }))
            }
        }
    }
#endif

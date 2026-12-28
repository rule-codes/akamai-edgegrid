import IETF_RFC_4648
import NIST_FIPS_180

extension Akamai.EdgeGrid {
    public struct Request: Sendable, Equatable {
        public let method: String
        public let scheme: String
        public let host: String
        public let path: String
        public let headers: [Header]
        public let digest: String

        public init(method: String, scheme: String = "https", host: String, path: String, headers: [Header] = [], content: [UInt8] = []) {
            self.init(method: method, scheme: scheme, host: host, path: path, headers: headers, content: content, limit: Akamai.EdgeGrid.limit)
        }

        package init(method: String, scheme: String = "https", host: String, path: String, headers: [Header] = [], content: [UInt8], limit: Int) {
            self.method = method
            self.scheme = scheme
            self.host = host
            self.path = path
            self.headers = headers
            digest =
                if method == "POST", !content.isEmpty {
                    NIST.FIPS.`180`.SHA256.digest(content.span.extracting(first: limit).bytes).bytes.base64.encoded()
                } else {
                    ""
                }
        }
    }
}

extension Akamai.EdgeGrid.Request: Swift.Hashable {}

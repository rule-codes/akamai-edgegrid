public import IETF_RFC_3986
import IETF_RFC_4648
public import NIST_FIPS_180

extension Akamai.EdgeGrid {
    public struct Request: Sendable, Equatable {
        public let method: String
        public let url: IETF.RFC.`3986`.URI
        public let headers: [Header]
        public let digest: NIST.FIPS.`180`.Digest?
        package let reference: String

        public init?(method: String, url: IETF.RFC.`3986`.URI, headers: [Header] = [], content: [UInt8] = []) {
            self.init(method: method, url: url, headers: headers, content: content, limit: Akamai.EdgeGrid.limit)
        }

        package init?(method: String, url: IETF.RFC.`3986`.URI, headers: [Header] = [], content: [UInt8], limit: Int) {
            guard url.scheme != nil, url.writtenHost != nil else { return nil }
            self.method = method
            self.url = url
            self.headers = headers
            let written = url.pathAndQuery
            reference = written.hasPrefix("/") ? written : "/" + written
            digest =
                if method == "POST", !content.isEmpty {
                    NIST.FIPS.`180`.SHA256.digest(content.span.extracting(first: limit).bytes)
                } else {
                    nil
                }
        }
    }
}

extension Akamai.EdgeGrid.Request: Swift.Hashable {}

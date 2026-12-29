extension Akamai.EdgeGrid {
    public struct Nonce: Sendable, Equatable {
        public let text: String

        public init(_ text: String) {
            self.text = text
        }
    }
}

extension Akamai.EdgeGrid.Nonce: Swift.Hashable {}

extension Akamai.EdgeGrid.Nonce: Swift.CustomStringConvertible {
    public var description: String { text }
}

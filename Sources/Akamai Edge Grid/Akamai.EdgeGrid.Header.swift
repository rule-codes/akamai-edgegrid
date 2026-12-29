extension Akamai.EdgeGrid {
    public struct Header: Sendable, Equatable {
        public let name: String
        public let value: String

        public init(_ name: String, _ value: String) {
            self.name = name
            self.value = value
        }
    }
}

extension Akamai.EdgeGrid.Header: Swift.Hashable {}

extension Akamai.EdgeGrid.Header {
    func append(to text: inout String) {
        text += name.lowercased()
        text += ":"
        for (index, word) in value.split(whereSeparator: { $0 == " " || $0 == "\t" }).enumerated() {
            if index > 0 { text += " " }
            text += word
        }
    }
}

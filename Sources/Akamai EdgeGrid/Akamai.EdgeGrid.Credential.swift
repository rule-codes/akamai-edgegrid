extension Akamai.EdgeGrid {
    public struct Credential: Sendable, Equatable {
        public let client: String
        public let secret: String
        public let access: String

        public init(client: String, secret: String, access: String) {
            self.client = client
            self.secret = secret
            self.access = access
        }
    }
}

extension Akamai.EdgeGrid.Credential: Swift.Hashable {}

extension Akamai.EdgeGrid.Credential: Swift.CustomStringConvertible, Swift.CustomDebugStringConvertible {
    public var description: String {
        var text = "Akamai.EdgeGrid.Credential(client: "
        text.reserveCapacity(text.utf8.count + client.utf8.count + 1)
        text += client
        text += ")"
        return text
    }

    public var debugDescription: String { description }
}

#if !hasFeature(Embedded)
    extension Akamai.EdgeGrid.Credential: Swift.CustomReflectable {
        public var customMirror: Mirror { Mirror(self, children: ["client": client]) }
    }
#endif

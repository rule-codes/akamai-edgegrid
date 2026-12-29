import ISO_8601_1

extension Akamai.EdgeGrid {
    public struct Timestamp: Sendable, Equatable {
        public let description: String

        public init(epoch: Swift.Duration) {
            description = ISO.`8601`.`1`.DateTime.Formatter.format(
                ISO.`8601`.`1`.DateTime(clampingSecondsSinceUnixEpoch: epoch.attoseconds / 1_000_000_000_000_000_000),
                date: .calendar(extended: false),
                time: .time(extended: true),
                timezone: .offset(extended: false)
            )
        }
    }
}

extension Akamai.EdgeGrid.Timestamp: Swift.Hashable {}

extension Akamai.EdgeGrid.Timestamp: Swift.CustomStringConvertible {}

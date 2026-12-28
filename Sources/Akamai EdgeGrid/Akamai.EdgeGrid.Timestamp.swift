import ISO_8601_1

extension Akamai.EdgeGrid {
    public struct Timestamp: Sendable, Equatable {
        let date: ISO.`8601`.`1`.CalendarDate
        let second: Int

        public init(epoch: Swift.Duration) {
            let seconds = epoch.attoseconds / 1_000_000_000_000_000_000
            let rest = seconds % 86_400
            let days = seconds / 86_400
            date = ISO.`8601`.`1`.CalendarDate(clampingDaysSinceUnixEpoch: rest < 0 ? days &- 1 : days)
            second = Int(truncatingIfNeeded: rest < 0 ? rest &+ 86_400 : rest)
        }
    }
}

extension Akamai.EdgeGrid.Timestamp: Swift.Hashable {}

extension Akamai.EdgeGrid.Timestamp: Swift.CustomStringConvertible {
    public var description: String {
        var text = ""
        text.reserveCapacity(22)
        text += date.basic
        text += "T"
        Self.append(second / 3_600, to: &text)
        text += ":"
        Self.append(second % 3_600 / 60, to: &text)
        text += ":"
        Self.append(second % 60, to: &text)
        text += "+0000"
        return text
    }

    static func append(_ value: Int, to text: inout String) {
        text.unicodeScalars.append(Unicode.Scalar(UInt8(truncatingIfNeeded: 0x30 &+ value / 10)))
        text.unicodeScalars.append(Unicode.Scalar(UInt8(truncatingIfNeeded: 0x30 &+ value % 10)))
    }
}

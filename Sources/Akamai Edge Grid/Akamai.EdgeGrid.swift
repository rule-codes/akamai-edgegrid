public import Akamai

extension Akamai {
    public enum EdgeGrid {}
}

extension Akamai.EdgeGrid {
    public static let algorithm = "EG1-HMAC-SHA256"

    public static let limit = 131_072
}

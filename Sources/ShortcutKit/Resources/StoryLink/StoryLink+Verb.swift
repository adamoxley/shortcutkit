extension StoryLink {
    /// How one story acts on another, from the spec's `verb`.
    ///
    /// The spec lists `blocks`, `duplicates` and `relates to` for a story link, but types `verb` as a free string on the
    /// `StoryLinkSlim` that other resources embed. Any other value decodes to ``unknown(_:)`` and encodes back
    /// unchanged.
    public enum Verb: UnknownSafeEnum {
        case blocks
        case duplicates
        case relatesTo
        case unknown(String)

        public init(rawValue: String) {
            switch rawValue {
            case "blocks": self = .blocks
            case "duplicates": self = .duplicates
            case "relates to": self = .relatesTo
            default: self = .unknown(rawValue)
            }
        }

        public var rawValue: String {
            switch self {
            case .blocks: "blocks"
            case .duplicates: "duplicates"
            case .relatesTo: "relates to"
            case .unknown(let value): value
            }
        }
    }
}

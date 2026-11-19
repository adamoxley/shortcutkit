extension StoryLink {
    /// How one story acts on another, from the spec's `verb`.
    public enum Verb: String, Hashable, Sendable, Codable {
        case blocks
        case duplicates
        case relatesTo = "relates to"
    }
}

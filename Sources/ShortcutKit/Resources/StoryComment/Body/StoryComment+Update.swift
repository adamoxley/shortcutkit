extension StoryComment {
    /// The mutations to make to a story comment. Every field starts as ``Mutation/unchanged``, so only the fields you
    /// set are sent.
    ///
    /// This covers every field the V4 update accepts, and no other.
    @UpdateFields
    public struct Update: Sendable {
        /// The comment's text, up to 100,000 characters.
        public var text: Mutation<String>

        /// The fields whose value breaks a limit the spec states, so the update is rejected before it is sent.
        func violations() -> [ShortcutError.Field] {
            if case .set(let text) = text, text.unicodeScalars.count > 100_000 {
                return [.init(name: "text", reason: "must be at most 100,000 characters")]
            }

            return []
        }
    }
}

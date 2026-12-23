extension AgentSession {
    /// The field to report when `turn` is not one the API takes, or `nil` when it is.
    static func violation(ofTurn turn: Int) -> ShortcutError.Field? {
        turn >= 1 ? nil : .init(name: "turn", reason: "must be 1 or more")
    }

    /// The field to report when `text` is not a body the API takes, or `nil` when it is.
    static func violation(ofBody text: String) -> ShortcutError.Field? {
        (1...32_768).contains(text.count) ? nil : .init(name: "body", reason: "must be 1 to 32768 characters")
    }
}

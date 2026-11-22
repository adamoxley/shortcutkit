extension ChecklistItem {
    /// The mutations to make to a checklist item. Every field starts as ``Mutation/unchanged``, so only the fields you
    /// set are sent.
    ///
    /// This covers every field the V4 update accepts, and no other.
    @UpdateFields
    public struct Update: Sendable {
        /// Marks the item done or not done.
        public var completed: Mutation<Bool>

        /// The item's text, 1 to 2,048 characters.
        public var description: Mutation<String>

        /// Moves the item within the checklist.
        public var setPosition: Mutation<Position>

        /// The fields whose value breaks a limit the spec states, so the update is rejected before it is sent.
        func violations() -> [ShortcutError.Field] {
            if case .set(let description) = description, !(1...2048).contains(description.unicodeScalars.count) {
                return [.init(name: "description", reason: "must be 1 to 2,048 characters")]
            }

            return []
        }
    }
}

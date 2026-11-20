extension Label {
    /// The mutations to make to a label. Every field starts as ``Mutation/unchanged``, so only the fields you set are
    /// sent.
    ///
    /// This covers every field the V4 update accepts, and no other. The label's color can be cleared, which uses
    /// ``NullableMutation``.
    @UpdateFields
    public struct Update: Sendable {
        /// Archives or unarchives the label.
        public var archived: Mutation<Bool>

        /// The label's color as a hex code such as `#6515dd`. Clearing it removes the color.
        public var color: NullableMutation<String>

        /// The label's description, up to 1,024 characters.
        public var description: Mutation<String>

        /// The label's name, 1 to 128 characters.
        public var name: Mutation<String>

        /// The fields whose value breaks a limit the spec states, so the update is rejected before it is sent.
        func violations() -> [ShortcutError.Field] {
            var fields: [ShortcutError.Field] = []

            if case .set(let name) = name, !(1...128).contains(name.unicodeScalars.count) {
                fields.append(.init(name: "name", reason: "must be 1 to 128 characters"))
            }

            if case .set(let color) = color, !Label.isHexColor(color) {
                fields.append(.init(name: "color", reason: "must be a hex code such as #6515dd"))
            }

            if case .set(let description) = description, description.unicodeScalars.count > 1_024 {
                fields.append(.init(name: "description", reason: "must be at most 1,024 characters"))
            }

            return fields
        }
    }
}

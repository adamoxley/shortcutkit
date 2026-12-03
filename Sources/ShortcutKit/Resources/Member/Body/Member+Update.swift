extension Member {
    /// The mutations to make to a member. Every field starts as ``Mutation/unchanged``, so only the fields you set are
    /// sent.
    ///
    /// This covers every field the V4 update accepts, and no other.
    ///
    /// ```swift
    /// let member = try await client.members(id).update(with: .init(role: .set(.observer)))
    /// ```
    @UpdateFields
    public struct Update: Sendable {
        /// Disables the member when `true`, and enables them again when `false`.
        public var disabled: Mutation<Bool>

        /// The member's new role. The API accepts ``Role/admin``, ``Role/member`` and ``Role/observer``.
        public var role: Mutation<Role>

        /// The fields whose value is outside what the API accepts, so the update is rejected before it is sent.
        func violations() -> [ShortcutError.Field] {
            if case .set(let role) = role, ![Role.admin, .member, .observer].contains(role) {
                return [.init(name: "role", reason: "must be admin, member or observer")]
            }

            return []
        }
    }
}

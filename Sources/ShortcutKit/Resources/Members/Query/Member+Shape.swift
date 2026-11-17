extension Member {
    /// What a member operation returns and which fields it asks the API for.
    ///
    /// ```swift
    /// let slim = try await client.members(id).get()                          // Member.Slim
    /// let full = try await client.members(id).get(.full)                     // Member.Full
    /// let some = try await client.members(id).get(.fields([.isDisabled]))    // Member.Selection
    /// let mine = try await client.members(id).get(MyMember.self)             // your own FieldsModel
    /// ```
    public typealias Shape<Model: Identifiable & Decodable & Sendable> = FieldShape<Model, Member.Field>
}

extension FieldShape where Model == Member.Slim, Field == Member.Field {
    /// The API's slim form: an identifier, a name, and the member's address in the API.
    public static var slim: Self {
        Self(Member.Slim.self)
    }
}

extension FieldShape where Model == Member.Full, Field == Member.Field {
    /// Every field. The request leaves `fields` out, so the API returns all of them.
    public static var full: Self {
        Self(Member.Full.self)
    }
}

extension FieldShape where Model == Member.Selection, Field == Member.Field {
    /// Only the fields given, plus `id`. Every property but `id` is optional on the result.
    public static func fields(_ fields: Fields<Member.Field>) -> Self {
        Self(fields: fields)
    }
}

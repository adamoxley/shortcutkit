extension Branch {
    /// What a branch operation returns and which fields it asks the API for.
    ///
    /// ```swift
    /// let full = try await client.branches(id).get()           // Branch.Full
    /// let mine = try await client.branches.list(MyBranch.self)      // your own FieldsModel
    /// ```
    public typealias Shape<Model: Identifiable & Decodable & Sendable> = FieldShape<Model, Branch.Field>
}

extension FieldShape where Model == Branch.Full, Field == Branch.Field {
    /// Every field. The request names all of them in `fields`.
    public static var full: Self {
        Self(Branch.Full.self)
    }
}

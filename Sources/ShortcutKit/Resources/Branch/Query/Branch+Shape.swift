extension Branch {
    /// What a branch operation returns and which fields it asks the API for.
    ///
    /// ```swift
    /// let slim = try await client.branches(id).get()               // Branch.Slim
    /// let full = try await client.branches(id).get(.full)          // Branch.Full
    /// let mine = try await client.branches.list(MyBranch.self)      // your own FieldsModel
    /// ```
    public typealias Shape<Model: Identifiable & Decodable & Sendable> = FieldShape<Model, Branch.Field>
}

extension FieldShape where Model == Branch.Slim, Field == Branch.Field {
    /// The API's slim form: an identifier, a name, and the branch's addresses on the web and in the API.
    public static var slim: Self {
        Self(Branch.Slim.self)
    }
}

extension FieldShape where Model == Branch.Full, Field == Branch.Field {
    /// Every field. The request names all of them in `fields`.
    public static var full: Self {
        Self(Branch.Full.self)
    }
}

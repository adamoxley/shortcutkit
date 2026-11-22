extension PullRequest {
    /// What a pull request operation returns and which fields it asks the API for.
    ///
    /// ```swift
    /// let full = try await client.pullRequests(id).get()           // PullRequest.Full
    /// let mine = try await client.pullRequests.list(MyPullRequest.self)      // your own FieldsModel
    /// ```
    public typealias Shape<Model: Identifiable & Decodable & Sendable> = FieldShape<Model, PullRequest.Field>
}

extension FieldShape where Model == PullRequest.Full, Field == PullRequest.Field {
    /// Every field. The request names all of them in `fields`.
    public static var full: Self {
        Self(PullRequest.Full.self)
    }
}

extension PullRequest {
    /// What a pull request operation returns and which fields it asks the API for.
    ///
    /// ```swift
    /// let summary = try await client.pullRequests(id).get()               // PullRequest.Summary
    /// let full = try await client.pullRequests(id).get(.full)          // PullRequest.Full
    /// let mine = try await client.pullRequests.list(MyPullRequest.self)      // your own FieldsModel
    /// ```
    public typealias Shape<Model: Identifiable & Decodable & Sendable> = FieldShape<Model, PullRequest.Field>
}

extension FieldShape where Model == PullRequest.Summary, Field == PullRequest.Field {
    /// The pull request's own fields, without its embedded list. The spec's `PullRequest` has a `title` and no `name`, so
    /// this is not ``PullRequest/Slim``.
    public static var summary: Self {
        Self(PullRequest.Summary.self)
    }
}

extension FieldShape where Model == PullRequest.Full, Field == PullRequest.Field {
    /// Every field. The request names all of them in `fields`.
    public static var full: Self {
        Self(PullRequest.Full.self)
    }
}

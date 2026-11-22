extension Team {
    /// What a team operation returns and which fields it asks the API for.
    ///
    /// ```swift
    /// let full = try await client.teams(id).get()           // Team.Full
    /// let mine = try await client.teams.list(MyTeam.self)      // your own FieldsModel
    /// ```
    public typealias Shape<Model: Identifiable & Decodable & Sendable> = FieldShape<Model, Team.Field>
}

extension FieldShape where Model == Team.Full, Field == Team.Field {
    /// Every field. The request names all of them in `fields`.
    public static var full: Self {
        Self(Team.Full.self)
    }
}

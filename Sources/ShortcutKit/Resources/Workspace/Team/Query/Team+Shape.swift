extension Team {
    /// What a team operation returns and which fields it asks the API for.
    ///
    /// ```swift
    /// let slim = try await client.teams(id).get()               // Team.Slim
    /// let full = try await client.teams(id).get(.full)          // Team.Full
    /// let mine = try await client.teams.list(MyTeam.self)      // your own FieldsModel
    /// ```
    public typealias Shape<Model: Identifiable & Decodable & Sendable> = FieldShape<Model, Team.Field>
}

extension FieldShape where Model == Team.Slim, Field == Team.Field {
    /// The API's slim form: an identifier, a name, and the team's addresses on the web and in the API.
    public static var slim: Self {
        Self(Team.Slim.self)
    }
}

extension FieldShape where Model == Team.Full, Field == Team.Field {
    /// Every field. The request names all of them in `fields`.
    public static var full: Self {
        Self(Team.Full.self)
    }
}

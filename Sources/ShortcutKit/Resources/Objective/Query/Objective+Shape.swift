extension Objective {
    /// What an objective operation returns and which fields it asks the API for.
    ///
    /// ```swift
    /// let slim = try await client.objectives(id).get()                  // Objective.Slim
    /// let full = try await client.objectives(id).get(.full)             // Objective.Full
    /// let mine = try await client.objectives(id).get(MyObjective.self)        // your own FieldsModel
    /// ```
    public typealias Shape<Model: Identifiable & Decodable & Sendable> = FieldShape<Model, Objective.Field>
}

extension FieldShape where Model == Objective.Slim, Field == Objective.Field {
    /// The API's slim form: an identifier, a name, and the objective's addresses on the web and in the API.
    public static var slim: Self {
        Self(Objective.Slim.self)
    }
}

extension FieldShape where Model == Objective.Full, Field == Objective.Field {
    /// Every field. The request names all of them in `fields`.
    public static var full: Self {
        Self(Objective.Full.self)
    }
}

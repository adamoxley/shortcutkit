extension Member {
    /// The fields of a member that a call can ask for.
    ///
    /// The raw value is the API's name for the field. The same keys are decoded into ``Entity`` and ``Reference``, so
    /// what is requested and what is read cannot drift apart. The fields are sent in the order declared here.
    public enum Field: String, QueryField, CodingKey {
        case id, name
        case mentionName = "mention_name"
        case emailAddress = "email_address"
        case role
        case isDisabled = "disabled"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
        case uri, teams
    }
}

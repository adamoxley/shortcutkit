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

extension Fields where Field == Member.Field {
    /// The default: the name, besides the `id` that is always asked for.
    public static var basic: Fields {
        [.name]
    }

    /// What identifies and describes a member: the name, the mention name, the email address, the role and whether the
    /// account is disabled.
    public static var summary: Fields {
        [.name, .mentionName, .emailAddress, .role, .isDisabled]
    }
}

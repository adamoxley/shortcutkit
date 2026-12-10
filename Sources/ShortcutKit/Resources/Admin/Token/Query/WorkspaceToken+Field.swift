import Foundation

extension WorkspaceToken {
    /// The fields of a workspace token that a call can ask for.
    ///
    /// A field the API allows to be null has an optional value type.
    public enum Field: FieldNamespace {
        public static let id = FieldDescriptor<Field, WorkspaceToken.ID>("id")
        public static let description = FieldDescriptor<Field, String>("description")
        public static let scopes = FieldDescriptor<Field, [String]?>("scopes")
        public static let disabled = FieldDescriptor<Field, Bool>("disabled")
        public static let emailAddress = FieldDescriptor<Field, String>("email_address")
        public static let member = FieldDescriptor<Field, Member.Slim>("member")
        public static let lastUsedAt = FieldDescriptor<Field, Date?>("last_used_at")
        public static let createdAt = FieldDescriptor<Field, Date>("created_at")
        public static let updatedAt = FieldDescriptor<Field, Date>("updated_at")
        public static let uri = FieldDescriptor<Field, URL>("uri")
    }

    /// The fields a list of workspace tokens can be ordered by.
    public enum OrderField: String, OrderableField {
        case createdAt = "created_at"
    }

    /// Whether a list of workspace tokens includes disabled ones. The raw value is what the API uses for `filter`.
    public enum DisabledFilter: String, Sendable, Hashable {
        /// Leaves disabled tokens out.
        case exclude = "exclude_disabled"

        /// Includes disabled tokens.
        case include = "include_disabled"

        /// The `filter` query item.
        package var queryItem: URLQueryItem {
            URLQueryItem(name: "filter", value: rawValue)
        }
    }
}

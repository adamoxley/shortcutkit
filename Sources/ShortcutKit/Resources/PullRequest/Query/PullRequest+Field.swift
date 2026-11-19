import Foundation

extension PullRequest {
    /// The fields of a pull request that a call can ask for.
    ///
    /// Each descriptor holds the API's name for the field and the type of its value, and the models decode with them,
    /// so what is requested and what is read cannot drift apart. A field the API allows to be null has an optional
    /// value type.
    public enum Field: FieldNamespace {
        public static let id = FieldDescriptor<Field, PullRequest.ID>("id")
        public static let branch = FieldDescriptor<Field, Branch.Slim>("branch")
        public static let closed = FieldDescriptor<Field, Bool>("closed")
        public static let createdAt = FieldDescriptor<Field, Date>("created_at")
        public static let draft = FieldDescriptor<Field, Bool>("draft")
        public static let externalID = FieldDescriptor<Field, String>("external_id")
        public static let externalURL = FieldDescriptor<Field, String>("external_url")
        public static let repository = FieldDescriptor<Field, Repository.Slim>("repository")
        public static let stories = FieldDescriptor<Field, EmbeddedList<Story.Slim>>("stories")
        public static let targetBranch = FieldDescriptor<Field, Branch.Slim>("target_branch")
        public static let title = FieldDescriptor<Field, String>("title")
        public static let updatedAt = FieldDescriptor<Field, Date>("updated_at")
        public static let uri = FieldDescriptor<Field, URL>("uri")
        public static let name = FieldDescriptor<Field, String>("name")
    }
}

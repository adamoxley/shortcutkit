import Foundation

extension Branch {
    /// The fields of a branch that a call can ask for.
    ///
    /// A field the API allows to be null has an optional value type.
    public enum Field: FieldNamespace {
        public static let id = FieldDescriptor<Field, Branch.ID>("id")
        public static let createdAt = FieldDescriptor<Field, Date>("created_at")
        public static let deleted = FieldDescriptor<Field, Bool>("deleted")
        public static let externalURL = FieldDescriptor<Field, String?>("external_url")
        public static let name = FieldDescriptor<Field, String>("name")
        public static let pullRequests = FieldDescriptor<Field, EmbeddedList<PullRequest.Slim>>("pull_requests")
        public static let repository = FieldDescriptor<Field, Repository.Slim?>("repository")
        public static let stories = FieldDescriptor<Field, EmbeddedList<Story.Slim>>("stories")
        public static let updatedAt = FieldDescriptor<Field, Date>("updated_at")
        public static let uri = FieldDescriptor<Field, URL>("uri")
    }
}

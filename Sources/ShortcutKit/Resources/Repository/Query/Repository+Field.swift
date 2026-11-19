import Foundation

extension Repository {
    /// The fields of a repository that a call can ask for.
    ///
    /// Each descriptor holds the API's name for the field and the type of its value, and the models decode with them,
    /// so what is requested and what is read cannot drift apart. A field the API allows to be null has an optional
    /// value type.
    public enum Field: FieldNamespace {
        public static let id = FieldDescriptor<Field, Repository.ID>("id")
        public static let branches = FieldDescriptor<Field, EmbeddedList<Branch.Slim>>("branches")
        public static let commits = FieldDescriptor<Field, EmbeddedList<Commit.Slim>>("commits")
        public static let createdAt = FieldDescriptor<Field, Date>("created_at")
        public static let externalURL = FieldDescriptor<Field, String>("external_url")
        public static let fullName = FieldDescriptor<Field, String>("full_name")
        public static let name = FieldDescriptor<Field, String>("name")
        public static let pullRequests = FieldDescriptor<Field, EmbeddedList<PullRequest.Slim>>("pull_requests")
        public static let updatedAt = FieldDescriptor<Field, Date>("updated_at")
        public static let uri = FieldDescriptor<Field, URL>("uri")
    }
}

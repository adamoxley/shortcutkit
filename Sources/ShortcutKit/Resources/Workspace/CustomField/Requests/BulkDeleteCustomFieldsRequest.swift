import Foundation

struct BulkDeleteCustomFieldsRequest: APIRequest {
    typealias Response = Void

    /// The body: the ids to delete, under the key the API names them with.
    struct Body: Encodable, Sendable {
        let customFieldIDs: [String]

        enum CodingKeys: String, CodingKey {
            case customFieldIDs = "custom_field_ids"
        }
    }

    let ids: [CustomField.ID]

    var method: HTTPMethod {
        .delete(.json(Body(customFieldIDs: ids.map { $0.rawValue.uuidString.lowercased() })))
    }

    var path: String { "/custom-fields/bulk" }
}

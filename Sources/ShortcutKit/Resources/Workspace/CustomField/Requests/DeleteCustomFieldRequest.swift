import Foundation

struct DeleteCustomFieldRequest: APIRequest {
    typealias Response = Void

    let id: CustomField.ID

    var method: HTTPMethod { .delete(nil) }
    var path: String { "/custom-fields/\(id.rawValue.uuidString.lowercased())" }
}

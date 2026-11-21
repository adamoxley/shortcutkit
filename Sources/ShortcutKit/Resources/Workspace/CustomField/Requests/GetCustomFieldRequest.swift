import Foundation

struct GetCustomFieldRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    let id: CustomField.ID
    let fields: Fields<CustomField.Field>

    var method: HTTPMethod { .get }
    var path: String { "/custom-fields/\(id.rawValue.uuidString.lowercased())" }
    var queryItems: [URLQueryItem] { fields.queryItems }
}

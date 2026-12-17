import Foundation

struct CreateCustomFieldRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    let customField: CustomField.Create
    let fields: Fields<CustomField.Field>

    var method: HTTPMethod { .post(.json(customField)) }
    var path: String { "/custom-fields" }
    var queryItems: [URLQueryItem] { fields.queryItems }
}

import Foundation

struct GetEpicRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    let id: Epic.ID
    let fields: Fields<Epic.Field>

    var method: HTTPMethod { .get }
    var path: String { "/epics/\(id.rawValue)" }
    var queryItems: [URLQueryItem] { fields.queryItems }
    var requestedFields: RequestedFields? { .entity(fields) }
}

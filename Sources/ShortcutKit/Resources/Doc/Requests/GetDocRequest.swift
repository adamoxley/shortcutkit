import Foundation

struct GetDocRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    let id: Doc.ID
    let content: Doc.ContentFormat?
    let fields: Fields<Doc.Field>

    var method: HTTPMethod { .get }

    /// The id is sent in lower case, as the API writes it.
    var path: String { "/documents/\(id.rawValue.uuidString.lowercased())" }

    var queryItems: [URLQueryItem] {
        let format = content.map { [URLQueryItem(name: "content_format", value: $0.rawValue)] } ?? []

        return format + fields.queryItems
    }
}

import Foundation

struct AddDocToCollectionRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    let doc: Doc.ID
    let collection: Collection.ID
    let fields: Fields<Doc.Field>

    var method: HTTPMethod { .put(nil) }

    var path: String {
        "/documents/\(doc.rawValue.uuidString.lowercased())/collections/\(collection.rawValue.uuidString.lowercased())"
    }

    var queryItems: [URLQueryItem] { fields.queryItems }
}

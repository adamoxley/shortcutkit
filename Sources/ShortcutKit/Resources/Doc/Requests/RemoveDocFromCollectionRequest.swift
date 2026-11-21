import Foundation

struct RemoveDocFromCollectionRequest: APIRequest {
    typealias Response = Void

    let doc: Doc.ID
    let collection: Collection.ID

    var method: HTTPMethod { .delete(nil) }

    var path: String {
        "/documents/\(doc.rawValue.uuidString.lowercased())/collections/\(collection.rawValue.uuidString.lowercased())"
    }
}

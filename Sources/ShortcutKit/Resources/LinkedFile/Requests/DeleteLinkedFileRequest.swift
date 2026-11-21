import Foundation

struct DeleteLinkedFileRequest: APIRequest {
    typealias Response = Void

    let id: LinkedFile.ID

    var method: HTTPMethod { .delete(nil) }
    var path: String { "/linked-files/\(id.rawValue)" }
}

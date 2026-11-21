import Foundation

struct DeleteFileRequest: APIRequest {
    typealias Response = Void

    let id: File.ID

    var method: HTTPMethod { .delete(nil) }
    var path: String { "/files/\(id.rawValue)" }
}

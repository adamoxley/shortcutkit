import Foundation

/// Uploads a multipart body. The body is sent with ``ShortcutClient/upload(_:contentType:body:progress:)``, so the request
/// itself has none.
struct UploadFilesRequest: APIRequest {
    typealias Response = Page<File.Full>

    var method: HTTPMethod { .post(nil) }
    var path: String { "/files" }
}

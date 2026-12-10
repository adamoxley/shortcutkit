import Foundation

struct DeleteWorkspaceTokenRequest: APIRequest {
    typealias Response = Void

    let id: WorkspaceToken.ID

    var method: HTTPMethod { .delete(nil) }
    var path: String { "/admin/tokens/\(id.rawValue.uuidString.lowercased())" }
}

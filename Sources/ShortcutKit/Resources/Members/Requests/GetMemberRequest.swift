import Foundation

struct GetMemberRequest: APIRequest {
    typealias Response = EntityResponse<Member.Entity>

    let id: Member.ID
    let fields: Fields<Member.Field>

    var method: HTTPMethod { .get }

    /// The id is sent in lower case, as the API writes it.
    var path: String { "/members/\(id.rawValue.uuidString.lowercased())" }

    var queryItems: [URLQueryItem] { fields.queryItems }
}

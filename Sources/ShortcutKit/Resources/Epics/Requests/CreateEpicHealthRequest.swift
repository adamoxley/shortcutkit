import Foundation

struct CreateEpicHealthRequest: APIRequest {
    typealias Response = EntityResponse<Epic.Health.Update>

    /// The body: `status` is required and `text` is left out when there is none.
    struct Body: Encodable, Sendable {
        let status: Epic.Health.Status
        let text: String?
    }

    let epic: Epic.ID
    let body: Body
    let fields: Fields<Epic.Health.Field>

    var method: HTTPMethod { .post(.json(body)) }
    var path: String { "/epics/\(epic.rawValue)/epic-healths" }
    var queryItems: [URLQueryItem] { fields.queryItems }
}

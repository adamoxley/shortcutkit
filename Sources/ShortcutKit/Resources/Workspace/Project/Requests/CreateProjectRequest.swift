import Foundation

struct CreateProjectRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    let project: Project.Create
    let fields: Fields<Project.Field>

    var method: HTTPMethod {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601

        return .post(.json(project, encoder: encoder))
    }

    var path: String { "/projects" }
    var queryItems: [URLQueryItem] { fields.queryItems }
}

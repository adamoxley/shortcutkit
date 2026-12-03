import Foundation

struct BulkUpdateObjectivesRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = Page<Item>

    /// One objective's update: its id and the changed fields, written through ``UpdateBody``.
    struct Entry: Encodable, Sendable {
        let update: Objective.BulkUpdate

        func encode(to encoder: any Encoder) throws {
            var body = UpdateBody(encoder)
            try body.write(update.id.rawValue, as: "id")
            try update.fields.write(to: &body)
        }
    }

    /// The body: the updates, under the key the API names them with.
    struct Body: Encodable, Sendable {
        let objectives: [Entry]

        enum CodingKeys: String, CodingKey {
            case objectives
        }
    }

    let updates: [Objective.BulkUpdate]
    let fields: Fields<Objective.Field>

    var method: HTTPMethod {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601

        return .patch(.json(Body(objectives: updates.map(Entry.init)), encoder: encoder))
    }

    var path: String { "/objectives/bulk" }

    /// The page is asked to hold every objective updated, and to include the archived ones. The API leaves archived objectives
    /// out of a page by default, so a objective that this update archives would be missing from the answer.
    var queryItems: [URLQueryItem] {
        [
            URLQueryItem(name: "limit", value: String(updates.count)),
            URLQueryItem(name: "filter", value: "include_archived"),
        ] + fields.queryItems
    }
}

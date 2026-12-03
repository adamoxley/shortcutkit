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
    let archived: Objective.ArchivedFilter?
    let fields: Fields<Objective.Field>

    var method: HTTPMethod {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601

        return .patch(.json(Body(objectives: updates.map(Entry.init)), encoder: encoder))
    }

    var path: String { "/objectives/bulk" }

    /// The page is asked to hold every objective updated. Archived ones are left off it unless `archived` says to include
    /// them, which is what the API does when no filter is sent.
    var queryItems: [URLQueryItem] {
        var items = [URLQueryItem(name: "limit", value: String(updates.count))]

        if let archived {
            items.append(archived.queryItem)
        }

        return items + fields.queryItems
    }
}

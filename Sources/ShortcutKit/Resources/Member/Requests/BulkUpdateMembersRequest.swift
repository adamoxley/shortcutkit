import Foundation

struct BulkUpdateMembersRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = Page<Item>

    /// One member's update: their id and the changed fields, written through ``UpdateBody``.
    struct Entry: Encodable, Sendable {
        let update: Member.BulkUpdate

        func encode(to encoder: any Encoder) throws {
            var body = UpdateBody(encoder)
            try body.write(update.id.rawValue.uuidString.lowercased(), as: "id")
            try update.fields.write(to: &body)
        }
    }

    /// The body: the updates, under the key the API names them with.
    struct Body: Encodable, Sendable {
        let members: [Entry]

        enum CodingKeys: String, CodingKey {
            case members
        }
    }

    let updates: [Member.BulkUpdate]
    let disabled: Member.DisabledFilter?
    let fields: Fields<Member.Field>

    var method: HTTPMethod {
        .patch(.json(Body(members: updates.map(Entry.init))))
    }

    var path: String { "/members/bulk" }

    /// The page is asked to hold every member updated. Disabled members are left off it unless `disabled` says to include
    /// them, which is what the API does when no filter is sent.
    var queryItems: [URLQueryItem] {
        var items = [URLQueryItem(name: "limit", value: String(updates.count))]

        if let disabled {
            items.append(disabled.queryItem)
        }

        return items + fields.queryItems
    }
}

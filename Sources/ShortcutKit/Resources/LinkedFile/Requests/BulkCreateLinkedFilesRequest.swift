import Foundation

struct BulkCreateLinkedFilesRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = Page<Item>

    /// The body: the linked files to create, under the key the API names them with.
    struct Body: Encodable, Sendable {
        let linkedFiles: [LinkedFile.Create]

        enum CodingKeys: String, CodingKey {
            case linkedFiles = "linked_files"
        }
    }

    let linkedFiles: [LinkedFile.Create]
    let fields: Fields<LinkedFile.Field>

    var method: HTTPMethod {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601

        return .post(.json(Body(linkedFiles: linkedFiles), encoder: encoder))
    }

    var path: String { "/linked-files/bulk" }

    /// The API answers with a page that holds 10 of the new linked files unless asked for more, so the page is asked to
    /// hold every linked file created. The count is already known to be 1 to 100, which is the range `limit` accepts.
    var queryItems: [URLQueryItem] {
        [URLQueryItem(name: "limit", value: String(linkedFiles.count))] + fields.queryItems
    }
}

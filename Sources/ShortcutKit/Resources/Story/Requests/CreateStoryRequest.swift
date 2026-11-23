import Foundation

struct CreateStoryRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    /// The body of a sub-task: the story's fields and the key that names its parent, in one object.
    private struct SubtaskBody: Encodable {
        let story: Story.Create
        let parent: Story.ID

        func encode(to encoder: any Encoder) throws {
            try story.encode(to: encoder)

            var container = encoder.container(keyedBy: DynamicKey.self)
            try container.encode(parent, forKey: DynamicKey(stringValue: "parent_story_id")!)
        }
    }

    let story: Story.Create
    let fields: Fields<Story.Field>

    /// The story this one is a sub-task of, or `nil` for an ordinary story.
    var parent: Story.ID?

    var method: HTTPMethod {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601

        guard let parent else {
            return .post(.json(story, encoder: encoder))
        }

        return .post(.json(SubtaskBody(story: story, parent: parent), encoder: encoder))
    }

    var path: String { "/stories" }
    var queryItems: [URLQueryItem] { fields.queryItems }
}

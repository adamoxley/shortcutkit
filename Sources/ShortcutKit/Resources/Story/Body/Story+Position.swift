extension Story {
    /// Where a story goes in its workflow state: first, last, or next to another story.
    public enum Position: Hashable, Sendable, Encodable {
        case first
        case last
        case before(Story.ID)
        case after(Story.ID)

        private enum CodingKeys: String, CodingKey {
            case position
            case anchorStoryID = "anchor_story_id"
        }

        public func encode(to encoder: any Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)

            switch self {
            case .first:
                try container.encode("first", forKey: .position)
            case .last:
                try container.encode("last", forKey: .position)
            case .before(let anchor):
                try container.encode("before", forKey: .position)
                try container.encode(anchor, forKey: .anchorStoryID)
            case .after(let anchor):
                try container.encode("after", forKey: .position)
                try container.encode(anchor, forKey: .anchorStoryID)
            }
        }
    }
}

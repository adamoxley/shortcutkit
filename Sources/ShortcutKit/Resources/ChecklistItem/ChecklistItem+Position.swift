extension ChecklistItem {
    /// Where a checklist item goes in a story's checklist.
    public enum Position: Hashable, Sendable, Encodable {
        case first
        case last
        case before(ChecklistItem.ID)
        case after(ChecklistItem.ID)

        private enum CodingKeys: String, CodingKey {
            case position
            case anchorChecklistItemID = "anchor_checklist_item_id"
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
                try container.encode(anchor, forKey: .anchorChecklistItemID)
            case .after(let anchor):
                try container.encode("after", forKey: .position)
                try container.encode(anchor, forKey: .anchorChecklistItemID)
            }
        }
    }
}

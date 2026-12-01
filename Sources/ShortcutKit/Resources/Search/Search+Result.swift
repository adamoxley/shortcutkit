import Foundation

extension Search {
    /// One result of a search: an entity of one of the kinds the search covers, as its `Full` model.
    ///
    /// The API names the kind in each entity's `entity_type`, and that is what chooses the case. A kind this version of
    /// the SDK doesn't know is read as ``unknown(entityType:)`` and doesn't fail the page.
    ///
    /// ```swift
    /// for result in page.items {
    ///     switch result {
    ///     case .epic(let epic): print("Epic: \(epic.name)")
    ///     case .story(let story): print("Story: \(story.name)")
    ///     case .iteration(let iteration): print("Iteration: \(iteration.name)")
    ///     case .objective(let objective): print("Objective: \(objective.name)")
    ///     case .doc(let doc): print("Doc: \(doc.title ?? "Untitled")")
    ///     case .unknown(let entityType): print("Something new: \(entityType)")
    ///     }
    /// }
    /// ```
    public enum Result: Decodable, Sendable, Equatable {
        case epic(Epic.Full)
        case story(Story.Full)
        case iteration(Iteration.Full)
        case objective(Objective.Full)
        case doc(Doc.Full)

        /// A result whose `entity_type` this version of the SDK doesn't know.
        case unknown(entityType: String)

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: DynamicKey.self)
            let key = DynamicKey(stringValue: "entity_type")!

            switch try container.decode(String.self, forKey: key) {
            case "epic": self = .epic(try Epic.Full(from: decoder))
            case "story": self = .story(try Story.Full(from: decoder))
            case "iteration": self = .iteration(try Iteration.Full(from: decoder))
            case "objective": self = .objective(try Objective.Full(from: decoder))
            case "doc": self = .doc(try Doc.Full(from: decoder))
            case let other: self = .unknown(entityType: other)
            }
        }
    }
}

import Foundation

extension RecentlyViewed {
    /// A kind of entity that can be recently viewed.
    public enum EntityType: String, Sendable, Hashable, CaseIterable {
        case story
        case epic
        case iteration
        case objective
        case doc
    }

    /// One recently viewed entity: when it was viewed and what it is.
    public struct Item: Decodable, Sendable, Equatable {
        /// When the signed-in member last viewed the entity.
        public let lastViewedAt: Date

        /// The entity, as its `Slim` model.
        public let entity: Entity

        private enum CodingKeys: String, CodingKey {
            case lastViewedAt = "last_viewed_at"
            case entity
        }
    }

    /// The entity of a view, as its `Slim` model.
    ///
    /// The API names the kind in the entity's `entity_type`, such as `epic:slim`, and that is what chooses the case. A
    /// kind this version of the SDK doesn't know is read as ``unknown(entityType:)`` and doesn't fail the page.
    ///
    /// ```swift
    /// for item in page.items {
    ///     switch item.entity {
    ///     case .story(let story): print("Story: \(story.name)")
    ///     case .epic(let epic): print("Epic: \(epic.name)")
    ///     case .iteration(let iteration): print("Iteration: \(iteration.name)")
    ///     case .objective(let objective): print("Objective: \(objective.name)")
    ///     case .doc(let doc): print("Doc: \(doc.title ?? "Untitled")")
    ///     case .unknown(let entityType): print("Something new: \(entityType)")
    ///     }
    /// }
    /// ```
    public enum Entity: Decodable, Sendable, Equatable {
        case story(Story.Slim)
        case epic(Epic.Slim)
        case iteration(Iteration.Slim)
        case objective(Objective.Slim)
        case doc(Doc.Slim)

        /// An entity whose `entity_type` this version of the SDK doesn't know.
        case unknown(entityType: String)

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: DynamicKey.self)
            let key = DynamicKey(stringValue: "entity_type")!

            switch try container.decode(String.self, forKey: key) {
            case "story:slim": self = .story(try Story.Slim(from: decoder))
            case "epic:slim": self = .epic(try Epic.Slim(from: decoder))
            case "iteration:slim": self = .iteration(try Iteration.Slim(from: decoder))
            case "objective:slim": self = .objective(try Objective.Slim(from: decoder))
            case "doc:slim": self = .doc(try Doc.Slim(from: decoder))
            case let other: self = .unknown(entityType: other)
            }
        }
    }
}

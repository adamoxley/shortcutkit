import Foundation

/// An entity template, which Shortcut also calls a story template: story fields saved under a name, to start a new story
/// from. Its models nest here, and `EntityTemplate.ID` identifies one.
public enum EntityTemplate {
    /// The identifier of an entity template. The API's entity template ids are UUIDs.
    public typealias ID = Identifier<EntityTemplate, UUID>
}

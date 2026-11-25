import Foundation

/// An entity template: a saved starting point for a story. Its models nest here, and `EntityTemplate.ID` identifies
/// one.
public enum EntityTemplate {
    /// The identifier of an entity template. The API's entity template ids are UUIDs.
    public typealias ID = Identifier<EntityTemplate, UUID>
}

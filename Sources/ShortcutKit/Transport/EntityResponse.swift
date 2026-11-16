/// A response that wraps one entity, as the API answers a get, an update or a create: `{"entity": {...}}`.
package struct EntityResponse<Entity: Decodable & Sendable>: Decodable, Sendable {
    package let entity: Entity
}

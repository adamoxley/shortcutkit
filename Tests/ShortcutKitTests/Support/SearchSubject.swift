import Foundation

@testable import ShortcutKit

/// The entities a search filter takes, as a test needs them: a fixture's entity with the name that matters set.
enum SearchSubject {
    static func member(mention: String) -> Member.Full {
        decode("members/entity.all-fields", set: ["mention_name": mention])
    }

    static func label(_ name: String) -> Label.Full {
        decode("labels/entity", set: ["name": name])
    }

    static func branch(_ name: String) -> Branch.Full {
        decode("branches/entity", set: ["name": name])
    }

    private static func decode<Value: Decodable & Sendable>(_ fixture: String, set values: [String: String]) -> Value {
        do {
            let data = try Fixture.data(named: fixture, in: .module)
            var object = try JSONSerialization.jsonObject(with: data) as? [String: Any] ?? [:]
            var entity = object["entity"] as? [String: Any] ?? [:]

            for (key, value) in values {
                entity[key] = value
            }

            object["entity"] = entity

            return decode(try JSONSerialization.data(withJSONObject: object))
        } catch {
            preconditionFailure("The fixture \(fixture) no longer decodes: \(error)")
        }
    }

    private static func decode<Value: Decodable & Sendable>(_ data: Data) -> Value {
        do {
            return try ResponseDecoder.make().decode(EntityResponse<Value>.self, from: data).entity
        } catch {
            preconditionFailure("A search subject no longer decodes: \(error)")
        }
    }
}

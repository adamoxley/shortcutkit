import Foundation

extension KeyedDecodingContainer {
    /// The value under `key`, or `nil` if the key is missing, holds `null`, or holds a value of an unexpected type.
    ///
    /// This is the convention for an optional property, so one unexpected value in a beta API does not fail the whole
    /// item, or the page it is in.
    package func lenient<Value: Decodable>(_ key: Key, as type: Value.Type = Value.self) -> Value? {
        (try? decodeIfPresent(type, forKey: key)) ?? nil
    }

    /// Whether the key was missing, `null` or a value. A value of an unexpected type counts as missing.
    package func presence<Value: Decodable & Sendable>(
        _ key: Key,
        as type: Value.Type = Value.self
    ) -> Presence<Value> {
        guard contains(key) else {
            return .absent
        }

        if (try? decodeNil(forKey: key)) == true {
            return .null
        }

        return (try? decode(type, forKey: key)).map { .value($0) } ?? .absent
    }
}

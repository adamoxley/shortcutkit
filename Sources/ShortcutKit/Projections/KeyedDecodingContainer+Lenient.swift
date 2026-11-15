import Foundation

extension KeyedDecodingContainer {
    /// The value under `key`, or `nil` if the key is missing, holds `null`, or holds a value of an unexpected type.
    ///
    /// This is the convention for an optional property, so one unexpected value in a beta API does not fail the whole
    /// item, or the page it is in. A value of an unexpected type is reported through ``DropReport``, so it is never
    /// silent: it stops a Debug build and reaches the client's observer. A missing field or a `null` is not reported.
    package func lenient<Value: Decodable>(_ key: Key, as type: Value.Type = Value.self) -> Value? {
        guard contains(key), (try? decodeNil(forKey: key)) != true else {
            return nil
        }

        do {
            return try decode(type, forKey: key)
        } catch {
            reportDrop(of: Value.self, at: key)
            return nil
        }
    }

    /// Whether the key was missing, `null` or a value. A value of an unexpected type counts as missing, and is
    /// reported through ``DropReport``.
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

        do {
            return .value(try decode(type, forKey: key))
        } catch {
            reportDrop(of: Value.self, at: key)
            return .absent
        }
    }

    private func reportDrop<Value>(of type: Value.Type, at key: Key) {
        var path = ""

        for step in codingPath + [key] {
            if let index = step.intValue {
                path += "[\(index)]"
            } else {
                path += path.isEmpty ? step.stringValue : ".\(step.stringValue)"
            }
        }

        DropReport.report(DroppedField(type: String(describing: type), keyPath: path))
    }
}

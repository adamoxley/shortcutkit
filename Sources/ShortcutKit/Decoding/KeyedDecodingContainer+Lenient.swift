import Foundation

extension KeyedDecodingContainer {
    /// The value under `key`, or `nil` if the key is missing, holds `null`, or holds a value of an unexpected type.
    ///
    /// This is the convention for an optional property, so one unexpected value in a beta API does not fail the whole
    /// item, or the page it is in. It is never silent. A value of an unexpected type is reported through
    /// ``DropReport``: it stops a Debug build and reaches the client's observer.
    ///
    /// When the request that is being decoded asked for the field (see ``RequestedFields``), a field that is missing is
    /// reported too, and so is one that is null although the spec does not allow null for it. A field the spec allows
    /// to be null (`nullable`) is not reported when it is null, because null is what the API sends when nothing is set.
    /// A field the request did not ask for is never reported for being missing.
    ///
    /// - Parameter nullable: Whether the spec allows the field to be null.
    package func lenient<Value: Decodable>(
        _ key: Key,
        nullable: Bool = false,
        as type: Value.Type = Value.self
    ) -> Value? {
        let asked = RequestedFields.current?.asksFor(key.stringValue, at: codingPath.count) ?? false

        guard contains(key) else {
            if asked {
                reportDrop(of: Value.self, at: key, reason: .missing)
            }

            return nil
        }

        if (try? decodeNil(forKey: key)) == true {
            if asked && !nullable {
                reportDrop(of: Value.self, at: key, reason: .null)
            }

            return nil
        }

        do {
            return try decode(type, forKey: key)
        } catch {
            reportDrop(of: Value.self, at: key, reason: .invalidType)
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
            reportDrop(of: Value.self, at: key, reason: .invalidType)
            return .absent
        }
    }

    private func reportDrop<Value>(of type: Value.Type, at key: Key, reason: Observer.DropReason) {
        var path = ""

        for step in codingPath + [key] {
            if let index = step.intValue {
                path += "[\(index)]"
            } else {
                path += path.isEmpty ? step.stringValue : ".\(step.stringValue)"
            }
        }

        DropReport.report(DroppedField(type: String(describing: type), keyPath: path, reason: reason))
    }
}

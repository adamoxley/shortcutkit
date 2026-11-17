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
            reportDrop(of: Value.self, at: key, reason: .invalidType)
            return nil
        }
    }

    /// The value under `key`, or `nil` if it is missing, null or of an unexpected type, and says so to the observer
    /// when the field was asked for.
    ///
    /// This is for a field of a model the caller can choose the fields of. A value of an unexpected type is always
    /// reported. A field that was asked for and is missing is reported, and so is one that is null although the spec
    /// does not allow null for it. A field the spec allows to be null (`nullable`) is not reported when it is null,
    /// because null is what the API sends when nothing is set, and neither is a field that was not asked for.
    ///
    /// - Parameter nullable: Whether the spec allows the field to be null.
    package func field<Value: Decodable>(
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

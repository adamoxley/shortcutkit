import Foundation

/// Writes the fields of an update, leaving out every field that is unchanged.
///
/// This is the one place that decides how a change reaches the wire, so every update treats an untouched field and
/// a cleared one the same way: an untouched field has no key, and only a cleared nullable field is sent as `null`.
package struct UpdateBody {
    private var container: KeyedEncodingContainer<DynamicKey>

    package init(_ encoder: any Encoder) {
        container = encoder.container(keyedBy: DynamicKey.self)
    }

    package mutating func write<Value: Encodable>(_ change: Change<Value>, as name: String) throws {
        switch change {
        case .unchanged:
            break
        case .set(let value):
            try container.encode(value, forKey: key(name))
        }
    }

    package mutating func write<Value: Encodable>(_ change: NullableChange<Value>, as name: String) throws {
        switch change {
        case .unchanged:
            break
        case .set(let value):
            try container.encode(value, forKey: key(name))
        case .clear:
            try container.encodeNil(forKey: key(name))
        }
    }

    /// Writes a list field as up to three keys: `name`, `name_add` and `name_remove`. A part that is `nil` has no key.
    package mutating func write<Element: Encodable>(_ change: CollectionChange<Element>, as name: String) throws {
        if let replacement = change.replacement {
            try container.encode(replacement, forKey: key(name))
        }

        if let additions = change.additions {
            try container.encode(additions, forKey: key("\(name)_add"))
        }

        if let removals = change.removals {
            try container.encode(removals, forKey: key("\(name)_remove"))
        }
    }

    private func key(_ name: String) -> DynamicKey {
        DynamicKey(stringValue: name)!
    }
}

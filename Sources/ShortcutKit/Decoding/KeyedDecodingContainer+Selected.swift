extension KeyedDecodingContainer {
    /// The value of a field of a selection: present if the request asked for it, and `nil` if it did not.
    ///
    /// A field the request asked for is read as the spec says it is. If the spec does not allow null, the field must
    /// be there and not null, or the decode throws, as it does for a slim or full model. If the spec allows null
    /// (`nullable`), a missing or null field reads as `nil`. Either way a value of an unexpected type throws. A field
    /// the request did not ask for reads as `nil`, and nothing else is checked.
    ///
    /// - Parameter nullable: Whether the spec allows the field to be null.
    package func selected<Value: Decodable>(
        _ key: Key,
        nullable: Bool = false,
        as type: Value.Type = Value.self
    ) throws -> Value? {
        let asked = RequestedFields.current?.asksFor(key.stringValue, at: codingPath.count) ?? false

        guard asked else {
            return lenient(key, as: type)
        }

        return nullable ? try decodeIfPresent(type, forKey: key) : try decode(type, forKey: key)
    }
}

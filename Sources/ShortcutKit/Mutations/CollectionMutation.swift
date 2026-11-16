/// How to mutate a list field, such as an epic's owners: leave it, or send any combination of a replacement, entries to
/// add and entries to remove.
///
/// The API takes three separate keys for each list: the field itself, and the field with `_add` and `_remove`. This
/// type keeps all three, and each can be set on its own or together. It does not decide that any two cannot be
/// combined, because the API does not say so. A restriction the API turns out to enforce is applied by the update that
/// uses this type.
public struct CollectionMutation<Element: Sendable>: Sendable {
    /// The whole list, replacing what is there. An empty array empties the list. `nil` sends no replacement.
    public var replacement: [Element]?

    /// Entries to add to the list. `nil` sends no additions.
    public var additions: [Element]?

    /// Entries to remove from the list. `nil` sends no removals.
    public var removals: [Element]?

    /// - Parameters:
    ///   - replacement: The whole list, or `nil` to send no replacement.
    ///   - additions: Entries to add, or `nil` to send none.
    ///   - removals: Entries to remove, or `nil` to send none.
    public init(replacement: [Element]? = nil, additions: [Element]? = nil, removals: [Element]? = nil) {
        self.replacement = replacement
        self.additions = additions
        self.removals = removals
    }

    /// The list is not sent, so the API leaves it as it is.
    public static var unchanged: CollectionMutation {
        CollectionMutation()
    }

    /// Replaces the whole list with `entries`.
    public static func replace(with entries: [Element]) -> CollectionMutation {
        CollectionMutation(replacement: entries)
    }

    /// Adds `entries` to the list.
    public static func add(_ entries: [Element]) -> CollectionMutation {
        CollectionMutation(additions: entries)
    }

    /// Removes `entries` from the list.
    public static func remove(_ entries: [Element]) -> CollectionMutation {
        CollectionMutation(removals: entries)
    }

    /// Whether nothing is sent for this list.
    public var isUnchanged: Bool {
        replacement == nil && additions == nil && removals == nil
    }
}

extension CollectionMutation: Equatable where Element: Equatable {}

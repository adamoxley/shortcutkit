import Foundation

/// Which fields of a resource a call asks the API to return.
///
/// The API returns every field when it is not told which to send, so a lightweight call has to name what it needs. A
/// selection is a few fields, a named preset, or ``all``.
///
/// ```swift
/// let lean: Fields<Epic.Field> = [.name, .epicState]
/// let everything = Fields<Epic.Field>.all
/// ```
///
/// A request always asks for `id`, because an item without one cannot be told apart from the others. The fields are
/// sent in the order the resource's enum declares them, so the same selection always gives the same request.
public struct Fields<Field: QueryField>: Sendable, Hashable, ExpressibleByArrayLiteral {
    private enum Selection: Sendable, Hashable {
        case only(Set<Field>)
        case all
    }

    private let selection: Selection

    /// Every field the API has. The request leaves `fields` out, and the API sends all of them. A model reads the ones
    /// it knows and ignores the rest.
    public static var all: Fields {
        Fields(selection: .all)
    }

    /// - Parameter fields: The fields to ask for. `id` is always added.
    public init(_ fields: some Sequence<Field>) {
        selection = .only(Set(fields))
    }

    public init(arrayLiteral elements: Field...) {
        self.init(elements)
    }

    private init(selection: Selection) {
        self.selection = selection
    }

    /// This selection with more fields. Adding to ``all`` leaves it as ``all``.
    public func adding(_ more: Field...) -> Fields {
        guard case .only(let fields) = selection else {
            return self
        }

        return Fields(fields.union(more))
    }

    /// The names to send, `id` first and the rest in declaration order, or `nil` for ``all``.
    package var names: [String]? {
        guard case .only(let fields) = selection else {
            return nil
        }

        let others = Field.allCases.filter { fields.contains($0) && $0.rawValue != "id" }.map(\.rawValue)

        return ["id"] + others
    }

    /// The `fields` query item, or `nil` when every field is wanted.
    package var queryItem: URLQueryItem? {
        names.map { URLQueryItem(name: "fields", value: $0.joined(separator: ",")) }
    }

    /// The query items this selection adds to a request: `fields`, or none when every field is wanted.
    package var queryItems: [URLQueryItem] {
        queryItem.map { [$0] } ?? []
    }
}

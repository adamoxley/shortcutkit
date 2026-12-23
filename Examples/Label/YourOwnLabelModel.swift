import Foundation
import ShortcutKit

/// A model of your own. Mark it with `@Entity` and give it the properties you want, named after the label's fields.
/// Only those fields are requested, and each property's type is checked against the field's: `color` is optional
/// because the API allows null there.
@Entity(Label.Field.self)
struct LabelSwatch {
    let id: Label.ID
    let name: String
    let color: String?
}

func printTheSwatches(with client: ShortcutClient) async throws {
    for try await swatch in client.labels.all(LabelSwatch.self) {
        print(swatch.name)

        if let color = swatch.color {
            print("  \(color)")
        }
    }
}

func swatch(_ id: Label.ID, with client: ShortcutClient) async throws -> LabelSwatch {
    try await client.labels(id).get(LabelSwatch.self)
}

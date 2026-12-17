import Foundation
import ShortcutKit

/// Creates an enum custom field. It needs a name and one to 100 values, and each value can have a color. It comes back
/// as a `CustomField.Full`.
func createPriorityField(with client: ShortcutClient) async throws -> CustomField.Full {
    try await client.customFields.create(
        .init(
            name: "Priority",
            values: [.init(value: "Urgent", colorKey: .red), .init(value: "Normal")]))
}

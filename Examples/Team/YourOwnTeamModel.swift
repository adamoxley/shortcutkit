import Foundation
import ShortcutKit

/// A model of your own. Mark it with `@Entity`, name its properties after `Team.Field`, and the request asks for only
/// those fields.
@Entity(Team.Field.self)
struct TeamCard {
    let id: Team.ID
    let name: String
    let mentionName: String?
    let colorKey: Team.ColorKey?
}

/// Passes the type where you would pass a shape.
func printTeamCards(with client: ShortcutClient) async throws {
    for try await card in client.teams.all(TeamCard.self) {
        print("\(card.name) @\(card.mentionName ?? "-") \(card.colorKey?.rawValue ?? "no color")")
    }
}

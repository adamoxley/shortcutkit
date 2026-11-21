import ShortcutKit
import Testing

/// The slim models other resources embed are written with `@Entity`, so the fields each one asks for are the ones it
/// reads, and the compiler checks each property against its `Field`.
@Suite struct OldSlimFieldsTests {
    @Test func eachSlimAsksForItsOwnFields() {
        #expect(Label.Slim.fields.names == ["id", "name", "app_url", "uri"])
        #expect(Team.Slim.fields.names == ["id", "name", "app_url", "uri"])
        #expect(ShortcutKit.Comment.Slim.fields.names == ["id", "text", "deleted", "app_url", "uri"])
        #expect(Reaction.Slim.fields.names == ["id", "emoji", "uri"])
    }

    @Test func aTeamsColourAndCardAgingAreTypedCases() {
        #expect(Team.ColorKey(rawValue: "yellow-green") == .yellowGreen)
        #expect(Team.CardAgingMode(rawValue: "immediate") == .immediate)
        #expect(Team.CardAgingMode(rawValue: "never") == nil)
    }
}

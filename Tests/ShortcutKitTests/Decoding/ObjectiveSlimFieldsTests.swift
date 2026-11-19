import ShortcutKit
import Testing

/// `Objective.Slim` and the slims its fields refer to are written with `@Entity`, so the fields each one asks for are
/// the ones it reads.
@Suite struct ObjectiveSlimFieldsTests {
    @Test func eachSlimAsksForItsOwnFields() {
        #expect(Objective.Slim.fields.names == ["id", "name", "app_url", "uri"])
        #expect(Category.Slim.fields.names == ["id", "name", "uri"])
        #expect(KeyResult.Slim.fields.names == ["id", "name", "uri"])
    }

    @Test func anObjectivesStateIsATypedCase() {
        #expect(Objective.State(rawValue: "in progress") == .inProgress)
        #expect(Objective.State(rawValue: "to do") == .toDo)
        #expect(Objective.State(rawValue: "paused") == nil)
    }
}

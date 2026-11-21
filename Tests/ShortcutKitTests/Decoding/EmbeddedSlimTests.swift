import Foundation
import ShortcutKit
import Testing

/// Spec: `ObjectiveSlim`, `StorySlim`, `LabelSlim` and `TeamSlim` require `app_url`, `entity_type`, `id`, `name` and
/// `uri`. `CommentSlim` requires `app_url`, `deleted`, `entity_type`, `id`, `text` and `uri`, and allows null for all
/// but `deleted` and `entity_type`.
/// Observed: the fixtures under Fixtures/epics, written from the spec shape and not recorded.
/// Discrepancy: not yet checked against a live response.
@Suite struct EmbeddedSlimTests {
    private let web =
        #""app_url":"https://app.shortcut.com/acme/x/1","uri":"https://api.app.shortcut.com/api/v4/acme/x/1""#

    @Test func anObjectiveIsReadAsTheAPIDefinesIt() throws {
        let objective = try decode(Objective.Slim.self, #"{"id":3001,"name":"Grow",\#(web)}"#)

        #expect(objective.id.rawValue == 3001)
        #expect(objective.name == "Grow")
        #expect(objective.appURL.absoluteString == "https://app.shortcut.com/acme/x/1")
    }

    @Test func aStoryLabelAndTeamAreReadAsTheAPIDefinesThem() throws {
        let story = try decode(Story.Slim.self, #"{"id":5001,"name":"Draft",\#(web)}"#)
        let label = try decode(Label.Slim.self, #"{"id":9001,"name":"Urgent",\#(web)}"#)
        let team = try decode(
            Team.Slim.self,
            #"{"id":"00000000-0000-4000-8000-0000000000aa","name":"Core",\#(web)}"#)

        #expect(story.name == "Draft")
        #expect(label.name == "Urgent")
        #expect(team.uri.absoluteString == "https://api.app.shortcut.com/api/v4/acme/x/1")
    }

    @Test func aSlimEntityThatLeavesOutAFieldFails() {
        #expect(throws: DecodingError.self) { try decode(Objective.Slim.self, #"{"id":1,"name":"Grow"}"#) }
        #expect(throws: DecodingError.self) { try decode(Story.Slim.self, #"{"id":1,\#(web)}"#) }
        #expect(throws: DecodingError.self) { try decode(Label.Slim.self, #"{"name":"Urgent",\#(web)}"#) }
    }

    @Test func aCommentThatWasDeletedHasNullsWhereTheSpecAllowsThem() throws {
        let comment = try decode(
            ShortcutKit.Comment.Slim.self, #"{"id":null,"text":null,"deleted":true,"app_url":null,"uri":null}"#)

        #expect(comment.deleted)
        #expect(comment.id == nil)
        #expect(comment.text == nil)
    }

    @Test func aCommentThatWasNotDeletedHoldsItsValues() throws {
        let comment = try decode(
            ShortcutKit.Comment.Slim.self, #"{"id":42,"text":"Looks good","deleted":false,\#(web)}"#)

        #expect(comment.id?.rawValue == 42)
        #expect(comment.text == "Looks good")
        #expect(comment.deleted == false)
    }

    @Test func aCommentThatLeavesOutDeletedFails() {
        #expect(throws: DecodingError.self) { try decode(ShortcutKit.Comment.Slim.self, #"{"id":42,"text":"Hi"}"#) }
    }

    private func decode<Value: Decodable>(_ type: Value.Type, _ json: String) throws -> Value {
        try JSONDecoder().decode(type, from: Data(json.utf8))
    }
}

import ShortcutKit
import Testing

/// Each slim model an embedded list holds is written with `@Entity`, so the fields it asks for are the ones it reads.
@Suite struct EmbeddedStoryFieldsTests {
    @Test func eachEmbeddedFullAsksForItsOwnFields() {
        #expect(Branch.Slim.fields.names == ["id", "name", "uri"])
        #expect(ChecklistItem.Slim.fields.names == ["id", "description", "uri"])
        #expect(Commit.Slim.fields.names == ["id", "message", "uri"])
        #expect(CustomField.Slim.fields.names == ["id", "name", "uri"])
        #expect(CustomFieldValue.Slim.fields.names == ["id", "field", "value"])
        #expect(File.Slim.fields.names == ["id", "name", "uri"])
        #expect(Iteration.Slim.fields.names == ["id", "name", "app_url", "uri"])
        #expect(LinkedFile.Slim.fields.names == ["id", "name", "uri"])
        #expect(Project.Slim.fields.names == ["id", "name", "app_url", "uri"])
        #expect(PullRequest.Slim.fields.names == ["id", "name", "uri"])
        #expect(Repository.Slim.fields.names == ["id", "name", "uri"])
        #expect(StoryLink.Slim.fields.names == ["id", "subject", "verb", "object", "uri"])
        #expect(EntityTemplate.Slim.fields.names == ["id", "name", "uri"])
        #expect(Workflow.Slim.fields.names == ["id", "name", "uri"])
        #expect(WorkflowState.Slim.fields.names == ["id", "name", "workflow_name", "uri"])
    }

    @Test func aCustomFieldValueFullHoldsItsColourAsATypedCase() {
        #expect(CustomFieldValue.Full.fields.names?.count == 6)
        #expect(CustomFieldValue.ColorKey(rawValue: "midnight-blue") == .midnightBlue)
    }
}

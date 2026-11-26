import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct StoryTemplateTests {
    /// Spec: `Story.story_template` is a nullable `StoryTemplateSlim`: `id` (a UUID), `name` and `uri`.
    /// Observed: Fixtures/stories/entity.from-template.json, a story made from a template in the app, read with
    /// `fields=id,name,story_template`. The id and name are those of the entity template it was made from, and its
    /// `last_used_at` moved when the story was made.
    /// Discrepancy: the spec names it a story template and the routes an entity template, but they are one entity. The
    /// `uri` is under `story-templates`, which is not a route of the V4 API.
    @Test func aStoryMadeFromATemplateReportsTheEntityTemplate() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/entity.from-template", in: .module))

        let story = try await testClient(transport).stories(Story.ID(7001)).get(StoryWithTemplate.self)

        #expect(story.storyTemplate?.name == "Feature")
        #expect(story.storyTemplate?.id == EntityTemplate.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000e01")!))
        #expect(
            story.storyTemplate?.uri.path.hasSuffix("/story-templates/00000000-0000-4000-8000-000000000e01") == true)
        expectRequest(transport.requests.first, query: ["fields": "id,name,story_template"])
    }

    @Test func aStorysTemplateCanBeOpenedAsAnEntityTemplate() async throws {
        let transport = MockTransport()
        transport.script(
            .init(where: { $0.url?.path.contains("/stories/") == true }),
            reply: try .fixture("stories/entity.from-template", in: .module))
        transport.script(
            .init(where: { $0.url?.path.contains("/entity-templates/") == true }),
            reply: try .fixture("entity-templates/entity", in: .module))

        let client = testClient(transport)
        let story = try await client.stories(Story.ID(7001)).get(StoryWithTemplate.self)
        let template = try await client.entityTemplates(try #require(story.storyTemplate).id).get()

        #expect(template.name == "SDK Sandbox sdkw rich")
        expectRequest(
            transport.requests.last, path: "/api/v4/acme/entity-templates/00000000-0000-4000-8000-000000000E01")
    }
}

/// A model of the tests' own: a story's name and its template.
@Entity(Story.Field.self)
private struct StoryWithTemplate {
    let id: Story.ID
    let name: String
    let storyTemplate: EntityTemplate.Slim?
}

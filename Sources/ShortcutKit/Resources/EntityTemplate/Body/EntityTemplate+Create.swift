import Foundation

extension EntityTemplate {
    /// An entity template to create. The API needs a name and the contents of the story, which can be empty; the
    /// author is optional, and a field left `nil` is left out of the request.
    ///
    /// ```swift
    /// let template = try await client.entityTemplates.create(
    ///     .init(name: "Bug report", storyContents: .init(storyType: .bug, tasks: [.init(description: "Reproduce it")])))
    /// ```
    ///
    /// This covers every field the V4 create accepts, and no other.
    @CreateFields
    public struct Create: Encodable, Sendable {
        /// The template's name, 1 to 128 characters.
        public var name: String

        /// What a story made from the template starts with.
        public var storyContents: StoryContents.Create

        /// The member who is the template's author. The API's default, the member the token belongs to, applies when
        /// `nil`.
        public var authorID: Member.ID?

        /// The fields whose value breaks a limit the spec states, so the template is rejected before it is sent.
        func violations() -> [ShortcutError.Field] {
            var fields: [ShortcutError.Field] = []

            if !(1...128).contains(name.unicodeScalars.count) {
                fields.append(.init(name: "name", reason: "must be 1 to 128 characters"))
            }

            return fields + storyContents.violations()
        }
    }
}

extension EntityTemplate.StoryContents {
    /// What a story made from a template starts with, to create. Every field is optional, and a field left `nil` is
    /// left out of the request.
    ///
    /// This covers every field the V4 create accepts, and no other. The team is the API's `group_id`.
    @CreateFields
    public struct Create: Encodable, Sendable {
        /// The values to give the story's custom fields.
        public var customFields: [CustomFieldValue.Assignment]?

        /// The date the story is due.
        public var deadline: Date?

        /// The story's description, up to 512 characters.
        public var description: String?

        /// The epic the story belongs to.
        public var epicID: Epic.ID?

        /// The story's estimate.
        public var estimate: Int?

        /// Addresses of pages elsewhere to link to the story.
        public var externalLinks: [URL]?

        /// Existing files to attach.
        public var fileIDs: [File.ID]?

        /// The members following the story.
        public var followerIDs: [Member.ID]?

        /// The iteration the story belongs to.
        public var iterationID: Iteration.ID?

        /// The labels on the story.
        public var labelIDs: [Label.ID]?

        /// Existing linked files to attach.
        public var linkedFileIDs: [LinkedFile.ID]?

        /// The story's name, up to 512 characters.
        public var name: String?

        /// The story's owners.
        public var ownerIDs: [Member.ID]?

        /// Whether the story is a feature, a bug or a chore.
        public var storyType: Story.Kind?

        /// The sub-tasks the story starts with.
        public var subTasks: [SubTask.Create]?

        /// The team the story belongs to.
        @Key("group_id") public var teamID: Team.ID?

        /// The checklist items the story starts with.
        public var tasks: [ChecklistTask.Create]?

        /// The workflow state the story starts in.
        public var workflowStateID: WorkflowState.ID?

        /// The fields whose value breaks a limit the spec states, named from `story_contents`.
        func violations() -> [ShortcutError.Field] {
            EntityTemplate.StoryContents.limits(name: name, description: description, tasks: tasks, subTasks: subTasks)
        }
    }
}

extension EntityTemplate.StoryContents.ChecklistTask {
    /// A checklist item for a template's story to start with.
    @CreateFields
    public struct Create: Encodable, Sendable {
        /// The item's text, 1 to 2,048 characters.
        public var description: String

        /// Whether the item starts ticked off. The API's default is `false`.
        public var complete: Bool?

        /// The members who own the item.
        public var ownerIDs: [Member.ID]?
    }
}

extension EntityTemplate.StoryContents.SubTask {
    /// A sub-task for a template's story to start with.
    @CreateFields
    public struct Create: Encodable, Sendable {
        /// The sub-task's name, 1 to 512 characters.
        public var name: String

        /// The members who own the sub-task.
        public var ownerIDs: [Member.ID]?

        /// The workflow state the sub-task starts in.
        public var workflowStateID: WorkflowState.ID?
    }
}

extension EntityTemplate.StoryContents {
    /// The limits the spec states for a template's story, as the fields that break them. Create and update share them.
    static func limits(
        name: String?,
        description: String?,
        tasks: [ChecklistTask.Create]?,
        subTasks: [SubTask.Create]?
    ) -> [ShortcutError.Field] {
        var fields: [ShortcutError.Field] = []

        if let name, name.unicodeScalars.count > 512 {
            fields.append(.init(name: "story_contents.name", reason: "must be at most 512 characters"))
        }

        if let description, description.unicodeScalars.count > 512 {
            fields.append(.init(name: "story_contents.description", reason: "must be at most 512 characters"))
        }

        for (index, task) in (tasks ?? []).enumerated()
        where !(1...2048).contains(task.description.unicodeScalars.count) {
            fields.append(
                .init(name: "story_contents.tasks[\(index)].description", reason: "must be 1 to 2,048 characters"))
        }

        for (index, subTask) in (subTasks ?? []).enumerated()
        where !(1...512).contains(subTask.name.unicodeScalars.count) {
            fields.append(
                .init(name: "story_contents.sub_tasks[\(index)].name", reason: "must be 1 to 512 characters"))
        }

        return fields
    }
}

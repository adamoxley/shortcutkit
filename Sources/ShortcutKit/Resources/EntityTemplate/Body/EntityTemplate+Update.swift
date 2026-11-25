import Foundation

extension EntityTemplate {
    /// The mutations to make to an entity template. Every field starts as ``Mutation/unchanged``, so only the fields
    /// you set are sent.
    ///
    /// This covers every field the V4 update accepts, and no other. The contents of the story are changed with
    /// ``StoryContents/Update``, and only what that sets is changed: the rest of the story's contents stays as it is.
    @UpdateFields
    public struct Update: Sendable {
        /// The template's name, 1 to 128 characters.
        public var name: Mutation<String>

        /// The changes to what a story made from the template starts with.
        public var storyContents: Mutation<StoryContents.Update>

        /// The fields whose value breaks a limit the spec states, so the update is rejected before it is sent.
        func violations() -> [ShortcutError.Field] {
            var fields: [ShortcutError.Field] = []

            if case .set(let name) = name, !(1...128).contains(name.unicodeScalars.count) {
                fields.append(.init(name: "name", reason: "must be 1 to 128 characters"))
            }

            if case .set(let contents) = storyContents {
                fields += contents.violations()
            }

            return fields
        }
    }
}

extension EntityTemplate.StoryContents {
    /// The mutations to make to what a story made from a template starts with. Every field starts as
    /// ``Mutation/unchanged``.
    ///
    /// This covers every field the V4 update accepts, and no other. A field the API can clear uses
    /// ``NullableMutation``; a list uses ``CollectionMutation``, which can replace the list, add to it and remove from
    /// it. The sub-tasks and checklist items can only be replaced as a whole, and an empty list clears them. The API
    /// refuses to clear the description, the name and the story type, so those can only be set.
    @UpdateFields
    public struct Update: Sendable, Encodable {
        /// The values of the story's custom fields.
        public var customFields: CollectionMutation<CustomFieldValue.Assignment>

        /// The date the story is due. Clearing it removes the deadline.
        public var deadline: NullableMutation<Date>

        /// The story's description, up to 512 characters.
        public var description: Mutation<String>

        /// The epic the story belongs to. Clearing it takes the story out of its epic.
        public var epicID: NullableMutation<Epic.ID>

        /// The story's estimate. Clearing it removes the estimate.
        public var estimate: NullableMutation<Int>

        /// Addresses of pages elsewhere that are linked to the story.
        public var externalLinks: CollectionMutation<URL>

        /// The files attached to the story.
        public var fileIDs: CollectionMutation<File.ID>

        /// The members following the story.
        public var followerIDs: CollectionMutation<Member.ID>

        /// The iteration the story belongs to. Clearing it takes the story out of its iteration.
        public var iterationID: NullableMutation<Iteration.ID>

        /// The labels on the story.
        public var labelIDs: CollectionMutation<Label.ID>

        /// The linked files attached to the story.
        public var linkedFileIDs: CollectionMutation<LinkedFile.ID>

        /// The story's name, up to 512 characters.
        public var name: Mutation<String>

        /// The story's owners.
        public var ownerIDs: CollectionMutation<Member.ID>

        /// The project the story belongs to. Clearing it takes the story out of its project.
        public var projectID: NullableMutation<Project.ID>

        /// Whether the story is a feature, a bug or a chore.
        public var storyType: Mutation<Story.Kind>

        /// The sub-tasks the story starts with, replacing the ones there are. An empty list removes them all.
        public var subTasks: Mutation<[SubTask.Create]>

        /// The team the story belongs to. Clearing it takes the story out of its team.
        @Key("group_id") public var teamID: NullableMutation<Team.ID>

        /// The checklist items the story starts with, replacing the ones there are. An empty list removes them all.
        public var tasks: Mutation<[ChecklistTask.Create]>

        /// The workflow state the story starts in. Clearing it removes the state.
        public var workflowStateID: NullableMutation<WorkflowState.ID>

        public func encode(to encoder: any Encoder) throws {
            var body = UpdateBody(encoder)
            try write(to: &body)
        }

        /// The fields whose value breaks a limit the spec states, named from `story_contents`.
        func violations() -> [ShortcutError.Field] {
            var name: String?
            var description: String?
            var tasks: [ChecklistTask.Create]?
            var subTasks: [SubTask.Create]?

            if case .set(let value) = self.name { name = value }
            if case .set(let value) = self.description { description = value }
            if case .set(let value) = self.tasks { tasks = value }
            if case .set(let value) = self.subTasks { subTasks = value }

            return EntityTemplate.StoryContents.limits(
                name: name, description: description, tasks: tasks, subTasks: subTasks)
        }
    }
}

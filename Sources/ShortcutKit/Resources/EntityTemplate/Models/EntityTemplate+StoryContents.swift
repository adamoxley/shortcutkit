import Foundation

extension EntityTemplate {
    /// The story fields an entity template stores.
    ///
    /// The API does not apply them: to start a story from a template, read them into a ``Story/Create``. See
    /// ``EntityTemplates``.
    ///
    /// The API leaves out what the template does not set: a template with nothing in `story_contents` has only a
    /// `description` of `null`. So every single value is optional, and every list is empty when the template has none.
    public struct StoryContents: Decodable, Sendable, Equatable {
        /// The story's name.
        public let name: String?

        /// The story's description, or `nil` when the template has none.
        public let description: String?

        /// Whether the story is a feature, a bug or a chore.
        public let storyType: Story.Kind?

        /// The story's estimate.
        public let estimate: Int?

        /// The date the story is due.
        public let deadline: Date?

        /// The epic the story belongs to.
        public let epic: Epic.Slim?

        /// The iteration the story belongs to.
        public let iteration: Iteration.Slim?

        /// The team the story belongs to. The API calls it the group when it is sent.
        public let team: Team.Slim?

        /// The project the story belongs to.
        public let project: Project.Slim?

        /// The workflow state the template stores.
        public let workflowState: WorkflowState.Slim?

        /// The story's owners.
        public let owners: [Member.Slim]

        /// The members following the story.
        public let followers: [Member.Slim]

        /// The labels on the story.
        public let labels: [Label.Slim]

        /// The files attached to the story.
        public let files: [File.Slim]

        /// The linked files attached to the story.
        public let linkedFiles: [LinkedFile.Slim]

        /// The values of the story's custom fields.
        public let customFields: [CustomFieldValue.Assignment]

        /// Addresses of pages elsewhere that are linked to the story.
        public let externalLinks: [URL]

        /// The checklist items the template stores.
        public let tasks: [ChecklistTask]

        /// The sub-tasks the template stores.
        public let subTasks: [SubTask]

        private enum CodingKeys: String, CodingKey {
            case name, description, estimate, deadline, epic, iteration, team, project, owners, followers, labels, files
            case tasks
            case storyType = "story_type"
            case workflowState = "workflow_state"
            case linkedFiles = "linked_files"
            case customFields = "custom_fields"
            case externalLinks = "external_links"
            case subTasks = "sub_tasks"
        }

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)

            name = try container.decodeIfPresent(String.self, forKey: .name)
            description = try container.decodeIfPresent(String.self, forKey: .description)
            storyType = try container.decodeIfPresent(Story.Kind.self, forKey: .storyType)
            estimate = try container.decodeIfPresent(Int.self, forKey: .estimate)
            deadline = try container.decodeIfPresent(Date.self, forKey: .deadline)
            epic = try container.decodeIfPresent(Epic.Slim.self, forKey: .epic)
            iteration = try container.decodeIfPresent(Iteration.Slim.self, forKey: .iteration)
            team = try container.decodeIfPresent(Team.Slim.self, forKey: .team)
            project = try container.decodeIfPresent(Project.Slim.self, forKey: .project)
            workflowState = try container.decodeIfPresent(WorkflowState.Slim.self, forKey: .workflowState)
            owners = try container.decodeIfPresent([Member.Slim].self, forKey: .owners) ?? []
            followers = try container.decodeIfPresent([Member.Slim].self, forKey: .followers) ?? []
            labels = try container.decodeIfPresent([Label.Slim].self, forKey: .labels) ?? []
            files = try container.decodeIfPresent([File.Slim].self, forKey: .files) ?? []
            linkedFiles = try container.decodeIfPresent([LinkedFile.Slim].self, forKey: .linkedFiles) ?? []
            customFields =
                try container.decodeIfPresent([CustomFieldValue.Assignment].self, forKey: .customFields) ?? []
            externalLinks = try container.decodeIfPresent([URL].self, forKey: .externalLinks) ?? []
            tasks = try container.decodeIfPresent([ChecklistTask].self, forKey: .tasks) ?? []
            subTasks = try container.decodeIfPresent([SubTask].self, forKey: .subTasks) ?? []
        }
    }
}

extension EntityTemplate.StoryContents {
    /// A checklist item an entity template stores.
    public struct ChecklistTask: Decodable, Sendable, Equatable {
        /// The item's text.
        public let description: String

        /// Whether the item is stored as ticked off.
        public let complete: Bool

        /// The item's place in the template's checklist, counting from 0.
        public let position: Int

        /// The members who own the item.
        public let owners: [Member.Slim]

        private enum CodingKeys: String, CodingKey {
            case description, complete, position, owners
        }

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)

            description = try container.decode(String.self, forKey: .description)
            complete = try container.decode(Bool.self, forKey: .complete)
            position = try container.decode(Int.self, forKey: .position)
            owners = try container.decodeIfPresent([Member.Slim].self, forKey: .owners) ?? []
        }
    }

    /// A sub-task an entity template stores.
    public struct SubTask: Decodable, Sendable, Equatable {
        /// The sub-task's name.
        public let name: String

        /// The sub-task's place among the sub-tasks, counting from 0.
        public let position: Int

        /// The workflow state stored for the sub-task, or `nil` when the template sets none.
        public let workflowState: WorkflowState.Slim?

        /// The members who own the sub-task.
        public let owners: [Member.Slim]

        private enum CodingKeys: String, CodingKey {
            case name, position, owners
            case workflowState = "workflow_state"
        }

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)

            name = try container.decode(String.self, forKey: .name)
            position = try container.decode(Int.self, forKey: .position)
            workflowState = try container.decodeIfPresent(WorkflowState.Slim.self, forKey: .workflowState)
            owners = try container.decodeIfPresent([Member.Slim].self, forKey: .owners) ?? []
        }
    }
}

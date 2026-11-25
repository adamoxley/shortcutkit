import Foundation

extension Story {
    /// A story with every field the API describes, none of them optional unless the API allows null.
    ///
    /// The V4 spec marks `completed_at`, `completed_at_override`, `deadline`, `epic`, `estimate`, `external_id`,
    /// `formatted_vcs_branch_name`, `moved_at`, `parent_story`, `project`, `started_at`, `started_at_override`,
    /// `story_template` and `team` nullable, so those are the only optional properties. A response that leaves any
    /// other field out fails to decode.
    ///
    /// The request names every field in ``Story/Field``, so the API leaves out any field that is not in it, such as
    /// `entity_type`. The embedded lists hold the first few items only: read a list's total for the count.
    @Entity(Story.Field.self)
    public struct Full: Equatable {
        /// The story's identifier.
        public let id: Story.ID

        /// The story's name.
        public let name: String

        /// The story's description.
        public let description: String

        /// The address of the story's page on the web.
        public let appURL: URL

        /// Whether the story has been archived.
        public let archived: Bool

        /// Whether the story is blocked.
        public let blocked: Bool

        /// Whether the story blocks another story.
        public let blocker: Bool

        /// The story's branches.
        public let branches: EmbeddedList<Branch.Slim>

        /// The story's checklist items.
        public let checklistItems: EmbeddedList<ChecklistItem.Slim>

        /// The story's comments.
        public let comments: EmbeddedList<Comment.Slim>

        /// The story's commits.
        public let commits: EmbeddedList<Commit.Slim>

        /// Whether the story has been completed.
        public let completed: Bool

        /// When the story was completed, or `nil` if it has not been.
        public let completedAt: Date?

        /// The completion date set by hand, or `nil` if there is none.
        public let completedAtOverride: Date?

        /// When the story was created.
        public let createdAt: Date

        /// The story's custom field values.
        public let customFieldValues: EmbeddedList<CustomFieldValue.Slim>

        /// The story's deadline, or `nil` if it has none.
        public let deadline: Date?

        /// The epic the story belongs to, or `nil` if it has none.
        public let epic: Epic.Slim?

        /// The story's estimate, or `nil` if it has none.
        public let estimate: Int?

        /// The story's identifier in another system, or `nil` if it has none.
        public let externalID: String?

        /// The story's external links.
        public let externalLinks: EmbeddedList<ExternalLink>

        /// The story's files.
        public let files: EmbeddedList<File.Slim>

        /// The members following the story.
        public let followers: EmbeddedList<Member.Slim>

        /// The suggested Git branch name for the story, or `nil` if the workspace has no branch name format.
        public let formattedVcsBranchName: String?

        /// The story's iterations.
        public let iterations: EmbeddedList<Iteration.Slim>

        /// The story's labels.
        public let labels: EmbeddedList<Label.Slim>

        /// The story's linked files.
        public let linkedFiles: EmbeddedList<LinkedFile.Slim>

        /// The members mentioned in the story.
        public let mentionedMembers: EmbeddedList<Member.Slim>

        /// The teams mentioned in the story.
        public let mentionedTeams: EmbeddedList<Team.Slim>

        /// When the story last moved to another workflow state, or `nil` if it has not.
        public let movedAt: Date?

        /// The story's owners.
        public let owners: EmbeddedList<Member.Slim>

        /// The story this one is a sub-task of, or `nil` if it is not a sub-task.
        public let parentStory: Story.Slim?

        /// The story's position in its workflow state.
        public let position: Int

        /// The project the story belongs to, or `nil` if it has none.
        public let project: Project.Slim?

        /// The story's pull requests.
        public let pullRequests: EmbeddedList<PullRequest.Slim>

        /// The member who requested the story.
        public let requester: Member.Slim

        /// Whether the story has been started.
        public let started: Bool

        /// When the story was started, or `nil` if it has not been.
        public let startedAt: Date?

        /// The start date set by hand, or `nil` if there is none.
        public let startedAtOverride: Date?

        /// The story's links to other stories.
        public let storyLinks: EmbeddedList<StoryLink.Slim>

        /// The template the story was made from, or `nil` if it was not made from one.
        public let storyTemplate: EntityTemplate.Slim?

        /// Whether the story is a feature, a bug or a chore.
        public let storyType: Kind

        /// The story's sub-tasks.
        public let subTaskStories: EmbeddedList<Story.Slim>

        /// The team the story belongs to, or `nil` if it has none.
        public let team: Team.Slim?

        /// When the story was last updated.
        public let updatedAt: Date

        /// The address of the story in the API.
        public let uri: URL

        /// The workflow the story is in.
        public let workflow: Workflow.Slim

        /// The workflow state the story is in.
        public let workflowState: WorkflowState.Slim
    }
}

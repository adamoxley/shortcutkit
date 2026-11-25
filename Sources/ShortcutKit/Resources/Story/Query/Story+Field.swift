import Foundation

extension Story {
    /// The fields of a story that a call can ask for.
    ///
    /// Each descriptor holds the API's name for the field and the type of its value, and the models decode with them,
    /// so what is requested and what is read cannot drift apart. A field the API allows to be null has an optional
    /// value type.
    public enum Field: FieldNamespace {
        public static let id = FieldDescriptor<Field, Story.ID>("id")
        public static let name = FieldDescriptor<Field, String>("name")
        public static let description = FieldDescriptor<Field, String>("description")
        public static let appURL = FieldDescriptor<Field, URL>("app_url")
        public static let archived = FieldDescriptor<Field, Bool>("archived")
        public static let blocked = FieldDescriptor<Field, Bool>("blocked")
        public static let blocker = FieldDescriptor<Field, Bool>("blocker")
        public static let branches = FieldDescriptor<Field, EmbeddedList<Branch.Slim>>("branches")
        public static let checklistItems = FieldDescriptor<Field, EmbeddedList<ChecklistItem.Slim>>("checklist_items")
        public static let comments = FieldDescriptor<Field, EmbeddedList<Comment.Slim>>("comments")
        public static let commits = FieldDescriptor<Field, EmbeddedList<Commit.Slim>>("commits")
        public static let completed = FieldDescriptor<Field, Bool>("completed")
        public static let completedAt = FieldDescriptor<Field, Date?>("completed_at")
        public static let completedAtOverride = FieldDescriptor<Field, Date?>("completed_at_override")
        public static let createdAt = FieldDescriptor<Field, Date>("created_at")
        public static let customFieldValues = FieldDescriptor<Field, EmbeddedList<CustomFieldValue.Slim>>(
            "custom_field_values")
        public static let deadline = FieldDescriptor<Field, Date?>("deadline")
        public static let epic = FieldDescriptor<Field, Epic.Slim?>("epic")
        public static let estimate = FieldDescriptor<Field, Int?>("estimate")
        public static let externalID = FieldDescriptor<Field, String?>("external_id")
        public static let externalLinks = FieldDescriptor<Field, EmbeddedList<ExternalLink>>("external_links")
        public static let files = FieldDescriptor<Field, EmbeddedList<File.Slim>>("files")
        public static let followers = FieldDescriptor<Field, EmbeddedList<Member.Slim>>("followers")
        public static let formattedVcsBranchName = FieldDescriptor<Field, String?>("formatted_vcs_branch_name")
        public static let iterations = FieldDescriptor<Field, EmbeddedList<Iteration.Slim>>("iterations")
        public static let labels = FieldDescriptor<Field, EmbeddedList<Label.Slim>>("labels")
        public static let linkedFiles = FieldDescriptor<Field, EmbeddedList<LinkedFile.Slim>>("linked_files")
        public static let mentionedMembers = FieldDescriptor<Field, EmbeddedList<Member.Slim>>("mentioned_members")
        public static let mentionedTeams = FieldDescriptor<Field, EmbeddedList<Team.Slim>>("mentioned_teams")
        public static let movedAt = FieldDescriptor<Field, Date?>("moved_at")
        public static let owners = FieldDescriptor<Field, EmbeddedList<Member.Slim>>("owners")
        public static let parentStory = FieldDescriptor<Field, Story.Slim?>("parent_story")
        public static let position = FieldDescriptor<Field, Int>("position")
        public static let project = FieldDescriptor<Field, Project.Slim?>("project")
        public static let pullRequests = FieldDescriptor<Field, EmbeddedList<PullRequest.Slim>>("pull_requests")
        public static let requester = FieldDescriptor<Field, Member.Slim>("requester")
        public static let started = FieldDescriptor<Field, Bool>("started")
        public static let startedAt = FieldDescriptor<Field, Date?>("started_at")
        public static let startedAtOverride = FieldDescriptor<Field, Date?>("started_at_override")
        public static let storyLinks = FieldDescriptor<Field, EmbeddedList<StoryLink.Slim>>("story_links")
        public static let storyTemplate = FieldDescriptor<Field, EntityTemplate.Slim?>("story_template")
        public static let storyType = FieldDescriptor<Field, Kind>("story_type")
        public static let subTaskStories = FieldDescriptor<Field, EmbeddedList<Story.Slim>>("sub_task_stories")
        public static let team = FieldDescriptor<Field, Team.Slim?>("team")
        public static let updatedAt = FieldDescriptor<Field, Date>("updated_at")
        public static let uri = FieldDescriptor<Field, URL>("uri")
        public static let workflow = FieldDescriptor<Field, Workflow.Slim>("workflow")
        public static let workflowState = FieldDescriptor<Field, WorkflowState.Slim>("workflow_state")
    }
}

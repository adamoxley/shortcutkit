import Foundation

extension Story {
    /// A story to create. The API needs a name and the workflow state the story starts in; everything else is
    /// optional, and a field left `nil` is left out of the request.
    ///
    /// ```swift
    /// let story = try await client.stories.create(.init(name: "Draft the welcome email", workflowStateID: state))
    /// ```
    ///
    /// This covers every field the V4 create accepts, and no other.
    public struct Create: Encodable, Sendable {
        /// The story's name, 1 to 512 characters.
        public var name: String

        /// The workflow state the story starts in.
        public var workflowStateID: WorkflowState.ID

        /// Whether the story starts archived.
        public var archived: Bool?

        /// Checklist items to add to the story.
        public var checklistItems: [ChecklistItem.Create]?

        /// Values to give the story's custom fields.
        public var customFieldValues: [CustomFieldValue.Assignment]?

        /// The date the story is due.
        public var deadline: Date?

        /// The story's description, up to 100,000 characters.
        public var description: String?

        /// The epic the story belongs to.
        public var epicID: Epic.ID?

        /// The story's estimate.
        public var estimate: Int?

        /// An identifier from another system, up to 128 characters.
        public var externalID: String?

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

        /// The story's owners.
        public var ownerIDs: [Member.ID]?

        /// The story this one is a sub-task of.
        public var parentStoryID: Story.ID?

        /// The project the story belongs to.
        public var projectID: Project.ID?

        /// The member who requested the story. The API's default, the member the token belongs to, applies when `nil`.
        public var requesterID: Member.ID?

        /// Where the story goes in its workflow state.
        public var setPosition: Position?

        /// Links from this story to other stories.
        public var storyLinks: [Link]?

        /// Whether the story is a feature, a bug or a chore.
        public var storyType: Kind?

        /// The team the story belongs to.
        public var teamID: Team.ID?

        public init(
            name: String,
            workflowStateID: WorkflowState.ID,
            archived: Bool? = nil,
            checklistItems: [ChecklistItem.Create]? = nil,
            customFieldValues: [CustomFieldValue.Assignment]? = nil,
            deadline: Date? = nil,
            description: String? = nil,
            epicID: Epic.ID? = nil,
            estimate: Int? = nil,
            externalID: String? = nil,
            externalLinks: [URL]? = nil,
            fileIDs: [File.ID]? = nil,
            followerIDs: [Member.ID]? = nil,
            iterationID: Iteration.ID? = nil,
            labelIDs: [Label.ID]? = nil,
            linkedFileIDs: [LinkedFile.ID]? = nil,
            ownerIDs: [Member.ID]? = nil,
            parentStoryID: Story.ID? = nil,
            projectID: Project.ID? = nil,
            requesterID: Member.ID? = nil,
            setPosition: Position? = nil,
            storyLinks: [Link]? = nil,
            storyType: Kind? = nil,
            teamID: Team.ID? = nil
        ) {
            self.name = name
            self.workflowStateID = workflowStateID
            self.archived = archived
            self.checklistItems = checklistItems
            self.customFieldValues = customFieldValues
            self.deadline = deadline
            self.description = description
            self.epicID = epicID
            self.estimate = estimate
            self.externalID = externalID
            self.externalLinks = externalLinks
            self.fileIDs = fileIDs
            self.followerIDs = followerIDs
            self.iterationID = iterationID
            self.labelIDs = labelIDs
            self.linkedFileIDs = linkedFileIDs
            self.ownerIDs = ownerIDs
            self.parentStoryID = parentStoryID
            self.projectID = projectID
            self.requesterID = requesterID
            self.setPosition = setPosition
            self.storyLinks = storyLinks
            self.storyType = storyType
            self.teamID = teamID
        }

        private enum CodingKeys: String, CodingKey {
            case name, archived, deadline, description, estimate
            case workflowStateID = "workflow_state_id"
            case checklistItems = "checklist_items"
            case customFieldValues = "custom_field_values"
            case epicID = "epic_id"
            case externalID = "external_id"
            case externalLinks = "external_links"
            case fileIDs = "file_ids"
            case followerIDs = "follower_ids"
            case iterationID = "iteration_id"
            case labelIDs = "label_ids"
            case linkedFileIDs = "linked_file_ids"
            case ownerIDs = "owner_ids"
            case parentStoryID = "parent_story_id"
            case projectID = "project_id"
            case requesterID = "requester_id"
            case setPosition = "set_position"
            case storyLinks = "story_links"
            case storyType = "story_type"
            case teamID = "team_id"
        }

        /// The fields whose value breaks a limit the spec states, so the story is rejected before it is sent.
        func violations() -> [ShortcutError.Field] {
            var fields: [ShortcutError.Field] = []

            if !(1...512).contains(name.unicodeScalars.count) {
                fields.append(.init(name: "name", reason: "must be 1 to 512 characters"))
            }

            if let description, description.unicodeScalars.count > 100_000 {
                fields.append(.init(name: "description", reason: "must be at most 100,000 characters"))
            }

            if let externalID, externalID.unicodeScalars.count > 128 {
                fields.append(.init(name: "external_id", reason: "must be at most 128 characters"))
            }

            for (index, item) in (checklistItems ?? []).enumerated() {
                fields += item.violations(prefix: "checklist_items[\(index)]")
            }

            return fields
        }
    }
}

extension Story.Create {
    /// A link from the story being created to another story. The story being created is one side of the link, so
    /// only the other side is given.
    ///
    /// ```swift
    /// Story.Create.Link(.blocks, object: otherStory)    // the new story blocks `otherStory`
    /// Story.Create.Link(.blocks, subject: otherStory)   // `otherStory` blocks the new story
    /// ```
    public struct Link: Encodable, Sendable, Hashable {
        /// How the subject acts on the object.
        public var verb: StoryLink.Verb

        /// The story the link points to, when the new story is the subject.
        public var objectStoryID: Story.ID?

        /// The story the link starts from, when the new story is the object.
        public var subjectStoryID: Story.ID?

        /// A link where the new story is the subject, such as one that blocks `object`.
        public init(_ verb: StoryLink.Verb, object: Story.ID) {
            self.verb = verb
            self.objectStoryID = object
            self.subjectStoryID = nil
        }

        /// A link where the new story is the object, such as one that `subject` blocks.
        public init(_ verb: StoryLink.Verb, subject: Story.ID) {
            self.verb = verb
            self.objectStoryID = nil
            self.subjectStoryID = subject
        }

        private enum CodingKeys: String, CodingKey {
            case verb
            case objectStoryID = "object_story_id"
            case subjectStoryID = "subject_story_id"
        }
    }
}

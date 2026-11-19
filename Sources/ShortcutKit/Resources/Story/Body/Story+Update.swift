import Foundation

extension Story {
    /// The mutations to make to a story. Every field starts as ``Mutation/unchanged``, so only the fields you set are
    /// sent.
    ///
    /// This covers every field the V4 update accepts, and no other, so a field the API does not take cannot be sent.
    /// A field the API can clear uses ``NullableMutation``, and any other field uses ``Mutation``, which has no way to
    /// clear it. A list uses ``CollectionMutation``, which can replace the list, add to it and remove from it.
    public struct Update: Sendable {
        /// Archives or unarchives the story.
        public var archived: Mutation<Bool>

        /// The values of the story's custom fields.
        public var customFieldValues: CollectionMutation<CustomFieldValue.Assignment>

        /// The date the story is due. Clearing it removes the deadline.
        public var deadline: NullableMutation<Date>

        /// The story's description, up to 100,000 characters.
        public var description: Mutation<String>

        /// The epic the story belongs to. Clearing it takes the story out of its epic.
        public var epicID: NullableMutation<Epic.ID>

        /// The story's estimate. Clearing it removes the estimate.
        public var estimate: NullableMutation<Int>

        /// An identifier from another system, up to 128 characters.
        public var externalID: Mutation<String>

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

        /// The story's name, 1 to 512 characters.
        public var name: Mutation<String>

        /// The story's owners.
        public var ownerIDs: CollectionMutation<Member.ID>

        /// The story this one is a sub-task of. Clearing it makes the story stand alone.
        public var parentStoryID: NullableMutation<Story.ID>

        /// The project the story belongs to. Clearing it takes the story out of its project.
        public var projectID: NullableMutation<Project.ID>

        /// The member who requested the story.
        public var requesterID: Mutation<Member.ID>

        /// Where the story goes in its workflow state.
        public var setPosition: Mutation<Position>

        /// Whether the story is a feature, a bug or a chore.
        public var storyType: Mutation<Kind>

        /// The team the story belongs to. Clearing it takes the story out of its team.
        public var teamID: NullableMutation<Team.ID>

        /// The workflow state the story is in.
        public var workflowStateID: Mutation<WorkflowState.ID>

        public init(
            archived: Mutation<Bool> = .unchanged,
            customFieldValues: CollectionMutation<CustomFieldValue.Assignment> = .unchanged,
            deadline: NullableMutation<Date> = .unchanged,
            description: Mutation<String> = .unchanged,
            epicID: NullableMutation<Epic.ID> = .unchanged,
            estimate: NullableMutation<Int> = .unchanged,
            externalID: Mutation<String> = .unchanged,
            externalLinks: CollectionMutation<URL> = .unchanged,
            fileIDs: CollectionMutation<File.ID> = .unchanged,
            followerIDs: CollectionMutation<Member.ID> = .unchanged,
            iterationID: NullableMutation<Iteration.ID> = .unchanged,
            labelIDs: CollectionMutation<Label.ID> = .unchanged,
            linkedFileIDs: CollectionMutation<LinkedFile.ID> = .unchanged,
            name: Mutation<String> = .unchanged,
            ownerIDs: CollectionMutation<Member.ID> = .unchanged,
            parentStoryID: NullableMutation<Story.ID> = .unchanged,
            projectID: NullableMutation<Project.ID> = .unchanged,
            requesterID: Mutation<Member.ID> = .unchanged,
            setPosition: Mutation<Position> = .unchanged,
            storyType: Mutation<Kind> = .unchanged,
            teamID: NullableMutation<Team.ID> = .unchanged,
            workflowStateID: Mutation<WorkflowState.ID> = .unchanged
        ) {
            self.archived = archived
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
            self.name = name
            self.ownerIDs = ownerIDs
            self.parentStoryID = parentStoryID
            self.projectID = projectID
            self.requesterID = requesterID
            self.setPosition = setPosition
            self.storyType = storyType
            self.teamID = teamID
            self.workflowStateID = workflowStateID
        }

        /// The fields whose value breaks a limit the spec states, so the update is rejected before it is sent.
        func violations() -> [ShortcutError.Field] {
            var fields: [ShortcutError.Field] = []

            if case .set(let name) = name, !(1...512).contains(name.unicodeScalars.count) {
                fields.append(.init(name: "name", reason: "must be 1 to 512 characters"))
            }

            if case .set(let description) = description, description.unicodeScalars.count > 100_000 {
                fields.append(.init(name: "description", reason: "must be at most 100,000 characters"))
            }

            if case .set(let externalID) = externalID, externalID.unicodeScalars.count > 128 {
                fields.append(.init(name: "external_id", reason: "must be at most 128 characters"))
            }

            return fields
        }

        /// Writes the changed fields under the keys the API uses, and nothing else.
        func write(to body: inout UpdateBody) throws {
            try body.write(archived, as: "archived")
            try body.write(customFieldValues, as: "custom_field_values")
            try body.write(deadline, as: "deadline")
            try body.write(description, as: "description")
            try body.write(epicID, as: "epic_id")
            try body.write(estimate, as: "estimate")
            try body.write(externalID, as: "external_id")
            try body.write(externalLinks, as: "external_links")
            try body.write(fileIDs, as: "file_ids")
            try body.write(followerIDs, as: "follower_ids")
            try body.write(iterationID, as: "iteration_id")
            try body.write(labelIDs, as: "label_ids")
            try body.write(linkedFileIDs, as: "linked_file_ids")
            try body.write(name, as: "name")
            try body.write(ownerIDs, as: "owner_ids")
            try body.write(parentStoryID, as: "parent_story_id")
            try body.write(projectID, as: "project_id")
            try body.write(requesterID, as: "requester_id")
            try body.write(setPosition, as: "set_position")
            try body.write(storyType, as: "story_type")
            try body.write(teamID, as: "team_id")
            try body.write(workflowStateID, as: "workflow_state_id")
        }
    }
}

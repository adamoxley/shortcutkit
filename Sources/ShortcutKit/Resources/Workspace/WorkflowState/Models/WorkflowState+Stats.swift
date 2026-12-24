extension WorkflowState {
    /// The number of stories and story templates in a workflow state. Archived stories are not counted.
    ///
    /// ```swift
    /// let stats = try await client.workflowStates(id).stats()
    /// ```
    public struct Stats: Equatable, Sendable, Decodable {
        /// The number of stories in the state.
        public let numStories: Int

        /// The number of story templates that use the state.
        public let numStoryTemplates: Int

        private enum CodingKeys: String, CodingKey {
            case numStories = "num_stories"
            case numStoryTemplates = "num_story_templates"
        }
    }
}

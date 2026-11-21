extension StoryComment {
    /// The fields a list of a story's comments, or of a comment's replies, can be ordered by.
    public enum OrderField: String, OrderableField {
        /// Where each comment sits in the story's thread.
        case position
    }
}

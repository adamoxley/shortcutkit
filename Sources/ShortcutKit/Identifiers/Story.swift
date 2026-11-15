/// A story. Its projections and operations are nested here, and `Story.ID` identifies one.
public enum Story {
    /// The identifier of a story. The API's story ids are 64-bit integers.
    public typealias ID = Identifier<Story, Int>
}

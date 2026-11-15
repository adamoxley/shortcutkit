/// An epic. Its projections and operations are nested here, and `Epic.ID` identifies one.
public enum Epic {
    /// The identifier of an epic. The API's epic ids are 64-bit integers.
    public typealias ID = Identifier<Epic, Int>
}

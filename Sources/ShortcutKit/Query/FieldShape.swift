/// What an operation returns and which fields it asks the API for.
///
/// A resource names its own with a generic alias, such as ``Member/Shape``, and offers the shapes the API supports as
/// static members, such as `.slim`, `.full` and `.fields([...])`. The result type of the operation follows from the
/// shape passed, so `client.members(id).get(.full)` returns a ``Member/Full``.
public struct FieldShape<Model: Identifiable & Decodable & Sendable, Field: QueryField>: Sendable {
    package let fields: Fields<Field>

    /// A shape that asks for `fields` and decodes the response into `Model`.
    public init(fields: Fields<Field>) {
        self.fields = fields
    }

    /// A shape for a model that declares its own fields.
    public init(_ model: Model.Type) where Model: FieldsModel, Model.Field == Field {
        fields = Model.fields
    }
}

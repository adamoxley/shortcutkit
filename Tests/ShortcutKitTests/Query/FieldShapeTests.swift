import Foundation
import ShortcutKit
import Testing

private enum Colour: FieldNamespace {
    static let id = FieldDescriptor<Colour, Int>("id")
    static let name = FieldDescriptor<Colour, String>("name")
    static let hue = FieldDescriptor<Colour, String>("hue")
}

private struct Swatch: FieldsModel {
    static var fields: Fields<Colour> {
        Fields(Colour.hue)
    }

    let id: Int
    let hue: String

    init(from decoder: any Decoder) throws {
        let container = try FieldContainer<Colour>(decoder)

        id = try container.decode(Colour.id)
        hue = try container.decode(Colour.hue)
    }
}

@Suite struct FieldShapeTests {
    @Test func aShapeFromAModelAsksForTheFieldsTheModelDeclares() {
        let shape = FieldShape<Swatch, Colour>(Swatch.self)

        #expect(shape.fields.names == ["id", "hue"])
    }

    @Test func aShapeFromFieldsAsksForExactlyThoseWithIDFirst() {
        let shape = FieldShape<Swatch, Colour>(fields: Fields(Colour.hue, Colour.name))

        #expect(shape.fields.names == ["id", "hue", "name"])
    }

    @Test func allAsksForNoFieldsSoTheAPIReturnsEverything() {
        let shape = FieldShape<Swatch, Colour>(fields: .all)

        #expect(shape.fields.names == nil)
        #expect(shape.fields.queryItems.isEmpty)
    }
}

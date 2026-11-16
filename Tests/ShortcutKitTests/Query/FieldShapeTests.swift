import Foundation
import ShortcutKit
import Testing

private enum Colour: String, QueryField, CodingKey {
    case id, name, hue
}

private struct Swatch: FieldsModel {
    static var fields: Fields<Colour> {
        [.hue]
    }

    let id: Int
    let hue: String

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: Colour.self)

        id = try container.decode(Int.self, forKey: .id)
        hue = try container.decode(String.self, forKey: .hue)
    }
}

@Suite struct FieldShapeTests {
    @Test func aShapeFromAModelAsksForTheFieldsTheModelDeclares() {
        let shape = FieldShape<Swatch, Colour>(Swatch.self)

        #expect(shape.fields.names == ["id", "hue"])
    }

    @Test func aShapeFromFieldsAsksForExactlyThoseWithIDFirst() {
        let shape = FieldShape<Swatch, Colour>(fields: [.hue, .name])

        #expect(shape.fields.names == ["id", "name", "hue"])
    }

    @Test func allAsksForNoFieldsSoTheAPIReturnsEverything() {
        let shape = FieldShape<Swatch, Colour>(fields: .all)

        #expect(shape.fields.names == nil)
        #expect(shape.fields.queryItems.isEmpty)
    }
}

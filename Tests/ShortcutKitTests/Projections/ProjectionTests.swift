import Foundation
import Testing
import Transport
import ShortcutKit
import ShortcutKitTesting

/// A projection used only to check the conventions. `id` is required, and everything else is optional.
private struct SampleItem: Projection, Equatable {
    let id: Int
    let name: String?
    let archived: Bool?
    let createdAt: Date?
    let deadline: Presence<String>

    static let fields = ["id", "name", "archived", "created_at", "deadline"]

    enum CodingKeys: String, CodingKey {
        case id, name, archived, deadline
        case createdAt = "created_at"
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        id = try container.decode(Int.self, forKey: .id)
        name = container.lenient(.name)
        archived = container.lenient(.archived)
        createdAt = container.lenient(.createdAt)
        deadline = container.presence(.deadline)
    }
}

@Suite struct ProjectionTests {
    // MARK: - Optional fields

    @Test func aMissingFieldIsNil() throws {
        let item = try decode(#"{"id":1}"#)

        #expect(item.name == nil)
        #expect(item.archived == nil)
        #expect(item.deadline == .absent)
    }

    @Test func aNullFieldIsNilAndPresenceKeepsItApart() throws {
        let item = try decode(#"{"id":1,"name":null,"deadline":null}"#)

        #expect(item.name == nil)
        #expect(item.deadline == .null)
    }

    @Test func aValueIsKept() throws {
        let item = try decode(#"{"id":1,"name":"First","archived":false,"deadline":"2026-11-13"}"#)

        #expect(item.name == "First")
        #expect(item.archived == false)
        #expect(item.deadline == .value("2026-11-13"))
    }

    @Test func anExtraKeyIsIgnored() throws {
        let item = try decode(#"{"id":1,"name":"First","brand_new_field":{"anything":[1,2,3]}}"#)

        #expect(item.name == "First")
    }

    @Test func aFieldOfTheWrongTypeIsNilAndTheOtherFieldsStillDecode() throws {
        let capture = DropCapture()
        let item = try capture.run { try decode(#"{"id":1,"name":42,"archived":"yes","created_at":7,"deadline":5}"#) }

        #expect(item.id == 1)
        #expect(item.name == nil)
        #expect(item.archived == nil)
        #expect(item.createdAt == nil)
        #expect(item.deadline == .absent)
        #expect(capture.drops.count == 4)
    }

    // MARK: - Required fields

    @Test func aMissingOrMistypedRequiredFieldFailsTheItem() {
        #expect(throws: DecodingError.self) { _ = try decode(#"{"name":"No id"}"#) }
        #expect(throws: DecodingError.self) { _ = try decode(#"{"id":"one"}"#) }
    }

    // MARK: - Pages

    @Test func oneUnexpectedValueDoesNotFailTheItemsAroundIt() throws {
        let json = #"[{"id":1,"name":"A"},{"id":2,"name":99},{"id":3,"name":"C"}]"#

        let capture = DropCapture()
        let items = try capture.run { try ResponseDecoder.make().decode([SampleItem].self, from: Data(json.utf8)) }

        #expect(items.map(\.id) == [1, 2, 3])
        #expect(capture.drops == [DroppedField(type: "String", keyPath: "[1].name")])
        #expect(items.map(\.name) == ["A", nil, "C"])
    }

    // MARK: - Dates

    @Test func aDateWithFractionalSecondsDecodes() throws {
        let item = try decode(#"{"id":1,"created_at":"2026-11-13T10:30:00.123Z"}"#)

        #expect(item.createdAt != nil)
        #expect(abs(try #require(item.createdAt).timeIntervalSince1970 - 1_794_565_800.123) < 0.01)
    }

    @Test func aDateWithoutFractionalSecondsDecodes() throws {
        let item = try decode(#"{"id":1,"created_at":"2026-11-13T10:30:00Z"}"#)

        #expect(try #require(item.createdAt).timeIntervalSince1970 == 1_794_565_800)
    }

    @Test func aStringThatIsNotADateIsNil() throws {
        let capture = DropCapture()
        let item = try capture.run { try decode(#"{"id":1,"created_at":"yesterday"}"#) }

        #expect(item.createdAt == nil)
        #expect(capture.drops == [DroppedField(type: "Date", keyPath: "created_at")])
    }

    // MARK: - The fields requested

    @Test func theFieldsQueryItemListsTheProjectionsFields() {
        #expect(SampleItem.fieldsQuery == URLQueryItem(name: "fields", value: "id,name,archived,created_at,deadline"))
    }

    @Test func aRequestSendsExactlyTheFieldsTheProjectionDeclares() async throws {
        struct SampleRequest: APIRequest {
            typealias Response = [SampleItem]
            var method: HTTPMethod { .get }
            var path: String { "/items" }
            var queryItems: [URLQueryItem] { [SampleItem.fieldsQuery] }
        }

        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"[{"id":1}]"#))
        let client = ShortcutClient(
            identity: Identity(token: "token", workspace: "acme"),
            configuration: Configuration(transport: transport)
        )

        let items = try await client.perform(SampleRequest())

        #expect(items.count == 1)
        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/items",
            query: ["fields": SampleItem.fields.joined(separator: ",")]
        )
    }

    private func decode(_ json: String) throws -> SampleItem {
        try ResponseDecoder.make().decode(SampleItem.self, from: Data(json.utf8))
    }
}

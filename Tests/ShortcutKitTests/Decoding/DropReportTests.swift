import Foundation
import ShortcutKit
import Testing

private struct Person: Projection, Equatable {
    let id: Int
    let age: Int?
    let nickname: String?
    let manager: Presence<String>

    static let fields = ["id", "age", "nickname", "manager"]

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        id = try container.decode(Int.self, forKey: .id)
        age = container.lenient(.age)
        nickname = container.lenient(.nickname)
        manager = container.presence(.manager)
    }

    enum CodingKeys: String, CodingKey {
        case id, age, nickname, manager
    }
}

@Suite struct DropReportTests {
    private static let secret = "SECRET-VALUE-9"

    // MARK: - What is reported

    @Test func aWrongTypedOptionalFieldIsReportedWithItsTypeAndKeyPath() throws {
        let capture = DropCapture()

        let person = try capture.run { try decode(#"{"id":1,"age":"\#(Self.secret)"}"#) }

        #expect(person.age == nil)
        #expect(capture.drops == [DroppedField(type: "Int", keyPath: "age")])
    }

    @Test func aWrongTypedPresenceFieldIsReportedToo() throws {
        let capture = DropCapture()

        let person = try capture.run { try decode(#"{"id":1,"manager":12}"#) }

        #expect(person.manager == .absent)
        #expect(capture.drops == [DroppedField(type: "String", keyPath: "manager")])
    }

    @Test func aNestedFieldIsReportedWithItsPath() throws {
        let capture = DropCapture()

        _ = try capture.run {
            try JSONDecoder().decode([Person].self, from: Data(#"[{"id":1},{"id":2,"nickname":5}]"#.utf8))
        }

        #expect(capture.drops == [DroppedField(type: "String", keyPath: "[1].nickname")])
    }

    @Test func aMissingFieldAndANullAreNotReported() throws {
        let capture = DropCapture()

        let person = try capture.run { try decode(#"{"id":1,"nickname":null}"#) }

        #expect(person.age == nil)
        #expect(person.nickname == nil)
        #expect(capture.drops.isEmpty)
        #expect(capture.traps.isEmpty)
    }

    @Test func aCorrectValueIsNotReported() throws {
        let capture = DropCapture()

        _ = try capture.run { try decode(#"{"id":1,"age":30,"nickname":"Ace","manager":"Bo"}"#) }

        #expect(capture.drops.isEmpty)
    }

    @Test func aRequiredFieldOfTheWrongTypeStillFailsAndIsNotAReportedDrop() {
        let capture = DropCapture()

        #expect(throws: DecodingError.self) {
            _ = try capture.run { try decode(#"{"id":"one"}"#) }
        }

        #expect(capture.drops.isEmpty)
    }

    // MARK: - The Debug trap

    @Test func eachDropRunsTheTrapWithAMessageNamingTheTypeAndPathAndNotTheValue() throws {
        let capture = DropCapture()

        _ = try capture.run { try decode(#"{"id":1,"age":"\#(Self.secret)"}"#) }

        let message = try #require(capture.traps.first)
        #expect(capture.traps.count == 1)
        #expect(message.contains("Int"))
        #expect(message.contains("age"))
        #expect(!message.contains(Self.secret))
    }

    @Test func aTestCanReplaceTheTrapSoADropDoesNotCrash() throws {
        let recorded = Box()

        let person = try DropReport.$trap.withValue(
            { recorded.append($0) },
            operation: { try decode(#"{"id":1,"age":"x"}"#) }
        )

        #expect(person.age == nil)
        #expect(recorded.messages.count == 1)
    }

    // MARK: - The client's observer

    @Test func aClientWithAnObserverIsToldOfADroppedField() async throws {
        let events = ObservedEvents()
        let client = makeClient(body: #"{"id":1,"age":"\#(Self.secret)"}"#, observer: events.observer)

        let capture = DropCapture()
        let person = try await capture.runAsync { try await client.perform(PersonRequest()) }

        #expect(person.age == nil)

        let dropped = events.all.compactMap { event -> (String, String)? in
            guard case .fieldDropped(let type, let keyPath) = event else {
                return nil
            }
            return (type, keyPath)
        }

        #expect(dropped.count == 1)
        #expect(dropped.first?.0 == "Int")
        #expect(dropped.first?.1 == "age")
    }

    @Test func noEventOrTrapMessageContainsTheTokenOrTheValue() async throws {
        let events = ObservedEvents()
        let client = makeClient(
            body: #"{"id":1,"age":"\#(Self.secret)"}"#, observer: events.observer, token: "s3cr3t-token")

        let capture = DropCapture()
        _ = try await capture.runAsync { try await client.perform(PersonRequest()) }

        let text = events.all.map { "\($0)" }.joined() + capture.traps.joined()

        #expect(!text.contains(Self.secret))
        #expect(!text.contains("s3cr3t-token"))
    }

    @Test func aCleanResponseSendsNoDropEvent() async throws {
        let events = ObservedEvents()
        let client = makeClient(body: #"{"id":1,"age":30}"#, observer: events.observer)

        _ = try await client.perform(PersonRequest())

        let drops = events.all.filter { if case .fieldDropped = $0 { true } else { false } }
        #expect(drops.isEmpty)
    }

    // MARK: - Helpers

    private struct PersonRequest: APIRequest {
        typealias Response = Person
        var method: HTTPMethod { .get }
        var path: String { "/people/1" }
    }

    private final class Box: @unchecked Sendable {
        private let lock = NSLock()
        private var all: [String] = []

        var messages: [String] {
            lock.withLock { all }
        }

        func append(_ message: String) {
            lock.withLock { all.append(message) }
        }
    }

    private func makeClient(body: String, observer: Observer?, token: String = "token") -> ShortcutClient {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(body))

        return ShortcutClient(
            identity: Identity(token: token, workspace: "acme"),
            configuration: Configuration(transport: transport, observer: observer)
        )
    }

    private func decode(_ json: String) throws -> Person {
        try ResponseDecoder.make().decode(Person.self, from: Data(json.utf8))
    }
}

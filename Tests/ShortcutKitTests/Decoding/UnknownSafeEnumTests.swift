import Foundation
import ShortcutKit
import Testing

/// An enum used only to check the pattern.
private enum Health: UnknownSafeEnum {
    case onTrack
    case atRisk
    case unknown(String)

    init(rawValue: String) {
        switch rawValue {
        case "On Track": self = .onTrack
        case "At Risk": self = .atRisk
        default: self = .unknown(rawValue)
        }
    }

    var rawValue: String {
        switch self {
        case .onTrack: "On Track"
        case .atRisk: "At Risk"
        case .unknown(let value): value
        }
    }
}

@Suite struct UnknownSafeEnumTests {
    @Test func aKnownValueDecodesToItsCaseAndReEncodesUnchanged() throws {
        let decoded = try JSONDecoder().decode(Health.self, from: Data(#""On Track""#.utf8))

        #expect(decoded == .onTrack)
        #expect(try encoded(decoded) == #""On Track""#)
    }

    @Test func anUnrecognisedValueDecodesToUnknownWithTheOriginalStringAndReEncodesToIt() throws {
        let decoded = try JSONDecoder().decode(Health.self, from: Data(#""Paused""#.utf8))

        #expect(decoded == .unknown("Paused"))
        #expect(try encoded(decoded) == #""Paused""#)
    }

    @Test func anUnknownValueInsideAnObjectDoesNotFailTheObject() throws {
        struct Epic: Decodable {
            let name: String
            let health: Health
        }

        let epic = try JSONDecoder().decode(Epic.self, from: Data(#"{"name":"E","health":"Brand New"}"#.utf8))

        #expect(epic.name == "E")
        #expect(epic.health == .unknown("Brand New"))
    }

    @Test func aValueThatIsNotAStringStillFails() {
        #expect(throws: DecodingError.self) {
            _ = try JSONDecoder().decode(Health.self, from: Data("5".utf8))
        }
    }

    @Test func rawValueRoundTripsForEveryCase() {
        for health in [Health.onTrack, .atRisk, .unknown("x")] {
            #expect(Health(rawValue: health.rawValue) == health)
        }
    }

    @Test func theEnumIsHashableAndSendable() {
        #expect(Set([Health.onTrack, .onTrack, .unknown("a"), .unknown("a")]).count == 2)

        let sendable: any Sendable = Health.atRisk
        #expect(sendable is Health)
    }

    private func encoded(_ health: Health) throws -> String {
        String(data: try JSONEncoder().encode(health), encoding: .utf8) ?? ""
    }
}

import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

/// One key result of each type, read and updated, from responses recorded live.
@Suite struct KeyResultValuesTests {
    private let id = KeyResult.ID(UUID(uuidString: "00000000-0000-4000-8000-0000000f0002")!)
    private let path = "/api/v4/acme/key-results/00000000-0000-4000-8000-0000000f0002"

    // MARK: - Read

    @Test func aPercentKeyResultReadsItsValuesAsDecimals() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("key-results/entity-percent", in: .module))

        let keyResult = try await testClient(transport).keyResults(id).get()

        #expect(keyResult.type == .percent)
        #expect(keyResult.progress == 54)
        #expect(measurement(of: keyResult, as: .percent) == [5, Decimal(string: "45.25")!, 80])
    }

    @Test func aNumericKeyResultIsToldApartFromAPercentOneByItsType() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("key-results/entity-numeric", in: .module))

        let keyResult = try await testClient(transport).keyResults(id).get()

        #expect(keyResult.type == .numeric)
        #expect(keyResult.progress == 1)
        #expect(measurement(of: keyResult, as: .numeric) == [10, Decimal(string: "12.34")!, Decimal(string: "250.75")!])
    }

    @Test func aBooleanKeyResultReadsItsValuesAsBooleans() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("key-results/entity-boolean", in: .module))

        let keyResult = try await testClient(transport).keyResults(id).get()

        guard case .boolean(let measurement) = keyResult.measure else {
            Issue.record("Expected a boolean key result, got \(keyResult.measure)")
            return
        }
        #expect(keyResult.type == .boolean)
        #expect(keyResult.progress == 100)
        #expect(measurement.initial.value == false)
        #expect(measurement.current.value == true)
        #expect(measurement.target.value == true)
    }

    // MARK: - Update

    @Test func aNumericKeyResultTakesADecimalOfTwoPlaces() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("key-results/updated-numeric", in: .module))

        let keyResult = try await testClient(transport).keyResults(id).update(
            with: .init(observedValue: .set(.numeric(Decimal(string: "12.34")!))))

        expectRequest(transport.requests.first, json: #"{"observed_value":{"numeric_value":"12.34"}}"#)
        #expect(measurement(of: keyResult, as: .numeric) == [10, Decimal(string: "12.34")!, Decimal(string: "250.75")!])
    }

    @Test func aPercentKeyResultTakesADecimalOfTwoPlaces() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("key-results/updated-percent", in: .module))

        let keyResult = try await testClient(transport).keyResults(id).update(
            with: .init(observedValue: .set(.numeric(Decimal(string: "45.25")!))))

        expectRequest(transport.requests.first, json: #"{"observed_value":{"numeric_value":"45.25"}}"#)
        #expect(measurement(of: keyResult, as: .percent) == [5, Decimal(string: "45.25")!, 80])
    }

    @Test func aBooleanKeyResultTakesABoolean() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("key-results/updated-boolean", in: .module))

        let keyResult = try await testClient(transport).keyResults(id).update(
            with: .init(observedValue: .set(.boolean(true))))

        expectRequest(transport.requests.first, json: #"{"observed_value":{"boolean_value":true}}"#)

        guard case .boolean(let measurement) = keyResult.measure else {
            Issue.record("Expected a boolean key result, got \(keyResult.measure)")
            return
        }
        #expect(measurement.current.value == true)
    }

    @Test func aNegativeNumberIsSentAsItIs() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("key-results/updated-numeric", in: .module))

        _ = try await testClient(transport).keyResults(id).update(
            with: .init(observedValue: .set(.numeric(Decimal(string: "-5.25")!))))

        expectRequest(transport.requests.first, json: #"{"observed_value":{"numeric_value":"-5.25"}}"#)
    }

    @Test func aNumberForABooleanKeyResultMapsToValidation() async throws {
        let transport = MockTransport()
        transport.script(
            .init(), reply: .json(#"{"message":"Invalid numeric value for boolean key result."}"#, status: 422))

        await #expect(
            throws: ShortcutError.validation(
                fields: nil,
                response: .init(
                    method: "PUT", path: path, status: 422,
                    message: "Invalid numeric value for boolean key result."))
        ) {
            _ = try await testClient(transport).keyResults(id).update(with: .init(observedValue: .set(.numeric(1))))
        }
    }

    /// A key result's initial, current and target values, whichever number kind it is.
    private func measurement(of keyResult: KeyResult.Full, as kind: Kind) -> [Decimal]? {
        switch (keyResult.measure, kind) {
        case (.percent(let measurement), .percent), (.numeric(let measurement), .numeric):
            return [measurement.initial.value, measurement.current.value, measurement.target.value]
        default:
            return nil
        }
    }

    private enum Kind {
        case percent
        case numeric
    }
}

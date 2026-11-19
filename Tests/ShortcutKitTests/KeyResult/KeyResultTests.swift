import Foundation
import ShortcutKit
import Testing

@Suite struct KeyResultTests {
    private let decoder = ResponseDecoder.make()

    private let member = #"{"id":"00000000-0000-4000-8000-000000000002","name":"Grace","uri":"https://x.test/m"}"#

    private func value(_ body: String, at date: String = "2026-01-01T09:00:00Z") -> String {
        #"{"created_at":"\#(date)","creator":\#(member),\#(body)}"#
    }

    private func keyResult(type: String, initial: String, current: String, target: String) -> Data {
        Data(
            #"""
            {"id":"00000000-0000-4000-8000-000000000009","name":"Coverage","type":"\#(type)","progress":62,
             "objective":{"id":1,"name":"Ship","app_url":"https://x.test/o","uri":"https://x.test/o"},
             "initial_observed_value":\#(initial),"current_observed_value":\#(current),"current_target_value":\#(target),
             "created_at":"2026-01-01T09:00:00Z","updated_at":"2026-03-01T09:00:00Z","uri":"https://x.test/k"}
            """#.utf8)
    }

    private func numbers(_ initial: String, _ current: String, _ target: String, type: String) -> Data {
        keyResult(
            type: type,
            initial: value(#""numeric_value":"\#(initial)""#),
            current: value(#""numeric_value":"\#(current)""#),
            target: value(#""numeric_value":"\#(target)""#)
        )
    }

    /// Spec: `KeyResult` declares no required fields and nothing nullable; `type` is `percent`, `boolean` or
    /// `numeric`, and a value holds `numeric_value` as a decimal string.
    /// Observed: written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func aPercentKeyResultReadsItsValuesAsDecimals() throws {
        let full = try decoder.decode(KeyResult.Full.self, from: numbers("60", "72.5", "80", type: "percent"))

        #expect(full.type == .percent)
        #expect(full.progress == 62)
        #expect(full.objective.name == "Ship")

        guard case .percent(let measurement) = full.measure else {
            Issue.record("Expected a percent measure, got \(full.measure)")
            return
        }

        #expect(measurement.initial.value == 60)
        #expect(measurement.current.value == Decimal(string: "72.5"))
        #expect(measurement.target.value == 80)
        #expect(measurement.current.creator.name == "Grace")
    }

    @Test func aNumericKeyResultIsToldApartFromAPercentOneByItsType() throws {
        let full = try decoder.decode(KeyResult.Full.self, from: numbers("120", "340", "500", type: "numeric"))

        guard case .numeric(let measurement) = full.measure else {
            Issue.record("Expected a numeric measure, got \(full.measure)")
            return
        }

        #expect(measurement.current.value == 340)
    }

    @Test func aBooleanKeyResultReadsItsValuesAsBooleans() throws {
        let data = keyResult(
            type: "boolean",
            initial: value(#""boolean_value":false"#),
            current: value(#""boolean_value":false"#),
            target: value(#""boolean_value":true"#)
        )
        let full = try decoder.decode(KeyResult.Full.self, from: data)

        guard case .boolean(let measurement) = full.measure else {
            Issue.record("Expected a boolean measure, got \(full.measure)")
            return
        }

        #expect(measurement.current.value == false)
        #expect(measurement.target.value == true)
    }

    @Test func aValueThatDoesNotMatchTheTypeFailsAndNamesTheField() {
        let data = keyResult(
            type: "boolean",
            initial: value(#""boolean_value":false"#),
            current: value(#""numeric_value":"1""#),
            target: value(#""boolean_value":true"#)
        )

        do {
            _ = try decoder.decode(KeyResult.Full.self, from: data)
            Issue.record("Expected the decode to fail")
        } catch DecodingError.keyNotFound(let key, let context) {
            #expect(key.stringValue == "boolean_value")
            #expect(context.codingPath.map(\.stringValue) == ["current_observed_value"])
        } catch {
            Issue.record("Expected a missing key, got \(error)")
        }
    }

    @Test func aNumberThatIsNotADecimalFailsAndNamesTheField() {
        let data = numbers("60", "lots", "80", type: "numeric")

        do {
            _ = try decoder.decode(KeyResult.Full.self, from: data)
            Issue.record("Expected the decode to fail")
        } catch DecodingError.dataCorrupted(let context) {
            #expect(context.codingPath.map(\.stringValue) == ["current_observed_value", "numeric_value"])
        } catch {
            Issue.record("Expected corrupted data, got \(error)")
        }
    }

    @Test func fullAsksForEveryFieldIncludingTheFourThatMakeUpMeasure() {
        #expect(
            KeyResult.Full.fields.names == [
                "id", "name", "type", "progress", "objective", "initial_observed_value", "current_observed_value",
                "current_target_value", "created_at", "updated_at", "uri",
            ])
    }

    @Test func yourOwnModelCanAskForMeasureAndItsRequestNamesTheFieldsItNeeds() throws {
        let progress = try decoder.decode(KeyResultProgress.self, from: numbers("60", "72.5", "80", type: "percent"))

        #expect(progress.name == "Coverage")
        #expect(
            progress.measure
                == .percent(.init(initial: reading(60), current: reading("72.5"), target: reading(80))))
        #expect(
            KeyResultProgress.fields.names == [
                "id", "name", "type", "initial_observed_value", "current_observed_value", "current_target_value",
            ])
    }

    private func reading(_ number: Decimal) -> Reading<Decimal> {
        Reading(
            value: number,
            createdAt: Date(timeIntervalSince1970: 1_767_258_000),
            creator: Member.Slim(
                id: Member.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000002")!),
                name: "Grace",
                uri: URL(string: "https://x.test/m")!
            )
        )
    }

    private func reading(_ text: String) -> Reading<Decimal> {
        reading(Decimal(string: text)!)
    }
}

@Entity(KeyResult.Field.self)
private struct KeyResultProgress {
    let id: KeyResult.ID
    let name: String
    let measure: KeyResult.Measure
}

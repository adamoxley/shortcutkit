import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct SampleTests {
    private let samples: [Sample] = [
        .epicsFirstPage, .epicsNextPage, .epic, .epicStories, .epicComments, .epicHealthUpdates, .epicStates,
        .epicWorkflow,
    ]

    @Test func everySampleIsBundledAsJSONAndSaysWhereItCameFrom() throws {
        for sample in samples {
            _ = try JSONSerialization.jsonObject(with: sample.data)
            #expect(!sample.spec.isEmpty)
            #expect(!sample.observed.isEmpty)
            #expect(!sample.discrepancy.isEmpty)
        }
    }

    @Test func aScriptedSampleAnswersTheRouteItIsScriptedFor() async throws {
        let transport = MockTransport()
        try transport.script(.epics.list, sample: .epicsFirstPage)
        try transport.script(.epics.get(Epic.ID(101)), sample: .epic)
        try transport.script(.epics.stories(of: Epic.ID(101)), sample: .epicStories)
        try transport.script(.epics.comments(of: Epic.ID(101)), sample: .epicComments)
        try transport.script(.epics.healthUpdates(of: Epic.ID(101)), sample: .epicHealthUpdates)
        try transport.script(.epics.workflow, sample: .epicWorkflow)
        try transport.script(.epics.states, sample: .epicStates)
        let client = testClient(transport)

        #expect(try await client.epics.list().items.count == 2)
        #expect(try await client.epics(Epic.ID(101)).get().id.rawValue == 101)
        #expect(!(try await client.epics(Epic.ID(101)).stories.list().items.isEmpty))
        #expect(!(try await client.epics(Epic.ID(101)).comments.list().items.isEmpty))
        #expect(!(try await client.epics(Epic.ID(101)).health.list().items.isEmpty))
        #expect(try await client.epicWorkflow.get().epicStates.total == 3)
        #expect(!(try await client.epicWorkflow.states.list().items.isEmpty))
    }

    @Test func aSampleAnswersAnyWorkspaceButNotAnotherEpic() async throws {
        let transport = MockTransport(onUnscriptedRequest: { _ in })
        try transport.script(.epics.get(Epic.ID(101)), sample: .epic)

        let elsewhere = ShortcutClient(
            identity: Identity(token: "token", workspace: "elsewhere"),
            configuration: Configuration(transport: transport))

        #expect(try await elsewhere.epics(Epic.ID(101)).get().id.rawValue == 101)
        await #expect(throws: (any Error).self) { try await elsewhere.epics(Epic.ID(102)).get() }
    }

    @Test func aDecodedSampleIsTheSampleBodyRead() {
        #expect(Epic.Full.sample.id.rawValue == 101)
        #expect(Epic.Full.samples.map(\.id.rawValue) == [101, 102])
    }
}

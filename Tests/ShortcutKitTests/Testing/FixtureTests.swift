import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct FixtureTests {
    @Test func aFixtureIsLoadedByName() throws {
        let data = try Fixture.data(named: "resource", in: .module)
        let object = try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any])

        #expect(object["id"] as? String == "abc-123")
    }

    @Test func aFixtureInAFolderWithDotsInItsNameIsLoaded() throws {
        let data = try Fixture.data(named: "examples/list.first-page", in: .module)
        let object = try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any])

        #expect((object["entities"] as? [Any])?.count == 2)
    }

    @Test func aMissingFixtureFailsWithItsName() {
        let error = #expect(throws: FixtureError.self) {
            _ = try Fixture.data(named: "examples/does-not-exist", in: .module)
        }

        #expect(error == .missing(name: "examples/does-not-exist"))
        #expect(error?.description.contains("examples/does-not-exist") == true)
        #expect(error?.errorDescription?.contains("examples/does-not-exist") == true)
    }

    @Test func anEmptyNameIsAMissingFixture() {
        #expect(throws: FixtureError.missing(name: "")) {
            _ = try Fixture.data(named: "", in: .module)
        }
    }

    @Test func aFixtureBecomesAScriptedResponseThroughTheMock() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("resource", in: .module))
        let client = ShortcutClient(
            identity: Identity(token: "token", workspace: "acme"),
            configuration: Configuration(transport: transport)
        )

        let resource = try await client.perform(GetResourceRequest())

        #expect(resource.name == "Test Resource")
    }

    @Test func aFixtureReplyCarriesTheStatusAndHeaders() async throws {
        let transport = MockTransport()
        transport.script(
            .init(), reply: try .fixture("resource", in: .module, status: 429, headers: ["Retry-After": "9"]))
        let client = ShortcutClient(
            identity: Identity(token: "token", workspace: "acme"),
            configuration: Configuration(transport: transport)
        )

        do {
            _ = try await client.perform(GetResourceRequest())
            Issue.record("Expected a throw")
        } catch {
            guard case ShortcutError.rateLimited(let limit, let response) = error else {
                Issue.record("Expected rateLimited, saw \(error)")
                return
            }

            #expect(limit.retryAfter == .seconds(9))
            #expect(response.status == 429)
        }
    }

    @Test func aReplyForAMissingFixtureThrowsWhenItIsBuilt() {
        #expect(throws: FixtureError.missing(name: "nope")) {
            _ = try MockTransport.Reply.fixture("nope", in: .module)
        }
    }
}

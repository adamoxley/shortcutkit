import Foundation
import Testing
import ShortcutKit

@Suite struct IdentityTests {
    @Test func theIdentifierIsKeptByCopies() {
        let identity = Identity(token: "token", workspace: "acme")
        let copy = identity

        #expect(copy.id == identity.id)
        #expect(copy.workspace == "acme")
    }

    @Test func twoIdentitiesForTheSameTokenAndWorkspaceHaveDifferentIdentifiers() {
        let first = Identity(token: "token", workspace: "acme")
        let second = Identity(token: "token", workspace: "acme")

        #expect(first.id != second.id)
        #expect(first.id.workspace == second.id.workspace)
    }

    @Test func theIdentifierIsNotDerivedFromTheToken() {
        let first = Identity(token: "token-one", workspace: "acme")
        let second = Identity(token: "token-two", workspace: "acme")

        #expect(first.id.session != second.id.session)
        #expect(!"\(first.id)".contains("token-one"))
    }
}

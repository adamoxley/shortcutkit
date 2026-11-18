import Testing

/// The scan must fail when a fixture holds something it should not, so each type is planted in a sample and checked.
@Suite struct FixtureScannerTests {
    @Test func aSafeFixtureHasNoFindings() {
        let json = """
            {
              "id": "00000000-0000-4000-8000-000000000001",
              "name": "First",
              "owner": { "email_address": "ada@example.test" },
              "app_url": "https://app.shortcut.com/acme/story/1",
              "next_page_url": "https://api.app.shortcut.com/api/v4/acme/items?cursor=abc",
              "workspace": { "slug": "acme" }
            }
            """

        #expect(FixtureScanner.findings(in: json).isEmpty)
    }

    @Test func aRootEndpointURLWithNoWorkspaceIsSafe() {
        #expect(FixtureScanner.findings(in: #"{"url": "https://api.app.shortcut.com/api/v4/whoami"}"#).isEmpty)
    }

    @Test func aTokenShapedUUIDIsFound() {
        let findings = FixtureScanner.findings(in: #"{"id": "3f2b8c1e-9d4a-4b6f-8a1c-5e7d2f0a9b34"}"#)

        #expect(findings.count == 1)
        #expect(findings.first?.contains("UUID or token") == true)
    }

    @Test func aFindingNeverRepeatsTheWholeSecret() {
        let token = "3f2b8c1e-9d4a-4b6f-8a1c-5e7d2f0a9b34"
        let findings = FixtureScanner.findings(in: "{\"id\": \"\(token)\"}")

        #expect(findings.allSatisfy { !$0.contains(token) })
    }

    @Test func aBearerCredentialIsFound() {
        #expect(FixtureScanner.findings(in: #"{"header": "Bearer abc.def-123"}"#).count == 1)
    }

    @Test func aValueUnderASecretLookingKeyIsFound() {
        #expect(FixtureScanner.findings(in: #"{"api_token": "hunter2"}"#).count == 1)
        #expect(FixtureScanner.findings(in: #"{"Token": "hunter2"}"#).count == 1)
        #expect(FixtureScanner.findings(in: #"{"token": ""}"#).isEmpty)
    }

    @Test func anEmailAddressOutsideTheReservedDomainsIsFound() {
        let findings = FixtureScanner.findings(in: #"{"email_address": "real.person@company.io"}"#)

        #expect(findings == ["an email address at company.io"])
    }

    @Test func aRealWorkspaceSlugIsFoundWhereverItAppears() {
        let json = """
            {
              "app_url": "https://app.shortcut.com/realco/story/1",
              "next": "https://api.app.shortcut.com/api/v4/realco/items",
              "workspace": { "slug": "realco" }
            }
            """

        let findings = FixtureScanner.findings(in: json)

        #expect(findings.count == 3)
        #expect(findings.allSatisfy { $0.contains("realco") })
    }
}

import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct RequestAssertionTests {
    private static let token = "s3cr3t-token"

    // MARK: - Matching

    @Test func aRequestThatMatchesEverythingHasNoMismatches() {
        let request = makeRequest()

        let mismatches = find(
            request,
            method: "PATCH",
            path: "/api/v4/acme/epics/12",
            query: ["fields": "id,name"],
            headers: ["Content-Type": "application/json"],
            json: #"{"name":"New","archived":false}"#
        )

        #expect(mismatches.isEmpty, "\(mismatches)")
    }

    @Test func onlyThePartsGivenAreChecked() {
        #expect(find(makeRequest()).isEmpty)
        #expect(find(makeRequest(), method: "PATCH").isEmpty)
    }

    @Test func headerNamesAreComparedIgnoringCaseAndOtherHeadersAreIgnored() {
        #expect(find(makeRequest(), headers: ["content-type": "application/json"]).isEmpty)
    }

    @Test func theJSONBodyIsComparedIgnoringKeyOrderAndWhitespace() {
        let spaced = #"{ "archived" : false,   "name" : "New" }"#

        #expect(find(makeRequest(), json: spaced).isEmpty)
    }

    // MARK: - Mismatches say expected and actual

    @Test func eachDifferenceIsReportedWithWhatWasExpectedAndWhatWasSent() {
        let mismatches = find(
            makeRequest(),
            method: "POST",
            path: "/api/v4/acme/epics/13",
            query: ["fields": "id"],
            headers: ["Content-Type": "text/plain"],
            json: #"{"name":"Other"}"#
        )

        #expect(mismatches.contains("method: expected POST, got PATCH"))
        #expect(mismatches.contains("path: expected /api/v4/acme/epics/13, got /api/v4/acme/epics/12"))
        #expect(mismatches.contains("query: expected fields=id, got fields=id,name"))
        #expect(mismatches.contains("header Content-Type: expected text/plain, got application/json"))
        #expect(mismatches.contains(#"body: expected {"name":"Other"}, got {"archived":false,"name":"New"}"#))
    }

    @Test func aMissingHeaderAndAMissingBodyAreReported() {
        var request = URLRequest(url: URL(string: "https://example.test/path")!)
        request.httpMethod = "GET"

        let mismatches = find(request, headers: ["X-Custom": "yes"], json: "{}")

        #expect(mismatches.contains("header X-Custom: expected yes, got none"))
        #expect(mismatches.contains("body: expected {}, but the request had no body"))
    }

    @Test func extraQueryItemsAreAMismatch() {
        let mismatches = find(makeRequest(), query: [:])

        #expect(mismatches == ["query: expected no query, got fields=id,name"])
    }

    @Test func noCapturedRequestIsAMismatch() {
        #expect(find(nil, method: "GET") == ["no request was captured"])
    }

    @Test func aBodyThatIsNotJSONIsReported() {
        var request = makeRequest()
        request.httpBody = Data("plain text".utf8)

        let mismatches = find(request, json: #"{"a":1}"#)

        #expect(mismatches == [#"body: expected JSON {"a":1}, but the body is not JSON"#])
    }

    // MARK: - Credentials

    @Test func aCredentialIsNeverInAMessage() {
        var request = makeRequest()
        request.setValue("Bearer \(Self.token)", forHTTPHeaderField: "Authorization")

        let matching = find(request, headers: ["Authorization": "Bearer \(Self.token)"])
        let wrong = find(request, headers: ["Authorization": "Bearer other-token"])
        let missing = find(makeRequest(), headers: ["Authorization": "Bearer \(Self.token)"])

        #expect(matching.isEmpty)
        #expect(wrong == ["header Authorization: expected [redacted], got [redacted]"])
        #expect(missing == ["header Authorization: expected [redacted], got none"])

        for message in wrong + missing {
            #expect(!message.contains(Self.token))
            #expect(!message.contains("other-token"))
        }
    }

    // MARK: - The public assertion

    @Test func aMismatchIsReportedAgainstTheCallersLocation() {
        var reported: [(message: String, line: Int)] = []
        let location = #_sourceLocation

        expectRequest(makeRequest(), method: "POST", sourceLocation: location) { message, location in
            reported.append((message, location.line))
        }

        #expect(reported.count == 1)
        #expect(reported.first?.message.contains("POST") == true)
        #expect(reported.first?.line == location.line)
    }

    @Test func aMatchDoesNotFailTheTest() {
        expectRequest(makeRequest(), method: "PATCH", path: "/api/v4/acme/epics/12")
    }

    @Test func aRequestAnSDKClientSentCanBeChecked() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .empty(status: 204))
        let client = ShortcutClient(
            identity: Identity(token: Self.token, workspace: "acme"),
            configuration: Configuration(transport: transport)
        )

        try await client.perform(PostResourceRequest(body: .data(Data(#"{"name":"x"}"#.utf8))))

        expectRequest(
            transport.requests.first,
            method: "POST",
            path: "/api/v4/acme/resource",
            headers: ["Authorization": "Bearer \(Self.token)", "Content-Type": "application/json"],
            json: #"{"name":"x"}"#
        )
    }

    // MARK: - Helpers

    private func makeRequest() -> URLRequest {
        var request = URLRequest(url: URL(string: "https://api.app.shortcut.com/api/v4/acme/epics/12?fields=id,name")!)
        request.httpMethod = "PATCH"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.httpBody = Data(#"{"name":"New","archived":false}"#.utf8)
        return request
    }

    private func find(
        _ request: URLRequest?,
        method: String? = nil,
        path: String? = nil,
        query: [String: String]? = nil,
        headers: [String: String] = [:],
        json: String? = nil
    ) -> [String] {
        RequestMismatches.find(in: request, method: method, path: path, query: query, headers: headers, json: json)
    }
}

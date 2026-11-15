import Foundation
import Testing

/// Every recorded fixture in the repository must be safe to commit.
@Suite struct FixtureSecretsTests {
    @Test func everyFixtureIsSafeToCommit() throws {
        let files = try FixtureScanner.fixtureFiles()
        var problems: [String] = []

        for file in files {
            let text = try String(contentsOf: file, encoding: .utf8)

            for finding in FixtureScanner.findings(in: text) {
                problems.append("\(file.lastPathComponent): \(finding)")
            }
        }

        #expect(!files.isEmpty, "No fixtures were found to scan")
        #expect(problems.isEmpty, "\(problems)")
    }
}

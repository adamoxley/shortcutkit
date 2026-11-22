import Foundation
import ShortcutKitTesting

extension MockTransport.Reply {
    /// A response whose body is the fixture called `name`.
    ///
    /// - Parameters:
    ///   - name: The fixture's path under `Fixtures`, without `.json`.
    ///   - bundle: The bundle that holds the fixtures, which for a test target is `Bundle.module`.
    ///   - status: The HTTP status to answer with. Defaults to 200.
    ///   - headers: Headers to answer with.
    /// - Throws: `FixtureError` naming the fixture, if it is missing or cannot be read.
    static func fixture(
        _ name: String,
        in bundle: Bundle,
        status: Int = 200,
        headers: [String: String] = [:]
    ) throws -> MockTransport.Reply {
        .response(status: status, headers: headers, body: try Fixture.data(named: name, in: bundle))
    }
}

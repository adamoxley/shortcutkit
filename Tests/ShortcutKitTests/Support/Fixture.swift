import Foundation
import ShortcutKitTesting

/// Loads recorded responses that are bundled with a test target as JSON files.
///
/// A fixture is one file, `Fixtures/<name>.json`, holding exactly one recorded response body. A name may include
/// folders, as in `epics/list.first-page`. Declare the folder in the test target with `.copy("Fixtures")`, so the
/// files are bundled unchanged, then load by name:
///
/// ```swift
/// let body = try Fixture.data(named: "epics/list.first-page", in: .module)
/// ```
enum Fixture {
    /// The contents of the fixture called `name`.
    ///
    /// - Parameters:
    ///   - name: The path under `Fixtures`, without the `.json` extension.
    ///   - bundle: The bundle that holds the fixtures, which for a test target is `Bundle.module`.
    /// - Throws: `FixtureError` naming the fixture, if it is missing or cannot be read.
    static func data(named name: String, in bundle: Bundle) throws -> Data {
        let parts = name.split(separator: "/").map(String.init)

        guard let file = parts.last else {
            throw FixtureError.missing(name: name)
        }

        let folder = (["Fixtures"] + parts.dropLast()).joined(separator: "/")

        guard let url = bundle.url(forResource: file, withExtension: "json", subdirectory: folder) else {
            // A sample ShortcutKitTesting ships is kept there once, and not copied into the tests.
            if let data = try? Sample.data(named: name) {
                return data
            }
            throw FixtureError.missing(name: name)
        }

        do {
            return try Data(contentsOf: url)
        } catch {
            throw FixtureError.unreadable(name: name)
        }
    }
}

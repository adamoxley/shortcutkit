import Foundation

/// Why a fixture could not be loaded. The message always names the fixture.
public enum FixtureError: Error, Equatable, CustomStringConvertible, LocalizedError {
    /// No `Fixtures/<name>.json` file is in the bundle.
    case missing(name: String)

    /// The file exists but could not be read.
    case unreadable(name: String)

    public var description: String {
        switch self {
        case .missing(let name):
            "Fixture \"\(name)\" was not found. Looked for Fixtures/\(name).json in the test bundle."
        case .unreadable(let name):
            "Fixture \"\(name)\" was found but could not be read."
        }
    }

    public var errorDescription: String? {
        description
    }
}

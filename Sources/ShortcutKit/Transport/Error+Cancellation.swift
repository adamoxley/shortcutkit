import Foundation

extension Error {
    /// Whether this error is a request or task being cancelled rather than failing. Callers usually leave their
    /// state as it was.
    package var isCancellation: Bool {
        self is CancellationError || (self as? URLError)?.code == .cancelled
    }
}

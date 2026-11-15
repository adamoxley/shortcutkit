import Foundation

package extension Error {
    /// Whether this error is a request or task being cancelled rather than failing. Callers usually leave their
    /// state as it was.
    var isCancellation: Bool {
        self is CancellationError || (self as? URLError)?.code == .cancelled
    }
}

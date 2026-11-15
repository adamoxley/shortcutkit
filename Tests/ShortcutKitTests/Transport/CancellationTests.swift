import Foundation
import Testing
import Transport

@Suite struct CancellationTests {
    @Test func aCancellationErrorIsACancellation() {
        #expect(CancellationError().isCancellation)
    }

    @Test func aCancelledURLErrorIsACancellation() {
        #expect(URLError(.cancelled).isCancellation)
    }

    @Test func otherURLErrorsAreNotCancellations() {
        #expect(!URLError(.notConnectedToInternet).isCancellation)
    }

    @Test func otherErrorsAreNotCancellations() {
        #expect(!HTTPClientError.unauthorized.isCancellation)
    }
}

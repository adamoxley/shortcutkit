import Foundation

/// One value of a key result, with who recorded it and when.
public struct Reading<Value: Hashable & Sendable>: Hashable, Sendable {
    /// The value.
    public let value: Value

    /// When the value was recorded.
    public let createdAt: Date

    /// The member who recorded it.
    public let creator: Member.Slim

    public init(value: Value, createdAt: Date, creator: Member.Slim) {
        self.value = value
        self.createdAt = createdAt
        self.creator = creator
    }
}

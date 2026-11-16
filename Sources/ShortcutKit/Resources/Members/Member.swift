import Foundation

/// A person in a workspace. Its projections nest here, and `Member.ID` identifies one.
public enum Member {
    /// The identifier of a member. The API's member ids are UUIDs.
    public typealias ID = Identifier<Member, UUID>

    /// A member's role in the workspace.
    ///
    /// The V4 spec does not list the values, so the cases below are the roles Shortcut has long used and are not
    /// confirmed against a response. Any other value decodes to ``unknown(_:)`` and encodes back unchanged.
    public enum Role: UnknownSafeEnum {
        case owner
        case admin
        case member
        case observer
        case unknown(String)

        public init(rawValue: String) {
            switch rawValue {
            case "owner": self = .owner
            case "admin": self = .admin
            case "member": self = .member
            case "observer": self = .observer
            default: self = .unknown(rawValue)
            }
        }

        public var rawValue: String {
            switch self {
            case .owner: "owner"
            case .admin: "admin"
            case .member: "member"
            case .observer: "observer"
            case .unknown(let value): value
            }
        }
    }

    /// The minimal member that other resources embed, such as an epic's owners.
    ///
    /// The V4 spec marks `name` required on this shape, but it is read leniently, so one unexpected value cannot fail
    /// the epic or the page it arrives in. The field set is proposed and may change.
    public struct Reference: Decodable, Sendable, Hashable {
        /// The member's identifier.
        public let id: Member.ID

        /// The member's name.
        public let name: String?

        private enum CodingKeys: String, CodingKey {
            case id, name
        }

        public init(id: Member.ID, name: String?) {
            self.id = id
            self.name = name
        }

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)

            id = try container.decode(Member.ID.self, forKey: .id)
            name = container.lenient(.name)
        }
    }

    /// A member with the fields that identify and describe them.
    ///
    /// The V4 `Member` schema declares no required fields, so everything but `id` is optional. `email_address` can be
    /// null. The field set is proposed and may change.
    public struct Summary: Projection, Equatable {
        /// The member's identifier.
        public let id: Member.ID

        /// The member's name.
        public let name: String?

        /// The name used to mention the member, without the `@`.
        public let mentionName: String?

        /// The member's email address, or `nil` when there is none or the API did not send it.
        public let emailAddress: String?

        /// The member's role in the workspace.
        public let role: Role?

        /// Whether the member's account is disabled.
        public let isDisabled: Bool?

        public static let fields = ["id", "name", "mention_name", "email_address", "role", "disabled"]

        private enum CodingKeys: String, CodingKey {
            case id, name, role
            case mentionName = "mention_name"
            case emailAddress = "email_address"
            case isDisabled = "disabled"
        }

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)

            id = try container.decode(Member.ID.self, forKey: .id)
            name = container.lenient(.name)
            mentionName = container.lenient(.mentionName)
            emailAddress = container.lenient(.emailAddress)
            role = container.lenient(.role)
            isDisabled = container.lenient(.isDisabled)
        }
    }
}

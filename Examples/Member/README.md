# Members examples

How to use ShortcutKit's member operations, and how to choose what comes back. Each file is one task, written as it
would be in your own code, so they assume you have already added ShortcutKit to your package or project as a dependency
and imported it.

| File | Shows | v4 endpoint |
|---|---|---|
| `WhoAmI.swift` | Asking who the token belongs to, and telling a rejected token from a forbidden one | [Get Whoami](https://developer.shortcut.com/api/rest/v4#Get-Whoami) |
| `ListMembers.swift` | Walking every member with `for try await`, sorting, including disabled members, and paging by hand | [List Members](https://developer.shortcut.com/api/rest/v4#List-Members) |
| `GetAMember.swift` | Getting one member with `client.members(id)`, reading its fields, and getting an id from an epic | [Get Member](https://developer.shortcut.com/api/rest/v4#Get-Member) |
| `YourOwnMemberModel.swift` | Defining your own model that declares its fields, naming its properties yourself with `@Key`, and passing its type to `list`, `all` and `get` | [List Members](https://developer.shortcut.com/api/rest/v4#List-Members), [Get Member](https://developer.shortcut.com/api/rest/v4#Get-Member) |
| `FindAgents.swift` | Telling the workspace's agents from its people with a model of your own, and whether each agent can be assigned or mentioned | [List Members](https://developer.shortcut.com/api/rest/v4#List-Members) |
| `MemberStories.swift` | Listing every story a member owns, newest first | [List Member Stories](https://developer.shortcut.com/api/rest/v4#List-Member-Stories) |
| `MentionedMembers.swift` | Listing every member mentioned in a story, and naming a comment to list its mentions | [List Story Mentioned Members](https://developer.shortcut.com/api/rest/v4#List-Story-Mentioned-Members) |
| `UpdateAMember.swift` | Changing a member's role, and disabling or enabling them | [Update Member](https://developer.shortcut.com/api/rest/v4#Update-Member) |
| `BulkMembers.swift` | Updating the role of up to 100 members, or disabling them, in one call | [Bulk Update Members](https://developer.shortcut.com/api/rest/v4#Bulk-Update-Members) |

The collection operations are called on `client.members`, and an operation on one member is called on
`client.members(id)`.

What an operation returns depends on the shape you pass:

| You pass | You get | v4 reference |
|---|---|---|
| nothing, or `.full` | `Member.Full`: every field available | [Member](https://developer.shortcut.com/api/rest/v4#Member) |
| `MyModel.self` | Your own `FieldsModel` | [Field Filtering](https://developer.shortcut.com/api/rest/v4#Field-Filtering) |

Nothing here changes anything unless you call an update function.

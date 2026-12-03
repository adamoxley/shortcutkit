# Story examples

How to use ShortcutKit's story operations. Each file is one task, written as it would be in your own code, so they
assume you have already added ShortcutKit to your package or project as a dependency and imported it.

| File | Shows |
|---|---|
| `SearchStories.swift` | Describing a search with typed filters, running it a page at a time or all at once, and combining searches |
| `ListStories.swift` | Walking every story with `for try await`, choosing a shape, order and ids, and paging by hand |
| `GetAStory.swift` | Getting one story with `client.stories(id)` in each shape, and handling one that doesn't exist |
| `CreateAStory.swift` | Creating a story from one typed value: the required fields, then a checklist, links and a position, and creating a sub-task of a story |
| `UpdateAStory.swift` | Changing, clearing, moving and adding to fields in one typed update |
| `DeleteAStory.swift` | Deleting an archived story, and forcing the deletion of one that isn't |
| `StoryComments.swift` | Posting a comment or a reply, walking and paging comments and replies, getting, editing and deleting one |
| `StoryExternalLinks.swift` | Reading every external link on a story |
| `StoryCustomFieldValues.swift` | Reading every custom field value on a story |
| `StoryIterations.swift` | Reading every iteration a story has been in |
| `StorySubtasks.swift` | Reading every sub-task of a story |
| `StoryChecklistItems.swift` | Adding, walking, paging, ticking off, moving and deleting a story's checklist items |
| `StoryHistory.swift` | Walking and paging a story's changes, keeping only some attributes, and asking for many stories' history in one request |
| `CommentReactions.swift` | Reacting to a comment, listing who reacted, and removing a reaction |
| `StoryMembers.swift` | Listing every follower and owner of a story |
| `YourOwnCommentModel.swift` | Defining your own model for a story's comments, and passing its type to `all` |
| `YourOwnStoryModel.swift` | Defining your own model that declares its fields, naming its properties yourself with `@Key`, and passing its type to `get`, `create` and `update` |
| `BulkStories.swift` | Creating, updating and deleting up to 100 stories in one call |
| `BulkStoryComments.swift` | Posting, editing and deleting up to 100 comments of a story in one call |
| `BulkChecklistItems.swift` | Adding, changing and deleting up to 100 checklist items of a story in one call |

Nothing here changes anything unless you call a create, update or delete function.

The collection operations (`list`, `all`, `create`) are called on `client.stories`, and an operation on one story is called on `client.stories(id)`.

What an operation returns depends on the shape you pass:

| You pass | You get |
|---|---|
| nothing, or `.full` | `Story.Full`: every field, optional only where the API allows null |
| `MyModel.self` | your own model that conforms to `FieldsModel` |

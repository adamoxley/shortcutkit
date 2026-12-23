import Foundation

extension Stories.ByID {
    /// The operations on one story's sub-tasks.
    ///
    /// ```swift
    /// let subtask = try await client.stories(parent).subtasks.create(
    ///     .init(name: "Write the tests", workflowStateID: state))
    /// for try await subtask in client.stories(parent).subtasks.all() {
    ///     print(subtask.name)
    /// }
    /// ```
    public var subtasks: Subtasks {
        Subtasks(client: client, parent: id)
    }

    /// The operations on one story's sub-tasks, from ``Stories/ByID/subtasks``.
    ///
    /// A sub-task is a story with a parent, and it is read as a ``Story/Full`` like any other. Reading one shows its
    /// parent in ``Story/Full/parentStory``, and reading the parent lists them in ``Story/Full/subTaskStories``.
    ///
    /// The API has two rules, which it answers with HTTP 422 (``ShortcutError/validation(fields:response:)``):
    /// - A sub-task can't be a parent. The story in `client.stories(parent)` can't itself be a sub-task.
    /// - A story that has sub-tasks can't become one.
    ///
    /// The workspace needs the sub-task feature turned on. The SDK can't tell from a story's id whether it is a
    /// sub-task, so the API is what checks these.
    public struct Subtasks: Sendable {
        let client: ShortcutClient
        let parent: Story.ID

        /// Creates a sub-task of the story and returns it as a ``Story/Full``. See ``create(_:_:)``.
        public func create(_ story: Story.Create) async throws -> Story.Full {
            try await create(story, .full)
        }

        /// Creates a sub-task of the story and returns it as it is afterwards.
        ///
        /// The sub-task takes the same fields as any story, and the parent is the story in the path. A name,
        /// description or external id outside the limits the API states throws
        /// ``ShortcutError/validation(fields:response:)``, naming each field, before anything is sent.
        ///
        /// - Parameters:
        ///   - story: The sub-task to create.
        ///   - shape: What to return.
        /// - Throws: ``ShortcutError/validation(fields:response:)`` when the parent is itself a sub-task, or the
        ///   workspace has no sub-task feature, and ``ShortcutError/notFound(_:)`` when there is no such parent.
        public func create<Model>(
            _ story: Story.Create,
            _ shape: Story.Shape<Model>
        ) async throws -> Model where Model.ID == Story.ID {
            let violations = story.violations()

            guard violations.isEmpty else {
                throw ShortcutError.validation(fields: violations, response: nil)
            }

            return try await client.perform(
                CreateStoryRequest<Model>(story: story, fields: shape.fields, parent: parent)
            ).entity
        }

        /// Creates a sub-task of the story and returns it as a model that declares its own fields.
        public func create<Model: FieldsModel>(
            _ story: Story.Create,
            _ model: Model.Type
        ) async throws -> Model where Model.Field == Story.Field, Model.ID == Story.ID {
            try await create(story, FieldShape<Model, Story.Field>(model))
        }
    }
}

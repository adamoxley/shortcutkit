import Foundation

extension Doc {
    /// The mutations to make to a doc. Every field starts as ``Mutation/unchanged``, so only the fields you set are
    /// sent.
    ///
    /// This covers every field the V4 update accepts, and no other. New content replaces the existing content.
    ///
    /// A title can be changed but not cleared: the API answers 400 to a null title, because nothing in Shortcut can set
    /// a title back to null once it has one. The Shortcut API team confirmed this is intended.
    @UpdateFields
    public struct Update: Sendable {
        /// The doc's new content, in the format of ``contentFormat``. It replaces the existing content.
        public var content: Mutation<String>

        /// The format of ``content``. The API treats it as Markdown when it is left unchanged.
        public var contentFormat: Mutation<Doc.ContentFormat>

        /// The doc's title, 1 to 256 characters.
        public var title: Mutation<String>

        /// The fields whose value is outside the API's limits, so the update is rejected before it is sent.
        func violations() -> [ShortcutError.Field] {
            if case .set(let title) = title, !(1...256).contains(title.unicodeScalars.count) {
                return [.init(name: "title", reason: "must be 1 to 256 characters")]
            }

            return []
        }
    }
}

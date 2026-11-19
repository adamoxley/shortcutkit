import Foundation

extension Story {
    /// One condition of a story search. Each typed filter renders to its search operator in this one place, so you
    /// never write an operator yourself. The operators are the ones in Shortcut's
    /// [search operators](https://help.shortcut.com/hc/en-us/articles/360000046646-Search-Operators) article.
    public enum Filter: Sendable, Hashable {
        /// Stories owned by the member with this mention name, written without the `@`: `owner:adam`.
        ///
        /// A mention name that is empty or has whitespace in it makes the search throw
        /// ``ShortcutError/validation(fields:response:)`` before anything is sent.
        case owner(String)

        /// Stories that have or have not been started: `is:started` or `is:unstarted`.
        case progress(Progress)

        /// Stories completed in a range of days: `completed:2026-01-01..*`.
        ///
        /// The day has no time zone, and this SDK has not checked how the API reads it. That is whether the day is in
        /// UTC or in the workspace's time zone, whether the bounds are inclusive, or whether an open end works.
        case completed(CalendarDayRange)

        /// An operator the SDK does not model, added to the query as written, such as `label:"in review"`.
        ///
        /// This is an escape hatch. The SDK does not read the text, cannot promise what it does, and does not support
        /// it: a typo or an operator the API changes simply finds different stories. An empty one makes the search
        /// throw ``ShortcutError/validation(fields:response:)`` before anything is sent.
        case raw(String)

        /// Whether a story has been started.
        public enum Progress: String, Sendable, Hashable {
            /// `is:started`.
            case started

            /// `is:unstarted`.
            case unstarted
        }

        /// The operator text, as it joins the query.
        var text: String {
            switch self {
            case .owner(let mention): "owner:\(mention)"
            case .progress(let progress): "is:\(progress.rawValue)"
            case .completed(let range): "completed:\(range.text)"
            case .raw(let text): text
            }
        }

        func violations(at index: Int) -> [ShortcutError.Field] {
            let name = "query[\(index)]"

            switch self {
            case .owner(let mention):
                guard mention.isEmpty || mention.contains(where: \.isWhitespace) else {
                    return []
                }

                return [.init(name: name, reason: "an owner's mention name must not be empty or contain whitespace")]

            case .raw(let text):
                return text.isEmpty ? [.init(name: name, reason: "a raw filter must not be empty")] : []

            case .progress, .completed:
                return []
            }
        }
    }
}

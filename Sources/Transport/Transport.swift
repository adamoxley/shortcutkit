// The HTTP layer under ShortcutKit. It builds a URL request from an `APIRequest`, sends it through an
// `HTTPSessioning`, and throws `HTTPFailure` (status, body and headers) for any response that is not a success. It
// knows nothing about Shortcut's API or its errors: `ShortcutClient` turns a failure into a `ShortcutError`.
//
// The client takes its token, base URL and path prefix as plain values, because a client is bound to one identity for
// its whole life. Every declaration is `package`, so nothing in this target is visible to a consumer of the package.

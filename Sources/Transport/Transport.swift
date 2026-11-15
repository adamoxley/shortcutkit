// The HTTP code the SDK needs, copied from NetworkKit (its sources last changed in commit b5734e3).
// Declarations that were `public` there are `package` here, so nothing in this target is visible to a
// consumer of the package. NetworkKit itself is not modified.
//
// Reshaped since the copy: the client takes plain values in place of the token, base URL and path-prefix
// closures, and a response that is not a success throws `HTTPFailure` with its status, body and headers. There
// is no unauthorised hook, because the SDK takes no action on an error.

import HTTPTypes

package enum HTTPMethod: Sendable {
    case get
    case post(HTTPBody?)
    case put(HTTPBody?)
    case patch(HTTPBody?)
    case delete(HTTPBody?)

    var requestMethod: HTTPRequest.Method {
        switch self {
        case .get:    .get
        case .post:   .post
        case .put:    .put
        case .patch:  .patch
        case .delete: .delete
        }
    }

    var body: HTTPBody? {
        switch self {
        case .get:
            nil
        case .post(let body),
             .put(let body),
             .patch(let body),
             .delete(let body):
            body
        }
    }
}

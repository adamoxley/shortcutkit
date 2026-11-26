import Foundation
import Testing

/// A `multipart/form-data` request body taken apart, so a test can read each part.
struct MultipartBody {
    struct Part {
        let name: String
        let filename: String?
        let contentType: String?
        let data: Data

        var text: String { (String(bytes: data, encoding: .utf8) ?? "") }
    }

    let boundary: String
    let parts: [Part]

    struct Malformed: Error {}

    /// The parts of a body given its `Content-Type` and bytes.
    init(contentType header: String, body: Data) throws {
        let prefix = "multipart/form-data; boundary="

        guard header.hasPrefix(prefix) else { throw Malformed() }

        boundary = String(header.dropFirst(prefix.count))
        parts = try Self.split(body, boundary: boundary)
    }

    init(_ request: URLRequest) throws {
        let header = try #require(request.value(forHTTPHeaderField: "Content-Type"))
        let prefix = "multipart/form-data; boundary="

        guard header.hasPrefix(prefix), let body = request.httpBody else { throw Malformed() }

        boundary = String(header.dropFirst(prefix.count))
        parts = try Self.split(body, boundary: boundary)
    }

    private static func split(_ body: Data, boundary: String) throws -> [Part] {
        let delimiter = Data("--\(boundary)".utf8)
        let crlf = Data("\r\n".utf8)
        let blank = Data("\r\n\r\n".utf8)
        var parts: [Part] = []
        var cursor = body.startIndex

        while let start = body.range(of: delimiter, in: cursor..<body.endIndex) {
            let afterDelimiter = start.upperBound

            if body[afterDelimiter...].starts(with: Data("--".utf8)) { break }

            guard body[afterDelimiter...].starts(with: crlf) else { throw Malformed() }

            let headerStart = afterDelimiter + crlf.count
            guard let headerEnd = body.range(of: blank, in: headerStart..<body.endIndex) else { throw Malformed() }

            let headers = (String(bytes: body[headerStart..<headerEnd.lowerBound], encoding: .utf8) ?? "")
                .components(separatedBy: "\r\n")
            let dataStart = headerEnd.upperBound
            guard let next = body.range(of: Data("\r\n--\(boundary)".utf8), in: dataStart..<body.endIndex) else {
                throw Malformed()
            }

            let disposition = headers.first { $0.hasPrefix("Content-Disposition:") } ?? ""
            let contentType = headers.first { $0.hasPrefix("Content-Type:") }.map {
                String($0.dropFirst("Content-Type: ".count))
            }

            parts.append(
                Part(
                    name: quoted("name", in: disposition) ?? "",
                    filename: quoted("filename", in: disposition),
                    contentType: contentType,
                    data: body[dataStart..<next.lowerBound]))
            cursor = next.lowerBound + crlf.count
        }

        return parts
    }

    private static func quoted(_ key: String, in header: String) -> String? {
        guard let range = header.range(of: "; \(key)=\"") ?? header.range(of: " \(key)=\"") else { return nil }

        let rest = header[range.upperBound...]

        return rest.firstIndex(of: "\"").map { String(rest[..<$0]) }
    }
}

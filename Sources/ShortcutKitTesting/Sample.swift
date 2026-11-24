import Foundation

/// A ready response body for ``MockTransport``, so a test does not write its own JSON.
///
/// A sample is shaped as the V4 API answers, with the workspace `acme` and invented people and ids. Each one says what
/// the spec promises, where its body came from and how it differs from the spec, so a test knows how far to trust it.
/// Script one with ``MockTransport/script(_:sample:status:headers:times:)``, or take its decoded value, such as
/// ``Epic/Full/sample``.
///
/// ```swift
/// let transport = MockTransport()
/// transport.script(.epics.list, sample: .epicsFirstPage)
/// ```
public struct Sample: Sendable {
    /// The sample's file, under `Samples`, without `.json`.
    let name: String

    /// What the spec says the operation answers.
    public let spec: String

    /// Where the body came from.
    public let observed: String

    /// How the body differs from the spec, or that it has not been checked.
    public let discrepancy: String

    /// The response body.
    public var data: Data {
        get throws { try Self.data(named: name) }
    }

    init(_ name: String, spec: String, observed: String, discrepancy: String) {
        self.name = name
        self.spec = spec
        self.observed = observed
        self.discrepancy = discrepancy
    }

    /// The bundled sample called `name`, a path under `Samples` without `.json`.
    package static func data(named name: String) throws -> Data {
        let parts = name.split(separator: "/").map(String.init)

        guard
            let file = parts.last,
            let url = Bundle.module.url(
                forResource: file, withExtension: "json",
                subdirectory: (["Samples"] + parts.dropLast()).joined(separator: "/"))
        else {
            throw URLError(.fileDoesNotExist)
        }

        return try Data(contentsOf: url)
    }
}

private let notRecorded = "Written from the spec shape and not recorded."
private let notChecked = "Not yet checked against a live response."

extension Sample {
    /// The first page of `GET /epics`: two epics, with a `next_page_url` that leads to ``epicsNextPage``.
    public static let epicsFirstPage = Sample(
        "epics/list.first-page",
        spec: "`GET /epics`, operation `listEpics`, a page of epics.",
        observed: notRecorded,
        discrepancy: "\(notChecked) How `fields` selects the embedded lists is unconfirmed.")

    /// The page `GET /epics` answers to the first page's cursor.
    public static let epicsNextPage = Sample(
        "epics/list.next-page",
        spec: "`GET /epics` with a `cursor`, operation `listEpics`, the page after the first.",
        observed: notRecorded,
        discrepancy: notChecked)

    /// One epic, as `GET /epics/{id}` answers: `{"entity": {...}}`.
    public static let epic = Sample(
        "epics/get.ok",
        spec: "`GET /epics/{epic-public-id}`, operation `getEpic`, answers `{\"entity\": {...}}`.",
        observed: notRecorded,
        discrepancy: notChecked)

    /// A page of an epic's stories, from `GET /epics/{id}/stories`.
    public static let epicStories = Sample(
        "stories/list.first-page",
        spec: "`GET /epics/{epic-public-id}/stories` pages like `GET /stories`, with `next_page_url`.",
        observed: "The page of stories used for every story list. \(notRecorded)",
        discrepancy: notChecked)

    /// A page of an epic's comments, from `GET /epics/{id}/comments`.
    public static let epicComments = Sample(
        "epics/comments.list",
        spec: "`GET /epics/{epic-public-id}/comments`, a page of comments.",
        observed: notRecorded,
        discrepancy: "\(notChecked) The second comment is deleted, which is how the spec's null `id` and `text` arrive."
    )

    /// A page of an epic's health updates, from `GET /epics/{id}/epic-healths`.
    public static let epicHealthUpdates = Sample(
        "epics/health.list",
        spec:
            "`GET /epics/{epic-public-id}/epic-healths`, status is `At Risk`, `On Track`, `Off Track` or `No Health`.",
        observed: notRecorded,
        discrepancy:
            "\(notChecked) The status `Paused` is invented, to show an unrecognised value decodes to `.unknown`.")

    /// A page of the epic workflow's states, from `GET /epic-workflow/states`.
    public static let epicStates = Sample(
        "epics/states.first-page",
        spec: "`GET /epic-workflow/states`, a page of epic states.",
        observed: notRecorded,
        discrepancy: notChecked)

    /// The epic workflow with its states, from `GET /epic-workflow`: `{"entity": {...}}`.
    public static let epicWorkflow = Sample(
        "epics/workflow.ok",
        spec: "`GET /epic-workflow` answers `{\"entity\": {...}}` with the states embedded.",
        observed: notRecorded,
        discrepancy:
            "\(notChecked) The state type `paused` is invented, to show an unrecognised type decodes to `.unknown`.")
}

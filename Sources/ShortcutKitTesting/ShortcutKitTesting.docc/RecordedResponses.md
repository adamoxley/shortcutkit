# Testing an operation against recorded responses

Keep what the spec says, what the API really returned, and any difference between them together, so behaviour that
differs from the spec is captured as a test and not lost.

## Overview

The V4 spec is not always what the API does. Every operation is therefore tested against a response that was really
recorded, and each test states three things next to each other:

| Record | What it is | Where it lives |
|---|---|---|
| **Spec** | What the OpenAPI spec says the operation does. | The first line of the test's comment, naming the operation and its path. |
| **Observed** | A response the live API really returned. | A JSON file, `Fixtures/<resource>/<operation>.<case>.json`. |
| **Discrepancy** | Where observed differs from the spec, or "none". | The `Discrepancy:` line of the same comment. |

A discrepancy is recorded in the test, not in a separate document, so it is read where the behaviour is checked and
cannot drift from it.

## Add a test for an operation

Follow these steps for each operation, and for each case worth recording, such as a first page, a last page and a
`404`.

### 1. Read the spec

Open `docs/shortcut-api-v4-openapi.json` and find the operation. Note its path, parameters, request body and the
response it declares. This is the **Spec** record.

### 2. Record a response

Make the request against a workspace you can use freely, and keep the body.

```sh
curl -sS -H "Authorization: Bearer $SHORTCUT_TOKEN" \
  "https://api.app.shortcut.com/api/v4/<workspace>/epics?limit=2&fields=id,name" | python3 -m json.tool
```

Record only read-only requests against a real workspace. Record anything that changes data against a throwaway
workspace.

### 3. Redact it

A fixture must be safe to commit. Before saving it:

- Replace the workspace slug with `acme`, in the body and in any URL.
- Replace every identifier that names a person or account with an invented one. Use ids of the form
  `00000000-0000-4000-8000-000000000001`, counting up.
- Replace names and email addresses with invented ones, for example `ada@example.test`.
- Remove anything that looks like a token or credential.

Fixtures are scanned for the first three, so a slip fails the test run.

### 4. Save it as a fixture

Save the redacted body as `Tests/<TestTarget>/Fixtures/<resource>/<operation>.<case>.json`, for example
`Fixtures/epics/list.first-page.json`. Declare the folder once in the test target with `.copy("Fixtures")` so files
are bundled exactly as saved.

### 5. Write the test

Script the fixture, run the operation through a client, then check what was sent and what came back.

```swift
/// Spec: GET /api/v4/{workspace-slug}/epics, operation `listEpics`.
/// Observed: Fixtures/epics/list.first-page.json, recorded 2026-11-13, redacted.
/// Discrepancy: the spec does not mention `next_page_url`, which the API returns on every page but the last.
@Test func listsTheFirstPageOfEpics() async throws {
    let transport = MockTransport()
    transport.script(.init(), reply: try .fixture("epics/list.first-page", in: .module))
    let client = ShortcutClient(
        identity: Identity(token: "token", workspace: "acme"),
        configuration: Configuration(transport: transport)
    )

    let page = try await client.epics.list()

    expectRequest(transport.requests.first, method: "GET", path: "/api/v4/acme/epics", query: ["limit": "10"])
    #expect(page.items.count == 2)
}
```

The epics operation here stands for any operation, and arrives with the Epics epic. A runnable version of the same
pattern is in `RecordedResponseExampleTests`.

Use ``expectRequest(_:method:path:query:headers:json:sourceLocation:)`` for the request and ordinary expectations for
the result. A request the script does not cover fails the test, so a changed request cannot pass quietly.

## Record a discrepancy

When the observed response differs from the spec, say so in the `Discrepancy:` line, in one sentence that names the
field or behaviour and what the API actually does. The test then asserts the observed behaviour, not the spec's.
Write `Discrepancy: none` when they agree, so a reader knows it was checked.

## Layout

- One folder per resource under `Fixtures`, one file per recorded response, named `<operation>.<case>.json`.
- One test file per operation, named for what it tests, with the three records in the comment on each test.
- Load fixtures by name, without `.json`, relative to `Fixtures`: `"epics/list.first-page"`.

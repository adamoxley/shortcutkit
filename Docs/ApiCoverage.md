# API coverage and live verification

A working board for what the SDK covers of the Shortcut REST API v4, what has been checked against a real workspace, and what can't be checked on the free sandbox workspace. Update it with every change that adds a route or finds a difference.

**How to read it.** The spec is `shortcut-api-v4-openapi.json`. "Built" counts routes the SDK has. "Live" means run against a real workspace, not the spec-derived test fixtures. The counts of built routes come from a route audit that matches paths, so a route that differs only by method may be miscounted.

Legend: ✅ done · ⚠️ done with a known difference · ⏳ not done yet · 🚫 can't be done on the sandbox workspace · ➖ not applicable

## The sandbox workspace

A free-plan workspace, `sdk-house`, with two members, one team and one workflow. Everything seeded lives under the objective *SDK Sandbox* (id 26) and is named `SDK Sandbox …`. Nothing outside it is changed. Requests are paced at under 80 a minute, against a limit of 200.

| Seeded | Count | Variety |
|---|---|---|
| Epics | 35 | start and deadline, deadline only, start only, none, overdue, future, overrides, archived, to do / in progress / done, no / empty / plain / markdown / unicode / very long description, a 256-character name, one and two owners, followers, a team |
| Stories | 108 + 18 subtasks | every type and workflow state, estimates, deadlines, 0 to 2 owners, labels, iterations, custom field values, external links, checklists (none, all done, mixed), archived |
| Story links | 15 | blocks, duplicates, relates to |
| Story comments | 79 + 18 replies, 5 deleted | markdown, unicode, long text, a second author, mentions |
| Reactions | 60 | one to three per comment |
| Epic comments | 30 + 8 replies, 3 deleted | as above |
| Epic health | 14 | on track, at risk, off track, with and without text |
| Labels | 12 | colors, description, external id, none |
| Iterations | 5 | past, current, future, with a team |
| Collections / docs | 3 / 10 | nested collection, doc in none / one / two collections, html and markdown |

## Coverage by resource

Built is the audit's count of spec routes the SDK has. Live reads are the SDK's own get and list calls run against the sandbox. Live writes are the SDK's create, update and delete run against it. The seeding itself used direct API calls, so it shows the API accepts the spec's bodies, not that the SDK sends them correctly.

| Resource | Built / spec | Missing in the SDK | Live reads | Live writes (SDK) | Blocked on the sandbox |
|---|---|---|---|---|---|
| Epics | 16 / 32 | bulk update and delete, bulk comments (3), mentioned members and teams (4), followers, owners, objectives, stats | ✅ get, list, stories, comments, health, labels, teams | ✅ create, update (set, clear, archive), delete, comments (create, update, reply, delete), health create, bulk create (PR #68). ⚠️ delete needs the epic archived, fixed in PR #72 | — |
| Stories | 26 / 50 | bulk (3 routes × 3 collections), mentioned lists (6), followers, owners, custom-field-values, external-links, iterations, sub-task-stories, delete a reaction | ✅ get, list, comments, checklist, history, links, labels | ✅ create (with owners, estimate, deadline, parent), update (set, clear), delete (`force`), comments (create, update, reply, delete), reactions (create, delete), checklist items (create, update, delete) | — |
| Objectives | 6 / 17 | bulk, owners, epics, key-results, healths (3) | ✅ get, list, teams, categories | ✅ create, update, delete (on a temporary objective) | 🚫 key results and strategic objectives (paid plan) |
| Iterations | 5 / 17 | bulk, mentioned (2), followers, labels, stories, associated-teams, current | ✅ get, list, teams | ✅ create, update, delete | — |
| Labels | 5 / 10 | bulk, the epics and stories of a label | ✅ get, list | ✅ create, update (clear a description with an empty string), delete | — |
| Categories | 6 / 9 | bulk | ✅ list (empty) | ✅ create, update, delete | — |
| Custom fields | 5 / 7 | bulk update and delete | ✅ list and get once PR #69 is in | ✅ update `enabled` and restore. ⚠️ the API refuses to change a Shortcut-defined field's name or description (422), and has no create | 🚫 advanced custom field types (paid plan) |
| Members | 3 / 6 | bulk update, the member's stories, update a member | ✅ get, list, teams | ➖ the SDK has no member write routes yet | — |
| Teams | 7 / 9 | bulk create and update | ✅ get, list, members, stories, workflows | ✅ create, update (restored). ⚠️ the API has no delete, so the team the check made stays | — |
| Workflows and states | 9 / 9 | — | ✅ get, list, states, state stories. ⚠️ workflow stories answers 500 | ➖ the spec has no workflow writes | 🚫 more than one workflow (free plan) |
| Projects | 6 / 7 | — | ✅ list (empty) | ✅ create, update, delete | — |
| Story links | 5 / 8 | bulk | ⚠️ get, create and update fail until PR #70 | ✅ create, update, delete once PR #70 is in | — |
| Linked files | 6 / 11 | bulk, mentioned (2) | ✅ list (empty) | ✅ create, update, delete | — |
| Files | 4 / 8 | upload, bulk delete, mentioned (2) | ✅ list (empty) | ➖ the SDK has no file writes yet | upload isn't built |
| Collections | 5 / 5 | — | ✅ get, list | ✅ create, favorite, unfavorite. ⚠️ the API has no delete | — |
| Docs | 9 / 10 | bulk create | ✅ get (markdown and html), list, collections, followers | ✅ create, update, add to and remove from a collection. ⚠️ the API has no delete | — |
| Epic workflow | 2 / 2 | — | ✅ | ➖ | — |
| Repositories, branches, commits, pull requests | 15 / 15 | — | ✅ list (all empty) | ➖ | 🚫 needs a linked GitHub repository. Use the paid workspace, with the `shortcutsdk` repo linked |
| Key results | 0 / 3 | all | ➖ | ➖ | 🚫 paid plan |
| Entity templates | 0 / 8 | all | ➖ | ➖ | — |
| Search (global) | 0 / 1 | all | ➖ | ➖ | — |
| Admin tokens | 0 / 2 | all | ➖ | ➖ | testable with the admin token once built |
| Agent sessions | 0 / 9 | ignored on purpose | ➖ | ➖ | ➖ |

## Live findings

What the live API did that the spec, or the SDK, didn't expect.

| # | Route | Spec says | Live API does | SDK status |
|---|---|---|---|---|
| 1 | `GET /custom-fields`, `/custom-fields/{id}` | a value has a `field` | a value inside its own field has no `field` and no `color_key` | ⚠️ fails to decode. Fixed in PR #69 |
| 2 | `GET /story-links/{id}` | no `fields` parameter | 400 `{"errors":{"fields":"disallowed-key"}}` to any `fields` | ⚠️ SDK sent one. Fixed in PR #70 |
| 3 | `POST /epics/bulk` with one invalid item | nothing | 400 (not 422), nothing created, body names the item (`errors.epics[1].name`) | ➖ maps to `.validation`. The SDK checks the documented limits first, so this item never reaches the API. The body's `errors` isn't documented, so it isn't parsed |
| 4 | `POST /epics/bulk` | a paged answer, 10 by default | 10 on the first page, `next_page_url` is `GET /epics?cursor=…` and returns the rest | ✅ SDK sends `limit` equal to the count |
| 5 | `POST /stories` with a subtask as parent | nothing | 422 "it is a Sub-Task" | ➖ document |
| 6 | `POST /epics/{id}/comments/{cid}/comments` | a route | 404 | ✅ the SDK replies with `POST /epics/{id}/comments` and `parent_comment_id`, which works |
| 7 | `POST /iterations` | date-time | plain dates only, 422 to a timestamp | ✅ the SDK sends plain dates |
| 8 | objective `app_url` | `/objective/…` | `/milestone/…` | ➖ |
| 9 | `GET /workflows/{id}/stories` | a page of stories | 500 | ⏳ retry. May be a server error, so retest on the paid workspace |
| 10 | `GET /custom-fields/{id}/stories` | a page of stories | 504 after 60 seconds, even with `limit=2` | ⏳ same |
| 11 | `GET /pull-requests` | a page | one 500, then fine | ➖ transient |
| 12 | every entity | no `entity_type` | `entity_type` on every entity and embedded entity | ✅ ignored on purpose |
| 13 | every full entity | no required properties listed | every property present, except finding 1 | ➖ the SDK's rule that a property is required unless nullable held everywhere else |
| 14 | `WorkflowState.Slim` | no `type` | no `type` | ➖ a consumer has to read the full state for its kind |
| 15 | `DELETE /epics/{id}`, `/stories/{id}` | `force` overrides the archived check | 422 "Cannot delete a non-archived Epic" (or Story) without it | ✅ story delete had `force`. Epic delete gets it in PR #72 |
| 16 | `POST` and `PATCH /story-links` | no query parameters | 400 `disallowed-key` to `fields` | ⚠️ SDK sent `fields`. Fixed in PR #70 with the get |
| 17 | `DELETE /documents/{id}`, `/collections/{id}` | no such route | 404 | ➖ docs and collections can't be deleted through the API, so the sandbox keeps the ones the checks create |
| 18 | `POST /stories` with a subtask as parent | nothing | 422 "parent_story_id is not a valid parent; it is a Sub-Task" | ➖ same as finding 5, now seen through the SDK |
| 19 | `POST /teams` | nothing | creates a second team although the free plan lists one team | ➖ the plan limit isn't enforced through the API. No delete route, so the sandbox keeps it |
| 20 | `PATCH /custom-fields/{id}` | name and description are updatable | 422 "The name and description of a Shortcut-defined Custom Field can not be updated" | ➖ document |
| 21 | `PATCH /stories/{id}` with `parent_story_id` | nothing | 422 for a sub-task as the parent, and for a story with sub-tasks | ✅ documented on `Story.Update.parentStoryID`. Creating a sub-task now has its own route, PR #73 |

## How the checks were run

Read checks run every list and get route the SDK has against the sandbox, with the SDK itself. Write checks run create, update and delete through the SDK on things the checks make (named `SDK Sandbox sdkw …`) and remove them again. The tools are throwaway and live outside the repository, and a token is never stored in it. Requests go out at under 80 a minute.

## Not testable on the sandbox

Check these on the paid workspace.

- Linked repositories, branches, commits and pull requests. Link the `shortcutsdk` repo to the workspace, then open a branch and a pull request against a story.
- Key results and strategic objectives.
- More than one workflow. A second team could be created on the free plan, so more than one team is testable.
- Advanced custom field types.
- Behaviour at the real workspace's size: paging over thousands of items, and the two slow story routes in findings 9 and 10.

## Open PRs

| PR | What |
|---|---|
| #68 | epic bulk create |
| #69 | read custom field values without a field |
| #70 | don't send fields on story link routes |
| #72 | add force to epic delete |
| #73 | subtask create, `parentStoryID` removed from story create |
| #71 | this board |

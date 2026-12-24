# API coverage

### Whoami

| Name | API | SDK |
|---|---|---|
| Get Whoami | `GET https://api.app.shortcut.com/api/v4/whoami` | `.whoami()` |

### Schemas

| Name | API | SDK |
|---|---|---|
| Get Schema | `GET https://api.app.shortcut.com/api/v4/schemas/{schema-name}` | ❌ Unsupported |

### Admin tokens

| Name | API | SDK |
|---|---|---|
| List Workspace Tokens | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/admin/tokens` | `.admin.tokens.all()` |
| Delete Workspace Token | `DELETE https://api.app.shortcut.com/api/v4/{workspace-slug}/admin/tokens/{token-id}` | `.admin.tokens(id).delete()` |

### Agent sessions

| Name | API | SDK |
|---|---|---|
| List Agent Sessions | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/agent-sessions` | `.agentSessions.list(on:)` |
| Create Agent Session | `POST https://api.app.shortcut.com/api/v4/{workspace-slug}/agent-sessions` | `.agentSessions.create(on:idempotencyKey:)` |
| Subscribe to Agent Sessions | `PUT https://api.app.shortcut.com/api/v4/{workspace-slug}/agent-sessions/subscription` | `.agentSessions.subscribe()`, `.agentSessions.unsubscribe()` |
| Get Agent Session | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/agent-sessions/{agent-session-id}` | `.agentSessions(id).get()` |
| Update Agent Session | `PATCH https://api.app.shortcut.com/api/v4/{workspace-slug}/agent-sessions/{agent-session-id}` | `.agentSessions(id).update(with:version:)` |
| Get Agent Session Context | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/agent-sessions/{agent-session-id}/context` | `.agentSessions(id).context()` |
| Prompt Agent Session | `POST https://api.app.shortcut.com/api/v4/{workspace-slug}/agent-sessions/{agent-session-id}/prompts` | `.agentSessions(id).prompt(_:turn:idempotencyKey:)` |
| List Agent Activities | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/agent-sessions/{agent-session-id}/activities` | `.agentSessions(id).activities.list()` |
| Create Agent Activity | `POST https://api.app.shortcut.com/api/v4/{workspace-slug}/agent-sessions/{agent-session-id}/activities` | `.agentSessions(id).activities.post(_:turn:idempotencyKey:)` |

### Branches

| Name | API | SDK |
|---|---|---|
| List Branches | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/branches` | `.branches.all()` |
| Get Branch | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/branches/{branch-id}` | `.branches(id).get()` |
| List Branch Stories | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/branches/{branch-id}/stories` | `.branches(id).stories.all()` |
| List Branch Pull Requests | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/branches/{branch-id}/pull-requests` | `.branches(id).pullRequests.all()` |

### Categories

| Name | API | SDK |
|---|---|---|
| List Categories | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/categories` | `.categories.all()` |
| Create Category | `POST https://api.app.shortcut.com/api/v4/{workspace-slug}/categories` | `.categories.create(_:)` |
| Bulk Delete Categories | `DELETE https://api.app.shortcut.com/api/v4/{workspace-slug}/categories/bulk` | `.categories.delete(_:)` |
| Bulk Update Categories | `PATCH https://api.app.shortcut.com/api/v4/{workspace-slug}/categories/bulk` | `.categories.update(_:)` |
| Bulk Create Categories | `POST https://api.app.shortcut.com/api/v4/{workspace-slug}/categories/bulk` | `.categories.create(_:) with an array` |
| Delete Category | `DELETE https://api.app.shortcut.com/api/v4/{workspace-slug}/categories/{category-id}` | `.categories(id).delete()` |
| Get Category | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/categories/{category-id}` | `.categories(id).get()` |
| Update Category | `PATCH https://api.app.shortcut.com/api/v4/{workspace-slug}/categories/{category-id}` | `.categories(id).update(with:)` |
| List Category Objectives | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/categories/{category-id}/objectives` | `.categories(id).objectives.all()` |

### Collections

| Name | API | SDK |
|---|---|---|
| List Collections | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/collections` | `.collections.all()` |
| Create Collection | `POST https://api.app.shortcut.com/api/v4/{workspace-slug}/collections` | `.collections.create(_:)` |
| Get Collection | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/collections/{collection-id}` | `.collections(id).get()` |
| Favorite Collection | `PUT https://api.app.shortcut.com/api/v4/{workspace-slug}/collections/{collection-id}/favorite` | `.collections(id).favorite()` |
| Unfavorite Collection | `DELETE https://api.app.shortcut.com/api/v4/{workspace-slug}/collections/{collection-id}/favorite` | `.collections(id).unfavorite()` |

### Commits

| Name | API | SDK |
|---|---|---|
| List Commits | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/commits` | `.commits.all()` |
| Get Commit | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/commits/{commit-id}` | `.commits(id).get()` |
| List Commit Stories | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/commits/{commit-id}/stories` | `.commits(id).stories.all()` |

### Custom fields

| Name | API | SDK |
|---|---|---|
| List Custom Fields | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/custom-fields` | `.customFields.all()` |
| Create Custom Field | `POST https://api.app.shortcut.com/api/v4/{workspace-slug}/custom-fields` | `.customFields.create(_:)` |
| Bulk Delete Custom Fields | `DELETE https://api.app.shortcut.com/api/v4/{workspace-slug}/custom-fields/bulk` | `.customFields.delete(_:)` |
| Bulk Update Custom Fields | `PATCH https://api.app.shortcut.com/api/v4/{workspace-slug}/custom-fields/bulk` | `.customFields.update(_:)` |
| Delete Custom Field | `DELETE https://api.app.shortcut.com/api/v4/{workspace-slug}/custom-fields/{custom-field-id}` | `.customFields(id).delete()` |
| Get Custom Field | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/custom-fields/{custom-field-id}` | `.customFields(id).get()` |
| Update Custom Field | `PATCH https://api.app.shortcut.com/api/v4/{workspace-slug}/custom-fields/{custom-field-id}` | `.customFields(id).update(with:)` |
| List Custom Field Stories | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/custom-fields/{custom-field-id}/stories` | `.customFields(id).stories.all()` |

### Docs

| Name | API | SDK |
|---|---|---|
| List Docs | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/documents` | `.docs.all()` |
| Create Doc | `POST https://api.app.shortcut.com/api/v4/{workspace-slug}/documents` | `.docs.create(_:)` |
| Bulk Create Docs | `POST https://api.app.shortcut.com/api/v4/{workspace-slug}/documents/bulk` | `.docs.create(_:) with an array` |
| Search Docs | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/documents/search` | `.docs.search(_:limit:)`, `.docs.all(matching:)`, `.docs.searchAll(_:)` |
| Get Doc | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/documents/{doc-id}` | `.docs(id).get()` |
| Update Doc | `PATCH https://api.app.shortcut.com/api/v4/{workspace-slug}/documents/{doc-id}` | `.docs(id).update(with:)` |
| List Doc Followers | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/documents/{doc-id}/followers` | `.docs(id).followers.all()` |
| List Doc Collections | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/documents/{doc-id}/collections` | `.docs(id).collections.all()` |
| Add Doc to Collection | `PUT https://api.app.shortcut.com/api/v4/{workspace-slug}/documents/{doc-id}/collections/{collection-id}` | `.docs(id).add(to:)` |
| Remove Doc from Collection | `DELETE https://api.app.shortcut.com/api/v4/{workspace-slug}/documents/{doc-id}/collections/{collection-id}` | `.docs(id).remove(from:)` |

### Entity templates

| Name | API | SDK |
|---|---|---|
| List Entity Templates | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/entity-templates` | `.entityTemplates.all()` |
| Enable Entity Templates | `PUT https://api.app.shortcut.com/api/v4/{workspace-slug}/entity-templates/enabled` | `.entityTemplates.enable()` |
| Disable Entity Templates | `DELETE https://api.app.shortcut.com/api/v4/{workspace-slug}/entity-templates/enabled` | `.entityTemplates.disable()` |
| Create Entity Template | `POST https://api.app.shortcut.com/api/v4/{workspace-slug}/entity-templates` | `.entityTemplates.create(_:)` |
| Bulk Delete Entity Templates | `DELETE https://api.app.shortcut.com/api/v4/{workspace-slug}/entity-templates/bulk` | `.entityTemplates.delete(_:)` |
| Bulk Update Entity Templates | `PATCH https://api.app.shortcut.com/api/v4/{workspace-slug}/entity-templates/bulk` | `.entityTemplates.update(_:)` |
| Bulk Create Entity Templates | `POST https://api.app.shortcut.com/api/v4/{workspace-slug}/entity-templates/bulk` | `.entityTemplates.create(_:) with an array` |
| Delete Entity Template | `DELETE https://api.app.shortcut.com/api/v4/{workspace-slug}/entity-templates/{entity-template-id}` | `.entityTemplates(id).delete()` |
| Get Entity Template | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/entity-templates/{entity-template-id}` | `.entityTemplates(id).get()` |
| Update Entity Template | `PATCH https://api.app.shortcut.com/api/v4/{workspace-slug}/entity-templates/{entity-template-id}` | `.entityTemplates(id).update(with:)` |

### Epic workflow

| Name | API | SDK |
|---|---|---|
| Get Epic Workflow | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/epic-workflow` | `.epicWorkflow.get()` |
| List Epic Workflow States | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/epic-workflow/states` | `.epicWorkflow.states.all()` |

### Epics

| Name | API | SDK |
|---|---|---|
| List Epics | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/epics` | `.epics.all()` |
| Create Epic | `POST https://api.app.shortcut.com/api/v4/{workspace-slug}/epics` | `.epics.create(_:)` |
| Bulk Delete Epics | `DELETE https://api.app.shortcut.com/api/v4/{workspace-slug}/epics/bulk` | `.epics.delete(_:)` |
| Bulk Update Epics | `PATCH https://api.app.shortcut.com/api/v4/{workspace-slug}/epics/bulk` | `.epics.update(_:)` |
| Bulk Create Epics | `POST https://api.app.shortcut.com/api/v4/{workspace-slug}/epics/bulk` | `.epics.create(_:) with an array` |
| Search Epics | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/epics/search` | `.epics.search(_:)` |
| Delete Epic | `DELETE https://api.app.shortcut.com/api/v4/{workspace-slug}/epics/{epic-id}` | `.epics(id).delete()` |
| Get Epic | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/epics/{epic-id}` | `.epics(id).get()` |
| Update Epic | `PATCH https://api.app.shortcut.com/api/v4/{workspace-slug}/epics/{epic-id}` | `.epics(id).update(with:)` |
| Get Epic Stats | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/epics/{epic-id}/stats` | `.epics(id).stats()` |
| List Epic Teams | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/epics/{epic-id}/teams` | `.epics(id).teams.all()` |
| List Epic Labels | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/epics/{epic-id}/labels` | `.epics(id).labels.all()` |
| List Epic Owners | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/epics/{epic-id}/owners` | `.epics(id).owners.all()` |
| List Epic Stories | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/epics/{epic-id}/stories` | `.epics(id).stories.all()` |
| List Epic Comments | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/epics/{epic-id}/comments` | `.epics(id).comments.all()` |
| Create Epic Comment | `POST https://api.app.shortcut.com/api/v4/{workspace-slug}/epics/{epic-id}/comments` | `.epics(id).comments.create(_:)` |
| List Epic Followers | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/epics/{epic-id}/followers` | `.epics(id).followers.all()` |
| List Epic Objectives | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/epics/{epic-id}/objectives` | `.epics(id).objectives.all()` |
| List Epic Healths | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/epics/{epic-id}/epic-healths` | `.epics(id).health.all()` |
| Create Epic Health | `POST https://api.app.shortcut.com/api/v4/{workspace-slug}/epics/{epic-id}/epic-healths` | `.epics(id).health.create(_:)` |
| Bulk Delete Epic Comments | `DELETE https://api.app.shortcut.com/api/v4/{workspace-slug}/epics/{epic-id}/comments/bulk` | `.epics(id).comments.delete(_:)` |
| Bulk Update Epic Comments | `PATCH https://api.app.shortcut.com/api/v4/{workspace-slug}/epics/{epic-id}/comments/bulk` | `.epics(id).comments.update(_:)` |
| Bulk Create Epic Comments | `POST https://api.app.shortcut.com/api/v4/{workspace-slug}/epics/{epic-id}/comments/bulk` | `.epics(id).comments.create(_:)` |
| List Epic Mentioned Teams | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/epics/{epic-id}/mentioned-teams` | `.epics(id).mentionedTeams.all()` |
| List Epic Mentioned Members | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/epics/{epic-id}/mentioned-members` | `.epics(id).mentionedMembers.all()` |
| Delete Epic Comment | `DELETE https://api.app.shortcut.com/api/v4/{workspace-slug}/epics/{epic-id}/comments/{comment-id}` | `.epics(id).comments(commentID).delete()` |
| Get Epic Comment | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/epics/{epic-id}/comments/{comment-id}` | `.epics(id).comments(commentID).get()` |
| Update Epic Comment | `PATCH https://api.app.shortcut.com/api/v4/{workspace-slug}/epics/{epic-id}/comments/{comment-id}` | `.epics(id).comments(commentID).update(with:)` |
| Get Epic Health | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/epics/{epic-id}/epic-healths/{epic-health-id}` | `.epics(id).health(healthID).get()` |
| Get Epic History | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/epics/{epic-id}/history` | `.epics(id).history.all()` |
| Get Multiple Epics History | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/epics/history` | `.epics.history(of:).all()` |
| Update Epic Health | `PATCH https://api.app.shortcut.com/api/v4/{workspace-slug}/epics/{epic-id}/epic-healths/{epic-health-id}` | `.epics(id).health(healthID).update(with:)` |
| List Epic Comment Comments | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/epics/{epic-id}/comments/{comment-id}/comments` | `.epics(id).comments(commentID).replies.all()` |
| List Epic Comment Mentioned Teams | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/epics/{epic-id}/comments/{comment-id}/mentioned-teams` | `.epics(id).comments(commentID).mentionedTeams.all()` |
| List Epic Comment Mentioned Members | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/epics/{epic-id}/comments/{comment-id}/mentioned-members` | `.epics(id).comments(commentID).mentionedMembers.all()` |

### Files

| Name | API | SDK |
|---|---|---|
| List Files | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/files` | `.files.all()` |
| Upload Files | `POST https://api.app.shortcut.com/api/v4/{workspace-slug}/files` | `.files.upload(_:)` |
| Bulk Delete Files | `DELETE https://api.app.shortcut.com/api/v4/{workspace-slug}/files/bulk` | `.files.delete(_:)` |
| Delete File | `DELETE https://api.app.shortcut.com/api/v4/{workspace-slug}/files/{file-id}` | `.files(id).delete()` |
| Get File | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/files/{file-id}` | `.files(id).get()` |
| Update File | `PATCH https://api.app.shortcut.com/api/v4/{workspace-slug}/files/{file-id}` | `.files(id).update(with:)` |
| List File Stories | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/files/{file-id}/stories` | `.files(id).stories.all()` |
| List File Mentioned Teams | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/files/{file-id}/mentioned-teams` | `.files(id).mentionedTeams.all()` |
| List File Mentioned Members | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/files/{file-id}/mentioned-members` | `.files(id).mentionedMembers.all()` |

### Iterations

| Name | API | SDK |
|---|---|---|
| List Iterations | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/iterations` | `.iterations.all()` |
| Enable Iterations | `PUT https://api.app.shortcut.com/api/v4/{workspace-slug}/iterations/enabled` | `.iterations.enable()` |
| Disable Iterations | `DELETE https://api.app.shortcut.com/api/v4/{workspace-slug}/iterations/enabled` | `.iterations.disable()` |
| Create Iteration | `POST https://api.app.shortcut.com/api/v4/{workspace-slug}/iterations` | `.iterations.create(_:)` |
| Bulk Delete Iterations | `DELETE https://api.app.shortcut.com/api/v4/{workspace-slug}/iterations/bulk` | `.iterations.delete(_:)` |
| Bulk Update Iterations | `PATCH https://api.app.shortcut.com/api/v4/{workspace-slug}/iterations/bulk` | `.iterations.update(_:)` |
| Bulk Create Iterations | `POST https://api.app.shortcut.com/api/v4/{workspace-slug}/iterations/bulk` | `.iterations.create(_:) with an array` |
| Search Iterations | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/iterations/search` | `.iterations.search(_:)` |
| Get Current Iterations | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/iterations/current` | `.iterations.current.all()` |
| Get Iteration Stats | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/iterations/{iteration-id}/stats` | `.iterations(id).stats()` |
| Delete Iteration | `DELETE https://api.app.shortcut.com/api/v4/{workspace-slug}/iterations/{iteration-id}` | `.iterations(id).delete()` |
| Get Iteration | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/iterations/{iteration-id}` | `.iterations(id).get()` |
| Update Iteration | `PATCH https://api.app.shortcut.com/api/v4/{workspace-slug}/iterations/{iteration-id}` | `.iterations(id).update(with:)` |
| List Iteration Teams | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/iterations/{iteration-id}/teams` | `.iterations(id).teams.all()` |
| List Iteration Labels | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/iterations/{iteration-id}/labels` | `.iterations(id).labels.all()` |
| List Iteration Stories | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/iterations/{iteration-id}/stories` | `.iterations(id).stories.all()` |
| List Iteration Followers | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/iterations/{iteration-id}/followers` | `.iterations(id).followers.all()` |
| List Iteration Mentioned Teams | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/iterations/{iteration-id}/mentioned-teams` | `.iterations(id).mentionedTeams.all()` |
| List Iteration Associated Teams | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/iterations/{iteration-id}/associated-teams` | `.iterations(id).associatedTeams.all()` |
| List Iteration Mentioned Members | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/iterations/{iteration-id}/mentioned-members` | `.iterations(id).mentionedMembers.all()` |

### Key results

| Name | API | SDK |
|---|---|---|
| List Key Results | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/key-results` | `.keyResults.all()` |
| Get Key Result | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/key-results/{key-result-id}` | `.keyResults(id).get()` |
| Update Key Result | `PUT https://api.app.shortcut.com/api/v4/{workspace-slug}/key-results/{key-result-id}` | `.keyResults(id).update(with:)` |

### Labels

| Name | API | SDK |
|---|---|---|
| List Labels | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/labels` | `.labels.all()` |
| Create Label | `POST https://api.app.shortcut.com/api/v4/{workspace-slug}/labels` | `.labels.create(_:)` |
| Bulk Delete Labels | `DELETE https://api.app.shortcut.com/api/v4/{workspace-slug}/labels/bulk` | `.labels.delete(_:)` |
| Bulk Update Labels | `PATCH https://api.app.shortcut.com/api/v4/{workspace-slug}/labels/bulk` | `.labels.update(_:)` |
| Bulk Create Labels | `POST https://api.app.shortcut.com/api/v4/{workspace-slug}/labels/bulk` | `.labels.create(_:) with an array` |
| Delete Label | `DELETE https://api.app.shortcut.com/api/v4/{workspace-slug}/labels/{label-id}` | `.labels(id).delete()` |
| Get Label | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/labels/{label-id}` | `.labels(id).get()` |
| Update Label | `PATCH https://api.app.shortcut.com/api/v4/{workspace-slug}/labels/{label-id}` | `.labels(id).update(with:)` |
| List Label Epics | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/labels/{label-id}/epics` | `.labels(id).epics.all()` |
| List Label Stories | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/labels/{label-id}/stories` | `.labels(id).stories.all()` |

### Linked files

| Name | API | SDK |
|---|---|---|
| List Linked Files | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/linked-files` | `.linkedFiles.all()` |
| Create Linked File | `POST https://api.app.shortcut.com/api/v4/{workspace-slug}/linked-files` | `.linkedFiles.create(_:)` |
| Bulk Delete Linked Files | `DELETE https://api.app.shortcut.com/api/v4/{workspace-slug}/linked-files/bulk` | `.linkedFiles.delete(_:)` |
| Bulk Update Linked Files | `PATCH https://api.app.shortcut.com/api/v4/{workspace-slug}/linked-files/bulk` | `.linkedFiles.update(_:)` |
| Bulk Create Linked Files | `POST https://api.app.shortcut.com/api/v4/{workspace-slug}/linked-files/bulk` | `.linkedFiles.create(_:) with an array` |
| Delete Linked File | `DELETE https://api.app.shortcut.com/api/v4/{workspace-slug}/linked-files/{linked-file-id}` | `.linkedFiles(id).delete()` |
| Get Linked File | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/linked-files/{linked-file-id}` | `.linkedFiles(id).get()` |
| Update Linked File | `PATCH https://api.app.shortcut.com/api/v4/{workspace-slug}/linked-files/{linked-file-id}` | `.linkedFiles(id).update(with:)` |
| List Linked File Stories | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/linked-files/{linked-file-id}/stories` | `.linkedFiles(id).stories.all()` |
| List Linked File Mentioned Teams | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/linked-files/{linked-file-id}/mentioned-teams` | `.linkedFiles(id).mentionedTeams.all()` |
| List Linked File Mentioned Members | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/linked-files/{linked-file-id}/mentioned-members` | `.linkedFiles(id).mentionedMembers.all()` |

### Members

| Name | API | SDK |
|---|---|---|
| List Members | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/members` | `.members.all()` |
| Bulk Update Members | `PATCH https://api.app.shortcut.com/api/v4/{workspace-slug}/members/bulk` | `client.members.update([Member.BulkUpdate])` |
| Get Member | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/members/{member-id}` | `.members(id).get()` |
| Update Member | `PATCH https://api.app.shortcut.com/api/v4/{workspace-slug}/members/{member-id}` | `.members(id).update(with:)` |
| List Member Teams | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/members/{member-id}/teams` | `.members(id).teams.all()` |
| List Member Stories | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/members/{member-id}/stories` | `.members(id).stories.all()` |

### Objectives

| Name | API | SDK |
|---|---|---|
| List Objectives | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/objectives` | `.objectives.all()` |
| Create Objective | `POST https://api.app.shortcut.com/api/v4/{workspace-slug}/objectives` | `.objectives.create(_:)` |
| Bulk Delete Objectives | `DELETE https://api.app.shortcut.com/api/v4/{workspace-slug}/objectives/bulk` | `.objectives.delete(_:)` |
| Bulk Update Objectives | `PATCH https://api.app.shortcut.com/api/v4/{workspace-slug}/objectives/bulk` | `.objectives.update(_:)` |
| Bulk Create Objectives | `POST https://api.app.shortcut.com/api/v4/{workspace-slug}/objectives/bulk` | `.objectives.create(_:) with an array` |
| Search Objectives | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/objectives/search` | `.objectives.search(_:)` |
| Delete Objective | `DELETE https://api.app.shortcut.com/api/v4/{workspace-slug}/objectives/{objective-id}` | `.objectives(id).delete()` |
| Get Objective | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/objectives/{objective-id}` | `.objectives(id).get()` |
| Update Objective | `PATCH https://api.app.shortcut.com/api/v4/{workspace-slug}/objectives/{objective-id}` | `.objectives(id).update(with:)` |
| List Objective Epics | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/objectives/{objective-id}/epics` | `.objectives(id).epics.all()` |
| List Objective Teams | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/objectives/{objective-id}/teams` | `.objectives(id).teams.all()` |
| List Objective Owners | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/objectives/{objective-id}/owners` | `.objectives(id).owners.all()` |
| List Objective Categories | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/objectives/{objective-id}/categories` | `.objectives(id).categories.all()` |
| List Objective Key Results | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/objectives/{objective-id}/key-results` | `.objectives(id).keyResults.all()` |
| List Objective Healths | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/objectives/{objective-id}/objective-healths` | `.objectives(id).health.all()` |
| Create Objective Health | `POST https://api.app.shortcut.com/api/v4/{workspace-slug}/objectives/{objective-id}/objective-healths` | `.objectives(id).health.create(_:)` |
| Get Objective Health | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/objectives/{objective-id}/objective-healths/{objective-health-id}` | `.objectives(id).health(healthID).get()` |
| Update Objective Health | `PATCH https://api.app.shortcut.com/api/v4/{workspace-slug}/objectives/{objective-id}/objective-healths/{objective-health-id}` | `.objectives(id).health(healthID).update(with:)` |

### Projects

| Name | API | SDK |
|---|---|---|
| List Projects | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/projects` | `.projects.all()` |
| Create Project | `POST https://api.app.shortcut.com/api/v4/{workspace-slug}/projects` | `.projects.create(_:)` |
| Delete Project | `DELETE https://api.app.shortcut.com/api/v4/{workspace-slug}/projects/{project-id}` | `.projects(id).delete()` |
| Get Project | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/projects/{project-id}` | `.projects(id).get()` |
| Update Project | `PATCH https://api.app.shortcut.com/api/v4/{workspace-slug}/projects/{project-id}` | `.projects(id).update(with:)` |
| List Project Stories | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/projects/{project-id}/stories` | `.projects(id).stories.all()` |
| List Project Followers | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/projects/{project-id}/followers` | `.projects(id).followers.all()` |

### Pull requests

| Name | API | SDK |
|---|---|---|
| List Pull Requests | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/pull-requests` | `.pullRequests.all()` |
| Get Pull Request | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/pull-requests/{pull-request-id}` | `.pullRequests(id).get()` |
| List Pull Request Stories | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/pull-requests/{pull-request-id}/stories` | `.pullRequests(id).stories.all()` |

### Recently viewed

| Name | API | SDK |
|---|---|---|
| List Recently Viewed Entities | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/recently-viewed` | `.recentlyViewed.list()` |

### Repositories

| Name | API | SDK |
|---|---|---|
| List Repositories | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/repositories` | `.repositories.all()` |
| Get Repository | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/repositories/{repository-id}` | `.repositories(id).get()` |
| List Repository Commits | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/repositories/{repository-id}/commits` | `.repositories(id).commits.all()` |
| List Repository Branches | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/repositories/{repository-id}/branches` | `.repositories(id).branches.all()` |
| List Repository Pull Requests | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/repositories/{repository-id}/pull-requests` | `.repositories(id).pullRequests.all()` |

### Search

| Name | API | SDK |
|---|---|---|
| Search | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/search` | `.search.all(_:)` |

### Stories

| Name | API | SDK |
|---|---|---|
| List Stories | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/stories` | `.stories.all()` |
| Create Story | `POST https://api.app.shortcut.com/api/v4/{workspace-slug}/stories` | `.stories.create(_:)` |
| Bulk Delete Stories | `DELETE https://api.app.shortcut.com/api/v4/{workspace-slug}/stories/bulk` | `.stories.delete(_:)` |
| Bulk Update Stories | `PATCH https://api.app.shortcut.com/api/v4/{workspace-slug}/stories/bulk` | `.stories.update(_:)` |
| Bulk Create Stories | `POST https://api.app.shortcut.com/api/v4/{workspace-slug}/stories/bulk` | `.stories.create(_:) with an array` |
| Search Stories | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/stories/search` | `.stories.search(_:)` |
| Get Multiple Stories History | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/stories/history` | `.stories.history(of:).all()` |
| Delete Story | `DELETE https://api.app.shortcut.com/api/v4/{workspace-slug}/stories/{story-id}` | `.stories(id).delete()` |
| Get Story | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/stories/{story-id}` | `.stories(id).get()` |
| Update Story | `PATCH https://api.app.shortcut.com/api/v4/{workspace-slug}/stories/{story-id}` | `.stories(id).update(with:)` |
| List Story Files | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/stories/{story-id}/files` | `.stories(id).files.all()` |
| List Story Labels | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/stories/{story-id}/labels` | `.stories(id).labels.all()` |
| List Story Owners | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/stories/{story-id}/owners` | `.stories(id).owners.all()` |
| List Story Commits | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/stories/{story-id}/commits` | `.stories(id).commits.all()` |
| Get Story History | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/stories/{story-id}/history` | `.stories(id).history.all()` |
| List Story Branches | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/stories/{story-id}/branches` | `.stories(id).branches.all()` |
| List Story Comments | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/stories/{story-id}/comments` | `.stories(id).comments.all()` |
| Create Story Comment | `POST https://api.app.shortcut.com/api/v4/{workspace-slug}/stories/{story-id}/comments` | `.stories(id).comments.create(_:)` |
| List Story Followers | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/stories/{story-id}/followers` | `.stories(id).followers.all()` |
| List Story Iterations | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/stories/{story-id}/iterations` | `.stories(id).iterations.all()` |
| List Story Story Links | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/stories/{story-id}/story-links` | `.stories(id).storyLinks.all()` |
| List Story Linked Files | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/stories/{story-id}/linked-files` | `.stories(id).linkedFiles.all()` |
| Bulk Delete Story Comments | `DELETE https://api.app.shortcut.com/api/v4/{workspace-slug}/stories/{story-id}/comments/bulk` | `.stories(id).comments.delete(_:)` |
| Bulk Update Story Comments | `PATCH https://api.app.shortcut.com/api/v4/{workspace-slug}/stories/{story-id}/comments/bulk` | `.stories(id).comments.update(_:)` |
| Bulk Create Story Comments | `POST https://api.app.shortcut.com/api/v4/{workspace-slug}/stories/{story-id}/comments/bulk` | `.stories(id).comments.create(_:) with an array` |
| List Story Pull Requests | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/stories/{story-id}/pull-requests` | `.stories(id).pullRequests.all()` |
| List Story External Links | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/stories/{story-id}/external-links` | `.stories(id).externalLinks.all()` |
| List Story Checklist Items | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/stories/{story-id}/checklist-items` | `.stories(id).checklistItems.all()` |
| Create Story Checklist Item | `POST https://api.app.shortcut.com/api/v4/{workspace-slug}/stories/{story-id}/checklist-items` | `.stories(id).checklistItems.create(_:)` |
| List Story Mentioned Teams | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/stories/{story-id}/mentioned-teams` | `.stories(id).mentionedTeams.all()` |
| List Story Sub-Task Stories | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/stories/{story-id}/sub-task-stories` | `.stories(id).subtasks.all()` |
| List Story Mentioned Members | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/stories/{story-id}/mentioned-members` | `.stories(id).mentionedMembers.all()` |
| List Story Custom Field Values | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/stories/{story-id}/custom-field-values` | `.stories(id).customFieldValues.all()` |
| Bulk Delete Story Checklist Items | `DELETE https://api.app.shortcut.com/api/v4/{workspace-slug}/stories/{story-id}/checklist-items/bulk` | `.stories(id).checklistItems.delete(_:)` |
| Bulk Update Story Checklist Items | `PATCH https://api.app.shortcut.com/api/v4/{workspace-slug}/stories/{story-id}/checklist-items/bulk` | `.stories(id).checklistItems.update(_:)` |
| Bulk Create Story Checklist Items | `POST https://api.app.shortcut.com/api/v4/{workspace-slug}/stories/{story-id}/checklist-items/bulk` | `.stories(id).checklistItems.create(_:) with an array` |
| Delete Story Comment | `DELETE https://api.app.shortcut.com/api/v4/{workspace-slug}/stories/{story-id}/comments/{comment-id}` | `.stories(id).comments(commentID).delete()` |
| Get Story Comment | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/stories/{story-id}/comments/{comment-id}` | `.stories(id).comments(commentID).get()` |
| Update Story Comment | `PATCH https://api.app.shortcut.com/api/v4/{workspace-slug}/stories/{story-id}/comments/{comment-id}` | `.stories(id).comments(commentID).update(with:)` |
| List Story Comment Comments | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/stories/{story-id}/comments/{comment-id}/comments` | `.stories(id).comments(commentID).replies.all()` |
| List Story Comment Reactions | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/stories/{story-id}/comments/{comment-id}/reactions` | `.stories(id).comments(commentID).reactions.all()` |
| Create Story Comment Reaction | `POST https://api.app.shortcut.com/api/v4/{workspace-slug}/stories/{story-id}/comments/{comment-id}/reactions` | `.stories(id).comments(commentID).reactions.create(_:)` |
| Delete Story Checklist Item | `DELETE https://api.app.shortcut.com/api/v4/{workspace-slug}/stories/{story-id}/checklist-items/{checklist-item-id}` | `.stories(id).checklistItems(itemID).delete()` |
| Get Story Checklist Item | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/stories/{story-id}/checklist-items/{checklist-item-id}` | `.stories(id).checklistItems(itemID).get()` |
| Update Story Checklist Item | `PATCH https://api.app.shortcut.com/api/v4/{workspace-slug}/stories/{story-id}/checklist-items/{checklist-item-id}` | `.stories(id).checklistItems(itemID).update(with:)` |
| List Story Comment Mentioned Teams | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/stories/{story-id}/comments/{comment-id}/mentioned-teams` | `.stories(id).comments(commentID).mentionedTeams.all()` |
| List Story Comment Mentioned Members | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/stories/{story-id}/comments/{comment-id}/mentioned-members` | `.stories(id).comments(commentID).mentionedMembers.all()` |
| List Story Checklist Item Mentioned Teams | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/stories/{story-id}/checklist-items/{checklist-item-id}/mentioned-teams` | `.stories(id).checklistItems(itemID).mentionedTeams.all()` |
| Delete Story Comment Reaction | `DELETE https://api.app.shortcut.com/api/v4/{workspace-slug}/stories/{story-id}/comments/{comment-id}/reactions/{reaction-id}` | `.stories(id).comments(commentID).reactions(reactionID).delete()` |
| List Story Checklist Item Mentioned Members | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/stories/{story-id}/checklist-items/{checklist-item-id}/mentioned-members` | `.stories(id).checklistItems(itemID).mentionedMembers.all()` |

### Story links

| Name | API | SDK |
|---|---|---|
| List Story Links | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/story-links` | `.storyLinks.all()` |
| Create Story Link | `POST https://api.app.shortcut.com/api/v4/{workspace-slug}/story-links` | `.storyLinks.create(_:)` |
| Bulk Delete Story Links | `DELETE https://api.app.shortcut.com/api/v4/{workspace-slug}/story-links/bulk` | `.storyLinks.delete(_:)` |
| Bulk Update Story Links | `PATCH https://api.app.shortcut.com/api/v4/{workspace-slug}/story-links/bulk` | `.storyLinks.update(_:)` |
| Bulk Create Story Links | `POST https://api.app.shortcut.com/api/v4/{workspace-slug}/story-links/bulk` | `.storyLinks.create(_:) with an array` |
| Delete Story Link | `DELETE https://api.app.shortcut.com/api/v4/{workspace-slug}/story-links/{story-link-id}` | `.storyLinks(id).delete()` |
| Get Story Link | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/story-links/{story-link-id}` | `.storyLinks(id).get()` |
| Update Story Link | `PATCH https://api.app.shortcut.com/api/v4/{workspace-slug}/story-links/{story-link-id}` | `.storyLinks(id).update(with:)` |

### Teams

| Name | API | SDK |
|---|---|---|
| List Teams | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/teams` | `.teams.all()` |
| Create Team | `POST https://api.app.shortcut.com/api/v4/{workspace-slug}/teams` | `.teams.create(_:)` |
| Bulk Update Teams | `PATCH https://api.app.shortcut.com/api/v4/{workspace-slug}/teams/bulk` | `.teams.update(_:)` |
| Bulk Create Teams | `POST https://api.app.shortcut.com/api/v4/{workspace-slug}/teams/bulk` | `.teams.create(_:) with an array` |
| Get Team | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/teams/{team-id}` | `.teams(id).get()` |
| Get Team Stats | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/teams/{team-id}/stats` | `.teams(id).stats()` |
| Update Team | `PATCH https://api.app.shortcut.com/api/v4/{workspace-slug}/teams/{team-id}` | `.teams(id).update(with:)` |
| List Team Members | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/teams/{team-id}/members` | `.teams(id).members.all()` |
| List Team Stories | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/teams/{team-id}/stories` | `.teams(id).stories.all()` |
| List Team Workflows | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/teams/{team-id}/workflows` | `.teams(id).workflows.all()` |

### Workflow states

| Name | API | SDK |
|---|---|---|
| List Workflow States | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/workflow-states` | `.workflowStates.all()` |
| Get Workflow State | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/workflow-states/{workflow-state-id}` | `.workflowStates(id).get()` |
| Get Workflow State Stats | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/workflow-states/{workflow-state-id}/stats` | `.workflowStates(id).stats()` |
| List Workflow State Stories | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/workflow-states/{workflow-state-id}/stories` | `.workflowStates(id).stories.all()` |

### Workflows

| Name | API | SDK |
|---|---|---|
| List Workflows | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/workflows` | `.workflows.all()` |
| Get Workflow | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/workflows/{workflow-id}` | `.workflows(id).get()` |
| List Workflow Teams | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/workflows/{workflow-id}/teams` | `.workflows(id).teams.all()` |
| List Workflow States within a Workflow | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/workflows/{workflow-id}/states` | `.workflows(id).states.all()` |
| List Workflow Stories | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/workflows/{workflow-id}/stories` | `.workflows(id).stories.all()` |
| List Workflow Projects | `GET https://api.app.shortcut.com/api/v4/{workspace-slug}/workflows/{workflow-id}/projects` | `.workflows(id).projects.all()` |

### MCP feedback

| Name | API | SDK |
|---|---|---|
| Create MCP Feedback | `POST https://api.app.shortcut.com/api/v4/{workspace-slug}/mcp-feedback` | ❌ Unsupported |

# Agent session examples

How to use ShortcutKit's agent session operations. Each file is one task, written as it would be in your own code, so
they assume you have already added ShortcutKit to your package or project as a dependency and imported it.

| File | Shows | v4 endpoint |
|---|---|---|
| `ReadAgentSessions.swift` | Listing the sessions on a story or an epic, reading where each turn stands, and getting one session with its plan | [List Agent Sessions](https://developer.shortcut.com/api/rest/v4#List-Agent-Sessions), [Get Agent Session](https://developer.shortcut.com/api/rest/v4#Get-Agent-Session) |
| `ReadAContext.swift` | Reading the current text of the story a session is on, and telling when the API cut it short | [Get Agent Session Context](https://developer.shortcut.com/api/rest/v4#Get-Agent-Session-Context) |
| `ReadActivities.swift` | Printing a session as a transcript, reading the choices a question offers, and reading only what came after an activity | [List Agent Activities](https://developer.shortcut.com/api/rest/v4#List-Agent-Activities) |
| `PromptASession.swift` | Sending a message to a session, answering a question by choosing one of its buttons, stopping an agent, and keeping the idempotency key for a retry | [Prompt Agent Session](https://developer.shortcut.com/api/rest/v4#Prompt-Agent-Session) |
| `SubscribeToSessions.swift` | Building a client from an agent's OAuth access token, subscribing to session events and unsubscribing | [Subscribe to Agent Sessions](https://developer.shortcut.com/api/rest/v4#Subscribe-to-Agent-Sessions) |
| `StartASession.swift` | Starting a session on a story as the agent, and subscribing first when the API asks for it | [Create Agent Session](https://developer.shortcut.com/api/rest/v4#Create-Agent-Session) |
| `ReportProgress.swift` | Showing an agent's plan and links on a session, and updating again when the session changed in the meantime | [Update Agent Session](https://developer.shortcut.com/api/rest/v4#Update-Agent-Session) |
| `ReportWork.swift` | Posting thoughts, actions and a final response as an agent works, asking a question with buttons, and a turn that has moved on | [Create Agent Activity](https://developer.shortcut.com/api/rest/v4#Create-Agent-Activity) |

The sessions on a story or an epic are listed on `client.agentSessions`, and an operation on one session is called on
`client.agentSessions(id)`.

Only `PromptASession.swift`, `SubscribeToSessions.swift`, `StartASession.swift`, `ReportProgress.swift` and `ReportWork.swift` change anything.

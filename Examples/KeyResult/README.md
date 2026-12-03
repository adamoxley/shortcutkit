# Key result examples

How to use ShortcutKit's key result operations, and how to choose what comes back. Each file is one task, written as it
would be in your own code, so they assume you have already added ShortcutKit to your package or project as a dependency
and imported it.

| File | Shows | v4 endpoint |
|---|---|---|
| `KeyResults.swift` | Walking every key result in the workspace with `for try await`, recording a new value, and marking a boolean key result done | [List Key Results](https://developer.shortcut.com/api/rest/v4#List-Key-Results), [Update Key Result](https://developer.shortcut.com/api/rest/v4#Update-Key-Result) |
| `PercentKeyResult.swift` | Getting a percent key result and reading its three values as decimals | [Get Key Result](https://developer.shortcut.com/api/rest/v4#Get-Key-Result) |
| `NumericKeyResult.swift` | Getting a numeric key result, and telling it from a percent one by its case | [Get Key Result](https://developer.shortcut.com/api/rest/v4#Get-Key-Result) |
| `BooleanKeyResult.swift` | Getting a boolean key result and reading its three values as booleans | [Get Key Result](https://developer.shortcut.com/api/rest/v4#Get-Key-Result) |
| `YourOwnKeyResultModel.swift` | Defining your own model that asks for `measure` by name | [Get Key Result](https://developer.shortcut.com/api/rest/v4#Get-Key-Result) |

The collection operations are called on `client.keyResults`, and an operation on one key result is called on
`client.keyResults(id)`. The key results of one objective are listed on `client.objectives(id).keyResults`.

A key result's `measure` holds its initial, current and target values in the type of its kind, so one `switch` reads them:

| Kind | Case | A value is |
|---|---|---|
| `percent` | `.percent` | a `Decimal`, such as `45.25` |
| `numeric` | `.numeric` | a `Decimal`, such as `12.34` |
| `boolean` | `.boolean` | a `Bool` |

A number sent to the API has at most two decimal places, and a value of the wrong kind throws `.validation`.

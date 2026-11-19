import Foundation

/// A percent key result: a number from 0 to 100 that should rise or fall to a target, here test coverage going from
/// 60% to 80%. The API sends the number as a decimal string in `numeric_value`, and the SDK reads it as a `Decimal`.
///
/// The example reads this response.
let percentKeyResultJSON = """
    {
        "entity_type": "key-result",
        "id": "00000000-0000-4000-8000-000000000009",
        "name": "Raise test coverage",
        "type": "percent",
        "progress": 62,
        "objective": {
            "entity_type": "objective:slim",
            "id": 1,
            "name": "Ship v2",
            "app_url": "https://app.shortcut.com/acme/objective/1",
            "uri": "https://api.app.shortcut.com/api/v4/acme/objectives/1"
        },
        "initial_observed_value": {
            "created_at": "2026-01-01T09:00:00Z",
            "creator": {
                "entity_type": "member:slim",
                "id": "00000000-0000-4000-8000-000000000002",
                "name": "Grace Example",
                "uri": "https://api.app.shortcut.com/api/v4/acme/members/00000000-0000-4000-8000-000000000002"
            },
            "numeric_value": "60"
        },
        "current_observed_value": {
            "created_at": "2026-03-01T09:00:00Z",
            "creator": {
                "entity_type": "member:slim",
                "id": "00000000-0000-4000-8000-000000000002",
                "name": "Grace Example",
                "uri": "https://api.app.shortcut.com/api/v4/acme/members/00000000-0000-4000-8000-000000000002"
            },
            "numeric_value": "72.5"
        },
        "current_target_value": {
            "created_at": "2026-01-01T09:00:00Z",
            "creator": {
                "entity_type": "member:slim",
                "id": "00000000-0000-4000-8000-000000000002",
                "name": "Grace Example",
                "uri": "https://api.app.shortcut.com/api/v4/acme/members/00000000-0000-4000-8000-000000000002"
            },
            "numeric_value": "80"
        },
        "created_at": "2026-01-01T09:00:00Z",
        "updated_at": "2026-03-01T09:00:00Z",
        "uri": "https://api.app.shortcut.com/api/v4/acme/key-results/00000000-0000-4000-8000-000000000009"
    }
    """

/// A numeric key result: any number that should reach a target, here sign-ups going from 120 to 500. It is sent the same
/// way as a percent one, as a decimal string in `numeric_value`. Only `type` tells the two apart, and the SDK keeps
/// that in the case: `.numeric` or `.percent`.
///
/// The example reads this response.
let numericKeyResultJSON = """
    {
        "entity_type": "key-result",
        "id": "00000000-0000-4000-8000-000000000009",
        "name": "Reach 500 sign-ups",
        "type": "numeric",
        "progress": 58,
        "objective": {
            "entity_type": "objective:slim",
            "id": 1,
            "name": "Ship v2",
            "app_url": "https://app.shortcut.com/acme/objective/1",
            "uri": "https://api.app.shortcut.com/api/v4/acme/objectives/1"
        },
        "initial_observed_value": {
            "created_at": "2026-01-01T09:00:00Z",
            "creator": {
                "entity_type": "member:slim",
                "id": "00000000-0000-4000-8000-000000000002",
                "name": "Grace Example",
                "uri": "https://api.app.shortcut.com/api/v4/acme/members/00000000-0000-4000-8000-000000000002"
            },
            "numeric_value": "120"
        },
        "current_observed_value": {
            "created_at": "2026-03-01T09:00:00Z",
            "creator": {
                "entity_type": "member:slim",
                "id": "00000000-0000-4000-8000-000000000002",
                "name": "Grace Example",
                "uri": "https://api.app.shortcut.com/api/v4/acme/members/00000000-0000-4000-8000-000000000002"
            },
            "numeric_value": "340"
        },
        "current_target_value": {
            "created_at": "2026-01-01T09:00:00Z",
            "creator": {
                "entity_type": "member:slim",
                "id": "00000000-0000-4000-8000-000000000002",
                "name": "Grace Example",
                "uri": "https://api.app.shortcut.com/api/v4/acme/members/00000000-0000-4000-8000-000000000002"
            },
            "numeric_value": "500"
        },
        "created_at": "2026-01-01T09:00:00Z",
        "updated_at": "2026-03-01T09:00:00Z",
        "uri": "https://api.app.shortcut.com/api/v4/acme/key-results/00000000-0000-4000-8000-000000000009"
    }
    """

/// A boolean key result: done or not done, here whether the launch has happened. The API sends `boolean_value`
/// where the other kinds send `numeric_value`, and the SDK reads it as a `Bool`.
///
/// The example reads this response.
let booleanKeyResultJSON = """
    {
        "entity_type": "key-result",
        "id": "00000000-0000-4000-8000-000000000009",
        "name": "Launch is live",
        "type": "boolean",
        "progress": 0,
        "objective": {
            "entity_type": "objective:slim",
            "id": 1,
            "name": "Ship v2",
            "app_url": "https://app.shortcut.com/acme/objective/1",
            "uri": "https://api.app.shortcut.com/api/v4/acme/objectives/1"
        },
        "initial_observed_value": {
            "created_at": "2026-01-01T09:00:00Z",
            "creator": {
                "entity_type": "member:slim",
                "id": "00000000-0000-4000-8000-000000000002",
                "name": "Grace Example",
                "uri": "https://api.app.shortcut.com/api/v4/acme/members/00000000-0000-4000-8000-000000000002"
            },
            "boolean_value": false
        },
        "current_observed_value": {
            "created_at": "2026-03-01T09:00:00Z",
            "creator": {
                "entity_type": "member:slim",
                "id": "00000000-0000-4000-8000-000000000002",
                "name": "Grace Example",
                "uri": "https://api.app.shortcut.com/api/v4/acme/members/00000000-0000-4000-8000-000000000002"
            },
            "boolean_value": false
        },
        "current_target_value": {
            "created_at": "2026-01-01T09:00:00Z",
            "creator": {
                "entity_type": "member:slim",
                "id": "00000000-0000-4000-8000-000000000002",
                "name": "Grace Example",
                "uri": "https://api.app.shortcut.com/api/v4/acme/members/00000000-0000-4000-8000-000000000002"
            },
            "boolean_value": true
        },
        "created_at": "2026-01-01T09:00:00Z",
        "updated_at": "2026-03-01T09:00:00Z",
        "uri": "https://api.app.shortcut.com/api/v4/acme/key-results/00000000-0000-4000-8000-000000000009"
    }
    """

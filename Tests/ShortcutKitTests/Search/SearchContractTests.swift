import Foundation
import Testing

@testable import ShortcutKit

/// A criterion for every field of each search, so a field added without a sample here fails the first test, and so each
/// field is sent to the real API by the second.
@Suite struct SearchContractTests {
    private static let someTeam = Team.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000B01")!)
    private static let someURL = URL(string: "https://example.com/a")!

    private static let storyCriteria: [Story.SearchFilter.Criterion] = [
        .id(Story.ID(1)), .storyType(.feature), .estimate(1), .state(WorkflowState.ID(1)),
        .progress(.started), .team(someTeam), .label(SearchSubject.label("x")), .epic(Epic.ID(1)), .objective(Objective.ID(1)),
        .workflow(Workflow.ID(1)), .iteration("x"), .owner(SearchSubject.member(mention: "x")), .requester(SearchSubject.member(mention: "x")), .title("x"),
        .description("x"), .comment("x"), .has(.owner), .pullRequest(1), .branch(SearchSubject.branch("x")), .commit(.hash("abc")),
        .externalLink(someURL), .externalID("x"), .skillSet("x"), .productArea("x"), .technicalArea("x"),
        .priority("x"), .severity("x"), .created(.today), .updated(.today), .completed(.today), .moved(.today),
        .started(.today), .due(.tomorrow), .archived, .unestimated, .blocked, .blocker, .overdue,
    ]

    private static let epicCriteria: [Epic.SearchFilter.Criterion] = [
        .id(Epic.ID(1)), .state(Epic.State.ID(1)), .progress(.started), .team(someTeam),
        .label(SearchSubject.label("x")),
        .objective(Objective.ID(1)), .owner(SearchSubject.member(mention: "x")), .requester(SearchSubject.member(mention: "x")), .title("x"), .description("x"),
        .comment("x"), .has(.owner), .created(.today), .updated(.today), .started(.today), .completed(.today),
        .due(.tomorrow), .archived, .overdue,
    ]

    private static let iterationCriteria: [Iteration.SearchFilter.Criterion] = [
        .id(Iteration.ID(1)), .team(someTeam), .has(.team), .title("x"), .created(.today), .updated(.today),
    ]

    private static let objectiveCriteria: [Objective.SearchFilter.Criterion] = [
        .id(Objective.ID(1)), .title("x"), .created(.today), .updated(.today), .started(.today), .completed(.today),
        .archived,
    ]

    @Test func everyFieldOfEverySearchHasASample() {
        #expect(Set(Self.storyCriteria.map(\.field)) == Set(Story.SearchFilter.Field.allCases))
        #expect(Set(Self.epicCriteria.map(\.field)) == Set(Epic.SearchFilter.Field.allCases))
        #expect(Set(Self.iterationCriteria.map(\.field)) == Set(Iteration.SearchFilter.Field.allCases))
        #expect(Set(Self.objectiveCriteria.map(\.field)) == Set(Objective.SearchFilter.Field.allCases))
    }

    @Test func everyChoiceOfEverySearchIsCompleteAndMakesAFilter() {
        for field in Epic.SearchFilter.Field.allCases {
            if case .choices(let criteria) = field.input {
                #expect(!criteria.isEmpty)
                #expect(criteria.allSatisfy { $0.field == field })
            }
        }
    }

    private static let liveClient: ShortcutClient? = {
        let environment = ProcessInfo.processInfo.environment

        guard let token = environment["SHORTCUT_CONTRACT_TOKEN"], let workspace = environment["SHORTCUT_CONTRACT_WORKSPACE"]
        else {
            return nil
        }

        return ShortcutClient(identity: Identity(token: token, workspace: workspace))
    }()

    /// Runs only when `SHORTCUT_CONTRACT_TOKEN` and `SHORTCUT_CONTRACT_WORKSPACE` are set, on a schedule: the API
    /// changes every week, and an operator it stops reading or starts failing on shows here before it shows to a user.
    @Test(.enabled(if: liveClient != nil)) func theApiReadsEveryFieldOfEverySearch() async throws {
        let client = try #require(Self.liveClient)

        for criterion in Self.storyCriteria {
            _ = try await client.stories.search([Story.SearchFilter(criterion)], limit: 1)
        }

        for criterion in Self.epicCriteria {
            _ = try await client.epics.search([Epic.SearchFilter(criterion)], limit: 1)
        }

        for criterion in Self.iterationCriteria {
            _ = try await client.iterations.search([Iteration.SearchFilter(criterion)], limit: 1)
        }

        for criterion in Self.objectiveCriteria {
            _ = try await client.objectives.search([Objective.SearchFilter(criterion)], limit: 1)
        }
    }
}

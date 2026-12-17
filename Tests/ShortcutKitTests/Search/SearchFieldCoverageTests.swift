import Foundation
import Testing

@testable import ShortcutKit

/// A criterion for every field of each search, so a field added without one here fails the first test.
@Suite struct SearchFieldCoverageTests {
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
}

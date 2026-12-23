import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct SearchFieldsTests {
    private func rendered(_ filter: Story.SearchFilter) async throws -> String {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"entities":[]}"#))

        _ = try await testClient(transport).stories.search([filter])

        let items = URLComponents(url: try #require(transport.requests.first?.url), resolvingAgainstBaseURL: false)?
            .queryItems
        return try #require(items?.first { $0.name == "query" }?.value)
    }

    @Test func aSearchOffersOnlyTheValuesItAccepts() {
        #expect(Epic.SearchFilter.Progress.allCases == [.unstarted, .started, .done])
        #expect(Story.SearchFilter.Progress.allCases == [.backlog, .unstarted, .started, .done])
        #expect(Epic.SearchFilter.Has.allCases == [.owner, .team, .comment, .deadline, .label, .objective])
        #expect(Iteration.SearchFilter.Has.allCases == [.team])
    }

    @Test func aCriterionMakesTheFilterOfTheSameName() throws {
        let team = Team.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000B01")!)

        #expect(try Epic.SearchFilter(.team(team)) == .team(team))
        #expect(try Epic.SearchFilter(.progress(.started)) == .progress(.started))
        #expect(try Epic.SearchFilter(.owner(SearchSubject.member(mention: "adam"))) == .owner(SearchSubject.member(mention: "adam")))
        #expect(try Epic.SearchFilter(.archived) == .archived)
        #expect(try Epic.SearchFilter(.id(Epic.ID(5))) == .id(Epic.ID(5)))
    }

    @Test func aCriterionNamesItsField() {
        #expect(Epic.SearchFilter.Criterion.progress(.done).field == .progress)
        #expect(Epic.SearchFilter.Criterion.overdue.field == .overdue)
    }

    @Test func eachFieldSaysWhatItNeedsToBeGiven() {
        #expect(Epic.SearchFilter.Field.id.input == .identifier)
        #expect(Epic.SearchFilter.Field.title.input == .text)
        #expect(Epic.SearchFilter.Field.owner.input == .lookup(.members))
        #expect(Epic.SearchFilter.Field.team.input == .lookup(.teams))
        #expect(Epic.SearchFilter.Field.label.input == .lookup(.labels))
        #expect(Epic.SearchFilter.Field.objective.input == .lookup(.objectives))
        #expect(Epic.SearchFilter.Field.state.input == .lookup(.epicStates))
        #expect(Story.SearchFilter.Field.state.input == .lookup(.workflowStates))
        #expect(Story.SearchFilter.Field.epic.input == .lookup(.epics))
        #expect(Story.SearchFilter.Field.workflow.input == .lookup(.workflows))
        #expect(Story.SearchFilter.Field.estimate.input == .number)
        #expect(Epic.SearchFilter.Field.created.input == .days)
        #expect(Epic.SearchFilter.Field.due.input == .dueDays)
        #expect(Epic.SearchFilter.Field.archived.input == .flag)
    }

    @Test func aDocSearchListsItsThreeFlags() throws {
        #expect(Doc.SearchFilter.fields == [.archived, .createdByMe, .followedByMe])
        #expect(Doc.SearchFilter.fields.allSatisfy { $0.input == .flag })
        #expect(try Doc.SearchFilter(.createdByMe) == .createdByMe)
        #expect(Doc.SearchFilter.Criterion.followedByMe.field == .followedByMe)
    }

    @Test func aChoiceFieldListsACompleteCriterionForEachValue() {
        #expect(
            Epic.SearchFilter.Field.progress.input
                == .choices([.progress(.unstarted), .progress(.started), .progress(.done)]))
        #expect(Iteration.SearchFilter.Field.has.input == .choices([.has(.team)]))
        #expect(
            Story.SearchFilter.Field.storyType.input
                == .choices([.storyType(.feature), .storyType(.bug), .storyType(.chore)]))
    }

    @Test(arguments: ["owner:adam", "-owner:adam", "has:comment", "is:archived", "title:\"owner: x\"", "plain words"])
    func aRawQueryOfTermsTheSearchHasIsSent(query: String) async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"entities":[]}"#))

        _ = try await testClient(transport).epics.search(.raw(query))

        #expect(transport.requests.count == 1)
    }

    @Test(arguments: [
        "estimate:3", "has:pr", "is:backlog", "-type:bug", "description:x", "has:commit",
    ])
    func aRawQueryOfATermTheSearchDoesNotHaveThrowsBeforeAnythingIsSent(query: String) async throws {
        let transport = MockTransport()

        await #expect(throws: ShortcutError.self) {
            _ = try await testClient(transport).objectives.search(.raw(query))
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func everyChoiceBelongsToItsFieldAndIsAcceptedByTheRawCheck() throws {
        for field in Story.SearchFilter.fields {
            guard case .choices(let criteria) = field.input else { continue }

            for criterion in criteria {
                #expect(criterion.field == field)
                let query = try #require(Story.SearchFilter(criterion).term.queryText)
                #expect(Story.SearchFilter.accepted.problem(in: query) == nil)
            }
        }

        for field in Epic.SearchFilter.fields {
            guard case .choices(let criteria) = field.input else { continue }

            for criterion in criteria {
                #expect(criterion.field == field)
                let query = try #require(Epic.SearchFilter(criterion).term.queryText)
                #expect(Epic.SearchFilter.accepted.problem(in: query) == nil)
            }
        }

        for field in Iteration.SearchFilter.fields {
            guard case .choices(let criteria) = field.input else { continue }

            for criterion in criteria {
                #expect(criterion.field == field)
                let query = try #require(Iteration.SearchFilter(criterion).term.queryText)
                #expect(Iteration.SearchFilter.accepted.problem(in: query) == nil)
            }
        }
    }
}

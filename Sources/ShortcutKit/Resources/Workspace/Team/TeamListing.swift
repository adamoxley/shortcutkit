import Foundation

extension Team {
    /// A list of teams, paged by cursor: all the workspace's teams, those of one epic, iteration, member or objective,
    /// or the teams mentioned in an epic, an epic comment, a file, an iteration, a linked file, a story, a story
    /// comment or a checklist item.
    ///
    /// ```swift
    /// let teams = try await client.teams.list()                    // the workspace's teams
    /// let ofEpic = try await client.epics(id).teams.list()         // an epic's teams
    /// let ofMember = try await client.members(id).teams.all()      // a member's teams
    /// let mentioned = try await client.stories(id).mentionedTeams.all()  // the teams a story mentions
    /// ```
    ///
    /// Every operation returns a ``Team/Full``, as the API does. Pass the type of a model of your own to
    /// ask for fewer fields.
    public struct Listing: Sendable {
        let client: ShortcutClient
        let path: String

        /// One page of teams, as ``Team/Full`` values. Options are as in ``list(_:limit:order:archived:)``.
        public func list(
            limit: Int? = nil,
            order: Order<Team.OrderField>? = nil,
            archived: Team.ArchivedFilter? = nil
        ) async throws -> Page<Team.Full> {
            try await list(.full, limit: limit, order: order, archived: archived)
        }

        /// One page of teams, the first or a later one.
        ///
        /// A first page carries the options given. The API rejects a request that sends a cursor together with any
        /// other parameter but `fields`, so a later page, asked for with ``list(after:_:)``, takes no options.
        ///
        /// - Parameters:
        ///   - shape: What to return for each team.
        ///   - limit: How many teams a page holds, from 1 to 100. A value outside that range throws
        ///     ``ShortcutError/validation(fields:response:)`` before anything is sent.
        ///   - order: How the teams are ordered. The API's default applies when `nil`.
        ///   - archived: Whether archived teams are included. They are left out when `nil`.
        /// - Throws: ``ShortcutError/notFound(_:)`` when what the list belongs to does not exist.
        public func list<Model>(
            _ shape: Team.Shape<Model>,
            limit: Int? = nil,
            order: Order<Team.OrderField>? = nil,
            archived: Team.ArchivedFilter? = nil
        ) async throws -> Page<Model> where Model.ID == Team.ID {
            try await client.perform(try firstPage(shape, limit: limit, order: order, archived: archived))
        }

        /// One page of teams, as a model that declares its own fields.
        public func list<Model: FieldsModel>(
            _ model: Model.Type,
            limit: Int? = nil,
            order: Order<Team.OrderField>? = nil,
            archived: Team.ArchivedFilter? = nil
        ) async throws -> Page<Model> where Model.Field == Team.Field, Model.ID == Team.ID {
            try await list(FieldShape<Model, Team.Field>(model), limit: limit, order: order, archived: archived)
        }

        /// The page of ``Team/Full`` values that follows one.
        public func list(after cursor: String) async throws -> Page<Team.Full> {
            try await list(after: cursor, .full)
        }

        /// The page of teams that follows one.
        ///
        /// - Parameters:
        ///   - cursor: The ``Page/nextCursor`` of the previous page.
        ///   - shape: What to return for each team. Use the shape the first page used.
        public func list<Model>(
            after cursor: String,
            _ shape: Team.Shape<Model>
        ) async throws -> Page<Model> where Model.ID == Team.ID {
            let first: PageRequest<Model> = try firstPage(shape, limit: nil, order: nil, archived: nil)

            return try await client.perform(first.next(cursor: cursor))
        }

        /// The page of teams that follows one, as a model that declares its own fields.
        public func list<Model: FieldsModel>(
            after cursor: String,
            _ model: Model.Type
        ) async throws -> Page<Model> where Model.Field == Team.Field, Model.ID == Team.ID {
            try await list(after: cursor, FieldShape<Model, Team.Field>(model))
        }

        /// Every team, as ``Team/Full`` values. Options are as in ``all(_:limit:order:archived:)``.
        public func all(
            limit: Int? = nil,
            order: Order<Team.OrderField>? = nil,
            archived: Team.ArchivedFilter? = nil
        ) -> PageSequence<Team.Full> {
            all(.full, limit: limit, order: order, archived: archived)
        }

        /// Every team, fetched a page at a time as the sequence is read.
        ///
        /// Iterate it with `for try await`. The options apply to the first request and the pages after it follow by
        /// cursor, so they are never sent again, apart from `fields`.
        public func all<Model>(
            _ shape: Team.Shape<Model>,
            limit: Int? = nil,
            order: Order<Team.OrderField>? = nil,
            archived: Team.ArchivedFilter? = nil
        ) -> PageSequence<Model> where Model.ID == Team.ID {
            do {
                let request: PageRequest<Model> = try firstPage(shape, limit: limit, order: order, archived: archived)

                return PageSequence(request: request, client: client)
            } catch {
                return PageSequence { _ in throw error }
            }
        }

        /// Every team, as a model that declares its own fields.
        public func all<Model: FieldsModel>(
            _ model: Model.Type,
            limit: Int? = nil,
            order: Order<Team.OrderField>? = nil,
            archived: Team.ArchivedFilter? = nil
        ) -> PageSequence<Model> where Model.Field == Team.Field, Model.ID == Team.ID {
            all(FieldShape<Model, Team.Field>(model), limit: limit, order: order, archived: archived)
        }

        private func firstPage<Model>(
            _ shape: Team.Shape<Model>,
            limit: Int?,
            order: Order<Team.OrderField>?,
            archived: Team.ArchivedFilter?
        ) throws -> PageRequest<Model> where Model.ID == Team.ID {
            var parameters: [URLQueryItem] = []

            if let limit {
                parameters.append(try Limit(limit).queryItem)
            }

            if let order {
                parameters += order.queryItems
            }

            if let archived {
                parameters.append(archived.queryItem)
            }

            return PageRequest(path: path, parameters: parameters, fields: shape.fields.queryItem)
        }
    }
}

extension Epics.ByID {
    /// The epic's teams. See ``Team/Listing``.
    public var teams: Team.Listing {
        Team.Listing(client: client, path: "/epics/\(self.id.rawValue)/teams")
    }
}

extension Iterations.ByID {
    /// The iteration's teams. See ``Team/Listing``.
    public var teams: Team.Listing {
        Team.Listing(client: client, path: "/iterations/\(self.id.rawValue)/teams")
    }
}

extension Iterations.ByID {
    /// The teams that own stories in the iteration but are not associated with it, which ``teams`` lists. See
    /// ``Team/Listing``.
    public var associatedTeams: Team.Listing {
        Team.Listing(client: client, path: "/iterations/\(self.id.rawValue)/associated-teams")
    }
}

extension Objectives.ByID {
    /// The objective's teams. See ``Team/Listing``.
    public var teams: Team.Listing {
        Team.Listing(client: client, path: "/objectives/\(self.id.rawValue)/teams")
    }
}

extension Members.ByID {
    /// The teams the member belongs to. See ``Team/Listing``.
    public var teams: Team.Listing {
        Team.Listing(client: client, path: "/members/\(self.id.rawValue.uuidString.lowercased())/teams")
    }
}

extension Workflows.ByID {
    /// The teams that use the workflow. See ``Team/Listing``.
    public var teams: Team.Listing {
        Team.Listing(client: client, path: "/workflows/\(self.id.rawValue)/teams")
    }
}

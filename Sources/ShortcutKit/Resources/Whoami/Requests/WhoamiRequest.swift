struct WhoamiRequest: APIRequest {
    typealias Response = EntityResponse<Whoami>

    var method: HTTPMethod { .get }
    var path: String { "/whoami" }

    /// `whoami` is not under a workspace: its path is `/api/v4/whoami`.
    var pathScope: APIRequestPathScope { .baseURL }
}

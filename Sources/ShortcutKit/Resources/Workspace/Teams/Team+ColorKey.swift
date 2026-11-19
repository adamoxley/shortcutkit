extension Team {
    /// The colour of a team, from the spec's `color_key`.
    public enum ColorKey: String, Hashable, Sendable, Codable {
        case blue
        case purple
        case midnightBlue = "midnight-blue"
        case orange
        case yellowGreen = "yellow-green"
        case brass
        case gray
        case fuchsia
        case yellow
        case pink
        case skyBlue = "sky-blue"
        case green
        case red
        case black
        case slate
        case turquoise
    }

    /// How a team's stories age on the board, from the spec's `card_aging_mode`. The API sends `null` when card aging
    /// is off.
    public enum CardAgingMode: String, Hashable, Sendable, Codable {
        case off
        case gradual
        case immediate
    }
}

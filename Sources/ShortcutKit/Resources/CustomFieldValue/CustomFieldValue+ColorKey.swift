extension CustomFieldValue {
    /// The colour of a custom field value, from the spec's `color_key`.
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
}

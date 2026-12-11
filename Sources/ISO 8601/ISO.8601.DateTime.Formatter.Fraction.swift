extension ISO.`8601`.DateTime.Formatter {

    public enum Fraction: Sendable, Equatable {
        case trimmed
        case digits(Int)
    }
}

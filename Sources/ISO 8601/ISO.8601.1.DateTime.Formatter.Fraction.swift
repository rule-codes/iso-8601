extension ISO.`8601`.`1`.DateTime.Formatter {

    public enum Fraction: Sendable, Equatable {
        case trimmed
        case digits(Int)
    }
}

extension ISO.`8601`.`1`.DateTime.Formatter.Fraction: Swift.Hashable {}

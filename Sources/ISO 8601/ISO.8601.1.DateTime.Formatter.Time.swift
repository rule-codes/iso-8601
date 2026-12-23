extension ISO.`8601`.`1`.DateTime.Formatter {

    public enum Time: Sendable, Equatable {
        case none
        case time(extended: Bool)
    }
}

extension ISO.`8601`.`1`.DateTime.Formatter.Time: Swift.Hashable {}

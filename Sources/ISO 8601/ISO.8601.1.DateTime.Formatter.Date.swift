extension ISO.`8601`.`1`.DateTime.Formatter {

    public enum Date: Sendable, Equatable {
        case calendar(extended: Bool)
        case week(extended: Bool)
        case ordinal(extended: Bool)
    }
}

extension ISO.`8601`.`1`.DateTime.Formatter.Date: Swift.Hashable {}

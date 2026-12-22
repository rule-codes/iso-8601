extension ISO.`8601`.DateTime.Formatter {

    public enum Timezone: Sendable, Equatable {
        case none
        case utc
        case offset(extended: Bool)
    }
}

extension ISO.`8601`.DateTime.Formatter.Timezone: Swift.Hashable {}

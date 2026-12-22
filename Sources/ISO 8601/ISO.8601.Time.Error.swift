extension ISO.`8601`.Time {

    public enum Error: Swift::Error, Equatable {

        case hourOutOfRange(Int)

        case minuteOutOfRange(Int)

        case secondOutOfRange(Int)

        case nanosecondsOutOfRange(Int)

        case invalidEndOfDay
    }
}

extension ISO.`8601`.Time.Error: Swift.Hashable {}

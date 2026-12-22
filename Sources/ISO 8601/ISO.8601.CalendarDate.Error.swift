extension ISO.`8601`.CalendarDate {

    public enum Error: Swift::Error, Equatable {

        case yearOutOfRange(Int)

        case monthOutOfRange(Int)

        case dayOutOfRange(Int, month: Int, year: Int)

        case daysSinceUnixEpochOutOfRange(Int)
    }
}

extension ISO.`8601`.CalendarDate.Error: Swift.Hashable {}

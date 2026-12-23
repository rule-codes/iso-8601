extension ISO.`8601`.`1`.DateTime {

    public enum Error: Swift::Error, Equatable {

        case date(ISO.`8601`.`1`.CalendarDate.Error)

        case hourOutOfRange(Int)

        case minuteOutOfRange(Int)

        case secondOutOfRange(Int)

        case nanosecondsOutOfRange(Int)
    }
}

extension ISO.`8601`.`1`.DateTime.Error: Swift.Hashable {}

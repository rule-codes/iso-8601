extension ISO.`8601`.WeekDate {

    public enum Error: Swift::Error, Equatable {

        case yearOutOfRange(Int)

        case weekOutOfRange(Int, weekYear: Int)

        case weekdayOutOfRange(Int)
    }
}

extension ISO.`8601`.WeekDate.Error: Swift.Hashable {}

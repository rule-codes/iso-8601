extension ISO.`8601`.`1`.WeekDate {

    public enum Error: Swift::Error, Equatable {

        case yearOutOfRange(Int)

        case weekOutOfRange(Int, weekYear: Int)

        case weekdayOutOfRange(Int)
    }
}

extension ISO.`8601`.`1`.WeekDate.Error: Swift.Hashable {}

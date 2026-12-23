extension ISO.`8601`.`1`.RecurringInterval {

    public enum Error: Swift::Error, Equatable {

        case negativeRepetitions(Int)
    }
}

extension ISO.`8601`.`1`.RecurringInterval.Error: Swift.Hashable {}

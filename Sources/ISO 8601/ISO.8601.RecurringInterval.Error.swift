extension ISO.`8601`.RecurringInterval {

    public enum Error: Swift::Error, Equatable {

        case negativeRepetitions(Int)
    }
}

extension ISO.`8601`.RecurringInterval.Error: Swift.Hashable {}

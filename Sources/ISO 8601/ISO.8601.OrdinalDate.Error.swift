extension ISO.`8601`.OrdinalDate {

    public enum Error: Swift::Error, Equatable {

        case yearOutOfRange(Int)

        case dayOutOfRange(Int, year: Int)
    }
}

extension ISO.`8601`.OrdinalDate.Error: Swift.Hashable {}

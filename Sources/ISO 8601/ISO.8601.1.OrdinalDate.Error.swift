extension ISO.`8601`.`1`.OrdinalDate {

    public enum Error: Swift::Error, Equatable {

        case yearOutOfRange(Int)

        case dayOutOfRange(Int, year: Int)
    }
}

extension ISO.`8601`.`1`.OrdinalDate.Error: Swift.Hashable {}

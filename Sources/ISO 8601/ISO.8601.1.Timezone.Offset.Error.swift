extension ISO.`8601`.`1`.Timezone.Offset {

    public enum Error: Swift::Error, Equatable {

        case outOfRange(Int)

        case fractionalMinute(Int)
    }
}

extension ISO.`8601`.`1`.Timezone.Offset.Error: Swift.Hashable {}

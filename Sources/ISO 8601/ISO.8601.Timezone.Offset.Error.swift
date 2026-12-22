extension ISO.`8601`.Timezone.Offset {

    public enum Error: Swift::Error, Equatable {

        case outOfRange(Int)

        case fractionalMinute(Int)
    }
}

extension ISO.`8601`.Timezone.Offset.Error: Swift.Hashable {}

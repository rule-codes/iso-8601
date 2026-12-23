extension ISO.`8601`.`1`.DateTime.Conversion {

    public enum Error: Swift::Error, Equatable {

        case offset(ISO.`8601`.`1`.Timezone.Offset.Error)

        case dateTime(ISO.`8601`.`1`.DateTime.Error)
    }
}

extension ISO.`8601`.`1`.DateTime.Conversion.Error: Swift.Hashable {}

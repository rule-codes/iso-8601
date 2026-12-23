extension ISO.`8601`.`1`.Time.Parser {

    public enum Error: Swift::Error, Equatable {

        case syntax(__ISO8601ParseError)

        case time(ISO.`8601`.`1`.Time.Error)

        case offset(ISO.`8601`.`1`.Timezone.Offset.Error)

        case unexpectedTrailingInput
    }
}

public enum __DateTimeParserError: Swift::Error, Sendable, Equatable {

    case expectedT

    case dateError(__ISO8601ParseError)

    case timeError(__ISO8601ParseError)

    case timezoneError(__ISO8601ParseError)

    case weekDate(ISO.`8601`.`1`.WeekDate.Error)

    case ordinalDate(ISO.`8601`.`1`.OrdinalDate.Error)

    case offset(ISO.`8601`.`1`.Timezone.Offset.Error)

    case dateTime(ISO.`8601`.`1`.DateTime.Error)

    case invalidEndOfDay

    case unexpectedTrailingInput
}

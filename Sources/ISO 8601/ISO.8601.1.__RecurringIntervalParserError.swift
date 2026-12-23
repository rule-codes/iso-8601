public enum __RecurringIntervalParserError: Swift::Error, Sendable, Equatable {

    case expectedR

    case expectedSlash

    case intervalError(__IntervalParserError)

    case overflow

    case recurringInterval(ISO.`8601`.`1`.RecurringInterval.Error)

    case unexpectedTrailingInput
}

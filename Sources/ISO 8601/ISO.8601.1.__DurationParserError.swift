public enum __DurationParserError: Swift::Error, Sendable, Equatable {

    case expectedP

    case emptyDuration

    case expectedComponentDesignator

    case componentOutOfOrder

    case fractionNotOnSeconds

    case invalidDigit

    case overflow

    case duration(ISO.`8601`.`1`.Duration.Error)

    case unexpectedTrailingInput
}

public import ASCII
public import ASCII_Grammar
public import Byte
public import Cursor
import Parser

extension ISO.`8601`.`1`.Interval {

    public struct Parser<Input: Cursor.`Protocol`>: Sendable
    where Input.Element == Byte, Input.Failure == Never {

        @inlinable
        public init() {}
    }
}

extension ISO.`8601`.`1`.Interval.Parser: Parsing {

    public typealias Failure = __IntervalParserError

    @inlinable
    public func parse(_ input: inout Input) throws(Failure) -> ISO.`8601`.`1`.Interval {
        guard input.upcoming() != nil else { throw .dateTimeError(.expectedT) }
        guard input.upcoming() != .P else {
            let duration = try Self.duration(&input)
            guard input.advance(past: .slash) else { return .duration(duration) }
            return .durationEnd(duration: duration, end: try Self.dateTime(&input))
        }
        let start = try Self.dateTime(&input)
        guard input.advance(past: .slash) else { throw .expectedSlash }
        guard input.upcoming() != nil else { throw .dateTimeError(.expectedT) }
        return if input.upcoming() == .P {
            .startDuration(start: start, duration: try Self.duration(&input))
        } else {
            .startEnd(start: start, end: try Self.dateTime(&input))
        }
    }
}

extension ISO.`8601`.`1`.Interval.Parser {

    @usableFromInline
    static func duration(_ input: inout Input) throws(Failure) -> ISO.`8601`.`1`.Duration {
        do throws(__DurationParserError) {
            return try ISO.`8601`.`1`.Duration.Parser<Input>().parse(&input)
        } catch {
            throw .durationError(error)
        }
    }

    @usableFromInline
    static func dateTime(_ input: inout Input) throws(Failure) -> ISO.`8601`.`1`.DateTime {
        do throws(__DateTimeParserError) {
            return try ISO.`8601`.`1`.DateTime.Parser<Input>().parse(&input)
        } catch {
            throw .dateTimeError(error)
        }
    }
}

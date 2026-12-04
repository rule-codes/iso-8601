public import ASCII
public import Byte
public import Cursor
import Parser

extension ISO.`8601`.RecurringInterval {

    public struct Parser<Input: Cursor.`Protocol`>: Sendable
    where Input.Element == Byte, Input.Failure == Never {

        @inlinable
        public init() {}
    }
}

extension ISO.`8601`.RecurringInterval.Parser: Parsing {

    public typealias Failure = __RecurringIntervalParserError

    @inlinable
    public func parse(_ input: inout Input) throws(Failure) -> ISO.`8601`.RecurringInterval {
        guard input.advance(past: .R) else { throw .expectedR }
        let repetitions = try Self.repetitions(&input)
        guard input.advance(past: .slash) else { throw .expectedSlash }
        let interval: ISO.`8601`.Interval
        do throws(__IntervalParserError) {
            interval = try ISO.`8601`.Interval.Parser<Input>().parse(&input)
        } catch {
            throw .intervalError(error)
        }
        let count: Cardinal?
        if let repetitions {
            guard let value = UInt(exactly: repetitions) else {
                throw .recurringInterval(.negativeRepetitions(repetitions))
            }
            count = Cardinal(value)
        } else {
            count = nil
        }
        do throws(ISO.`8601`.RecurringInterval.Error) {
            return try ISO.`8601`.RecurringInterval(repetitions: count, interval: interval)
        } catch {
            throw .recurringInterval(error)
        }
    }
}

extension ISO.`8601`.RecurringInterval.Parser {

    @usableFromInline
    static func repetitions(_ input: inout Input) throws(Failure) -> Int? {
        guard input.upcoming()?.isDigit == true else { return nil }
        do throws(ASCII.Decimal.Error) {
            return try ASCII.Decimal.Parser<Input, Int>().parse(&input)
        } catch {
            throw error == .overflow ? .overflow : .expectedSlash
        }
    }
}

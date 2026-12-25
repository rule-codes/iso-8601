public import ASCII
public import ASCII_Grammar
public import Byte
public import Cursor
import Parser

extension ISO.`8601`.`1`.OrdinalDate {

    public struct Parse<Input: Cursor.`Protocol`>: Sendable
    where Input.Element == Byte, Input.Failure == Never {

        @inlinable
        public init() {}
    }
}

extension ISO.`8601`.`1`.OrdinalDate.Parse: Parsing {

    public typealias Failure = __ISO8601ParseError

    @inlinable
    public func parse(_ input: inout Input) throws(Failure) -> Output {
        let year = try ISO.`8601`.`1`.Digits<Input>(count: 4).parse(&input)
        _ = input.advance(past: .hyphen)
        let day = try ISO.`8601`.`1`.Digits<Input>(count: 3).parse(&input)
        guard (1...366).contains(day) else { throw .invalidDay(day) }
        return Output(year: year, day: day)
    }
}

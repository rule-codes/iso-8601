public import ASCII
public import ASCII_Grammar
public import Byte
public import Cursor
import Parser

extension ISO.`8601`.`1`.Timezone.Offset {

    public struct Parse<Input: Cursor.`Protocol`>: Sendable
    where Input.Element == Byte, Input.Failure == Never {

        @inlinable
        public init() {}
    }
}

extension ISO.`8601`.`1`.Timezone.Offset.Parse: Parsing {

    public typealias Failure = __ISO8601ParseError

    @inlinable
    public func parse(_ input: inout Input) throws(Failure) -> Output {
        guard !input.advance(past: .Z) else { return Output(totalSeconds: 0) }
        let sign =
            if input.advance(past: .plus) { 1 } else if input.advance(past: .hyphen) { -1 } else {
                throw .expected(.Z)
            }
        let hour = try ISO.`8601`.`1`.Digits<Input>(count: 2).parse(&input)
        let minute =
            if input.advance(past: .colon) || input.upcoming()?.isDigit == true {
                try ISO.`8601`.`1`.Digits<Input>(count: 2).parse(&input)
            } else { 0 }
        guard minute <= 59 else { throw .invalidMinute(minute) }
        return Output(totalSeconds: sign * (hour * 3_600 + minute * 60))
    }
}

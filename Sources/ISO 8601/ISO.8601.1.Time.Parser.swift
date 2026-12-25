import ASCII
import ASCII_Grammar
import Byte
import Cursor

extension ISO.`8601`.`1`.Time {

    public enum Parser {}
}

extension ISO.`8601`.`1`.Time.Parser {

    public static func parse(_ value: String) throws(Error) -> ISO.`8601`.`1`.Time {
        var input = ISO.`8601`.`1`.Text(value)
        let clock: Clock
        do throws(__ISO8601ParseError) {
            clock = try Self.clock(&input)
        } catch {
            throw .syntax(error)
        }
        let offset = try Self.offset(&input)
        guard input.isEmpty else { throw .unexpectedTrailingInput }
        do throws(ISO.`8601`.`1`.Time.Error) {
            return try ISO.`8601`.`1`.Time(
                hour: clock.hour,
                minute: clock.minute,
                second: clock.second,
                nanoseconds: clock.nanoseconds,
                offset: offset
            )
        } catch {
            throw .time(error)
        }
    }
}

extension ISO.`8601`.`1`.Time.Parser {

    private typealias Clock = (hour: Int, minute: Int?, second: Int?, nanoseconds: Int)

    private static func clock(_ input: inout ISO.`8601`.`1`.Text) throws(__ISO8601ParseError) -> Clock {
        let hour = try ISO.`8601`.`1`.Digits<ISO.`8601`.`1`.Text>(count: 2).parse(&input)
        let extended = input.advance(past: .colon)
        guard extended || input.upcoming()?.isDigit == true else { return (hour, nil, nil, 0) }
        let minute = try ISO.`8601`.`1`.Digits<ISO.`8601`.`1`.Text>(count: 2).parse(&input)
        guard extended ? input.advance(past: .colon) : input.upcoming()?.isDigit == true else {
            return (hour, minute, nil, 0)
        }
        let second = try ISO.`8601`.`1`.Digits<ISO.`8601`.`1`.Text>(count: 2).parse(&input)
        return (hour, minute, second, input.nanosecondFraction() ?? 0)
    }

    private static func offset(_ input: inout ISO.`8601`.`1`.Text) throws(Error) -> ISO.`8601`.`1`.Timezone.Offset? {
        guard !input.isEmpty else { return nil }
        let parsed: ISO.`8601`.`1`.Timezone.Offset.Parse<ISO.`8601`.`1`.Text>.Output
        do throws(__ISO8601ParseError) {
            parsed = try ISO.`8601`.`1`.Timezone.Offset.Parse<ISO.`8601`.`1`.Text>().parse(&input)
        } catch {
            throw .syntax(error)
        }
        do throws(ISO.`8601`.`1`.Timezone.Offset.Error) {
            return try ISO.`8601`.`1`.Timezone.Offset(seconds: parsed.totalSeconds)
        } catch {
            throw .offset(error)
        }
    }
}

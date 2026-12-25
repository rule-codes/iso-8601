import ASCII
public import ASCII_Grammar
public import Byte
public import Cursor

extension Cursor.`Protocol` where Element == Byte, Failure == Never {

    @usableFromInline
    mutating func decimalDigit() -> Int? {
        guard let code = upcoming(), code.isDigit else { return nil }
        _ = next()
        return Int(code.underlying &- ASCII.Code.`0`.underlying)
    }

    @usableFromInline
    mutating func nanosecondFraction() -> Int? {
        guard advance(past: .period) || advance(past: .comma) else { return nil }
        var nanoseconds = 0
        var unit = 100_000_000
        while let digit = decimalDigit() {
            nanoseconds += digit * unit
            unit /= 10
        }
        return nanoseconds
    }
}

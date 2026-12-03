public import Time

extension ISO.`8601`.CalendarDate {

    /// The calendar date at `instant` on a clock that is `zone` ahead of UTC.
    ///
    /// The offset may have any number of seconds, so local mean time offsets work too.
    public init(_ instant: Time.Instant, in zone: Time.Zone) throws(Error) {
        let days = try Self.daysSinceUnixEpoch(instant, in: zone)
        try self.init(daysSinceUnixEpoch: days)
    }

    /// The calendar date at `instant` in the time zone that `rule` describes.
    ///
    /// The rule gives the offset that is in effect at `instant`. To get today's date, pass the
    /// current instant and the local rule.
    public init(_ instant: Time.Instant, in rule: Time.Zone.Rule) throws(Error) {
        let days = try Self.daysSinceUnixEpoch(instant, in: rule.offset(at: instant))
        try self.init(daysSinceUnixEpoch: days)
    }

    /// The number of local days from 1970-01-01 to `instant`, counting a day from local midnight.
    private static func daysSinceUnixEpoch(_ instant: Time.Instant, in zone: Time.Zone) throws(Error) -> Int {
        let seconds = Int128(instant.secondsSinceUnixEpoch)
        guard let offset = Int(exactly: zone.offset) else {
            throw .daysSinceUnixEpochOutOfRange(Int(clamping: seconds / 86_400))
        }
        let local = seconds + Int128(offset)
        let remainder = (local % 86_400 + 86_400) % 86_400
        return Int(clamping: (local - remainder) / 86_400)
    }
}

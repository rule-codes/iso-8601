public import Time

extension ISO.`8601`.`1`.CalendarDate {

    public init(_ instant: Time.Instant, in zone: Time.Zone) throws(Error) {
        let days = try Self.daysSinceUnixEpoch(instant, in: zone)
        try self.init(daysSinceUnixEpoch: days)
    }

    public init(_ instant: Time.Instant, in rule: Time.Zone.Rule) throws(Error) {
        let days = try Self.daysSinceUnixEpoch(instant, in: rule.offset(at: instant))
        try self.init(daysSinceUnixEpoch: days)
    }

    private static func daysSinceUnixEpoch(_ instant: Time.Instant, in zone: Time.Zone) throws(Error) -> Int {
        let seconds = Int128(instant.seconds)
        guard let offset = Int(exactly: zone.offset) else {
            throw .daysSinceUnixEpochOutOfRange(Int(clamping: seconds / 86_400))
        }
        let local = seconds + Int128(offset)
        let remainder = (local % 86_400 + 86_400) % 86_400
        return Int(clamping: (local - remainder) / 86_400)
    }
}

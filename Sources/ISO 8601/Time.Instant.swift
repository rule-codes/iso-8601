public import Time

extension Time.Instant {

    public init(_ date: ISO.`8601`.`1`.CalendarDate, in rule: Time.Zone.Rule) throws(Time.Instant.Error) {
        let local = Time.Instant(secondsSinceUnixEpoch: Int64(date.daysSinceUnixEpoch) * 86_400)
        self = try rule.instant(local: local, ambiguous: .earlier, skipped: .later)
    }
}

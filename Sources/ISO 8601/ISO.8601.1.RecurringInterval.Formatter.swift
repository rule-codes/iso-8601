extension ISO.`8601`.`1`.RecurringInterval {

    public enum Formatter {}
}

extension ISO.`8601`.`1`.RecurringInterval.Formatter {

    public static func format(_ value: ISO.`8601`.`1`.RecurringInterval) -> String {
        let prefix: String
        prefix =
            if let reps = value.repetitions {
                "R\(reps)"
            } else {
                "R"
            }

        let intervalStr = ISO.`8601`.`1`.Interval.Formatter.format(value.interval)
        return "\(prefix)/\(intervalStr)"
    }
}

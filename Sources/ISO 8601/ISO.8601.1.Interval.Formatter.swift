extension ISO.`8601`.`1`.Interval {

    public enum Formatter {}
}

extension ISO.`8601`.`1`.Interval.Formatter {

    public static func format(_ value: ISO.`8601`.`1`.Interval) -> String {
        switch value {
        case .startEnd(let start, let end):
            let startStr = start.description
            let endStr = end.description
            return "\(startStr)/\(endStr)"

        case .duration(let duration):
            return duration.description

        case .startDuration(let start, let duration):
            let startStr = start.description
            let durationStr = duration.description
            return "\(startStr)/\(durationStr)"

        case .durationEnd(let duration, let end):
            let durationStr = duration.description
            let endStr = end.description
            return "\(durationStr)/\(endStr)"
        }
    }
}

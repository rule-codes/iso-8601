extension ISO.`8601`.`1`.CalendarDate.Reduced {

    public enum Precision: String, Sendable, Hashable, CaseIterable {
        case day
        case month
        case year
    }
}

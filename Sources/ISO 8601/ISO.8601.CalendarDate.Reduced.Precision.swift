extension ISO.`8601`.CalendarDate.Reduced {

    public enum Precision: String, Sendable, Hashable, CaseIterable {
        case day
        case month
        case year
    }
}

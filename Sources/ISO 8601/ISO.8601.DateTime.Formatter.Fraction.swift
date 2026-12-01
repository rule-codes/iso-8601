extension ISO.`8601`.DateTime.Formatter {

    /// How the decimal fraction of the second is written (ISO 8601-1, 3.2.7 and 4.2.2.4).
    public enum Fraction: Sendable, Equatable {
        /// As many digits as the nanoseconds need, trailing zeros dropped; none for a whole second.
        case trimmed
        /// Exactly this many digits (at most nine), zeros kept, truncated toward the earlier instant.
        ///
        /// With a fixed width, UTC and the extended format, text order is instant order.
        case digits(Int)
    }
}

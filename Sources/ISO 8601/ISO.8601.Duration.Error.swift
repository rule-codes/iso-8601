extension ISO.`8601`.Duration {

    public enum Error: Swift::Error, Equatable {

        case nanosecondsOutOfRange(Int)
    }
}

extension ISO.`8601`.Duration.Error: Swift.Hashable {}

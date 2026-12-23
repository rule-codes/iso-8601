import Byte
import Cursor

extension ISO.`8601`.`1` {

    struct Text {

        private var rest: Substring.UTF8View

        init(_ string: String) {
            self.rest = Substring(string).utf8
        }
    }
}

extension ISO.`8601`.`1`.Text {

    var isEmpty: Bool { rest.isEmpty }
}

extension ISO.`8601`.`1`.Text: Cursor.`Protocol` {

    typealias Failure = Never

    var checkpoint: Substring.UTF8View.Checkpoint { rest.checkpoint }

    mutating func seek(to checkpoint: Substring.UTF8View.Checkpoint) {
        rest.seek(to: checkpoint)
    }

    mutating func next() -> Byte? {
        rest.popFirst().map(Byte.init(bitPattern:))
    }
}

extension Slug.Fold.Decomposition {
    struct Marks {
        private var inline = InlineArray<32, Unicode.Scalar>(repeating: "\u{0}")
        private var count = 0
        private var spilled: [Unicode.Scalar] = []
    }
}

extension Slug.Fold.Decomposition.Marks {
    mutating func insert(_ mark: Unicode.Scalar) {
        let order = mark.properties.canonicalCombiningClass
        if spilled.isEmpty, count < inline.count {
            var position = count
            while position > 0, inline[position - 1].properties.canonicalCombiningClass > order {
                inline[position] = inline[position - 1]
                position -= 1
            }
            inline[position] = mark
            count += 1
            return
        }
        if spilled.isEmpty {
            spilled.reserveCapacity(count * 2)
            for index in 0..<count { spilled.append(inline[index]) }
        }
        var position = spilled.count
        while position > 0, spilled[position - 1].properties.canonicalCombiningClass > order {
            position -= 1
        }
        spilled.insert(mark, at: position)
    }

    mutating func flush(_ body: (Unicode.Scalar) -> Void) {
        if spilled.isEmpty {
            for index in 0..<count { body(inline[index]) }
        } else {
            for mark in spilled { body(mark) }
            spilled.removeAll(keepingCapacity: true)
        }
        count = 0
    }
}

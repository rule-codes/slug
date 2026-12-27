extension Slug.Fold.Decomposition {
    struct Marks {
        private var inline = InlineArray<32, Unicode.Scalar>(repeating: "\u{0}")
        private var count = 0
        private var spilled: [Unicode.Scalar] = []
    }
}

extension Slug.Fold.Decomposition.Marks {
    mutating func insert(_ mark: Unicode.Scalar) {
        if count >= 0, count < inline.count {
            inline[count] = mark
            count += 1
        } else {
            if spilled.isEmpty { spilled.reserveCapacity(2 * inline.count) }
            spilled.append(mark)
        }
    }

    mutating func flush(_ body: (Unicode.Scalar) -> Void) {
        guard count > 0 else { return }
        if count == 1 {
            body(inline[0])
            count = 0
            return
        }
        var order = Unicode.CanonicalCombiningClass.notReordered
        while true {
            var next: Unicode.CanonicalCombiningClass?
            each { mark in
                let own = mark.properties.canonicalCombiningClass
                if own > order {
                    next = min(own, next ?? own)
                } else if own == order {
                    body(mark)
                }
            }
            guard let next else { break }
            order = next
        }
        count = 0
        spilled.removeAll(keepingCapacity: true)
    }

    private func each(_ body: (Unicode.Scalar) -> Void) {
        for index in inline.indices {
            guard index < count else { return }
            body(inline[index])
        }
        for mark in spilled { body(mark) }
    }
}

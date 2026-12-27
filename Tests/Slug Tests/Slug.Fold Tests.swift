import Testing

@testable import Slug

extension Slug.Fold {
    @Suite struct Test {}
}

extension Slug.Fold.Test {
    @Suite struct Unit {}
    @Suite struct `Edge Case` {}
}

extension Slug.Fold.Decomposition {
    static func canonical(_ text: String) -> [Unicode.Scalar] {
        var scalars: [Unicode.Scalar] = []
        canonical(text) { scalars.append($0) }
        return scalars
    }
}

extension Slug.Fold.Test.Unit {
    @Test func `text is lowercased`() {
        #expect(Slug.Fold("Hello WORLD").description == "hello world")
        #expect(Slug.Fold("ΑΒΓ").description == "αβγ")
    }

    @Test func `nonspacing marks are dropped`() {
        #expect(Slug.Fold("Crème Brûlée & Co.").description == "creme brulee & co.")
        #expect(Slug.Fold("e\u{301}").description == "e")
        #expect(Slug.Fold("Đà Nẵng").description == "da nang")
    }

    @Test func `letters that do not decompose give plain ones`() {
        #expect(Slug.Fold("Straße").description == "strasse")
        #expect(Slug.Fold("STRAẞE").description == "strasse")
        #expect(Slug.Fold("Ærø Øl").description == "aero ol")
        #expect(Slug.Fold("Łódź").description == "lodz")
        #expect(Slug.Fold("Þór œuvre").description == "thor oeuvre")
        #expect(Slug.Fold("Ǿ").description == "o")
    }

    @Test func `whitespace runs become one space`() {
        #expect(Slug.Fold("  a \t\n b\u{A0}\u{2003}c  ").description == "a b c")
        #expect(Slug.Fold(" \n ").description.isEmpty)
    }

    @Test func `folding twice gives the same as folding once`() {
        let changed = (Slug.Test.labels + Slug.Test.scalars).filter { text in
            let once = Slug.Fold(text)
            return Slug.Fold(once.description) != once
        }
        #expect(changed.isEmpty)
    }

    @Test func `canonically equal texts fold alike`() {
        #expect(Slug.Fold("\u{E9}") == Slug.Fold("e\u{301}"))
        #expect(Slug.Fold("\u{1E69}") == Slug.Fold("s\u{307}\u{323}"))
        #expect(Slug.Fold("\u{D55C}") == Slug.Fold("\u{1112}\u{1161}\u{11AB}"))
        #expect(Slug.Fold("\u{212B}") == Slug.Fold("\u{C5}"))
    }

    private func scalars(_ text: String) -> [Unicode.Scalar] { Array(text.unicodeScalars) }

    @Test func `every decomposition equals its scalar and is whole`() {
        let broken = Slug.Fold.Decomposition.table.filter { scalar, decomposed in
            String(scalar) != decomposed
                || Slug.Fold.Decomposition.canonical(decomposed) != scalars(decomposed)
                || Slug.Fold.Decomposition.canonical(String(scalar)) != scalars(decomposed)
        }
        #expect(broken.isEmpty)
        #expect(Slug.Fold.Decomposition.table.count == 2081)
    }

    @Test func `every plain letter is reached and is plain`() {
        let broken = Slug.Fold.plain.filter { scalar, plain in
            Slug.Fold(String(scalar)).description != plain
                || !plain.utf8.allSatisfy { (0x61...0x7A).contains($0) }
        }
        #expect(broken.isEmpty)
    }
}

extension Slug.Fold.Test.`Edge Case` {
    @Test func `marks are put in canonical order`() {
        let scalars = Slug.Fold.Decomposition.canonical("a\u{301}\u{323}\u{5B0}")
        #expect(scalars == ["a", "\u{5B0}", "\u{323}", "\u{301}"])
    }

    @Test func `marks that a starter decomposes into are put in canonical order`() {
        #expect(Slug.Fold.Decomposition.canonical("\u{341}\u{F73}") == ["\u{F71}", "\u{F72}", "\u{301}"])
        #expect(Slug.Fold.Decomposition.canonical("\u{A92D}\u{F81}") == ["\u{F71}", "\u{F80}", "\u{A92D}"])
        #expect(
            Slug.Fold.Decomposition.canonical("\u{E39}\u{1AB3}\u{F73}") == ["\u{E39}", "\u{F71}", "\u{F72}", "\u{1AB3}"]
        )
    }

    @Test func `a run of marks longer than the inline storage is put in canonical order`() {
        let acute = String(repeating: "\u{301}", count: 40)
        let below = String(repeating: "\u{323}", count: 40)
        let scalars = Slug.Fold.Decomposition.canonical("a" + acute + below + "b\u{301}\u{323}")
        let expected: [Unicode.Scalar] =
            ["a"] + Array(repeating: "\u{323}", count: 40) + Array(repeating: "\u{301}", count: 40)
            + ["b", "\u{323}", "\u{301}"]
        #expect(scalars == expected)
    }

    @Test func `two long runs of marks each keep their own marks`() {
        let first = String(repeating: "\u{301}", count: 40)
        let second = String(repeating: "\u{323}", count: 40)
        let expected: [Unicode.Scalar] =
            ["a"] + Array(repeating: "\u{301}", count: 40) + ["b"] + Array(repeating: "\u{323}", count: 40)
        #expect(Slug.Fold.Decomposition.canonical("a" + first + "b" + second) == expected)
    }

    @Test(arguments: [2, 31, 32, 33, 34, 100, 800])
    func `marks of many classes are put in the order of their classes, equal ones as they came`(length: Int) {
        let every = (UInt32(0x300)...0x36F).compactMap(Unicode.Scalar.init)
            .filter { $0.properties.canonicalCombiningClass != .notReordered && Slug.Fold.Decomposition.table[$0] == nil }
        let marks = (0..<length).map { every[$0 * 37 % every.count] }
        let ordered = marks.enumerated().sorted {
            ($0.element.properties.canonicalCombiningClass, $0.offset) < ($1.element.properties.canonicalCombiningClass, $1.offset)
        }
        var text = "a"
        text.unicodeScalars.append(contentsOf: marks)
        #expect(Slug.Fold.Decomposition.canonical(text) == ["a"] + ordered.map(\.element))
    }

    @Test func `hangul syllables decompose`() {
        #expect(Slug.Fold.Decomposition.canonical("\u{AC00}\u{D7A3}") == ["\u{1100}", "\u{1161}", "\u{1112}", "\u{1175}", "\u{11C2}"])
    }

    @Test func `mark after whitespace does not keep the space apart`() {
        #expect(Slug.Fold("a \u{301} b").description == "a b")
    }

    @Test func `capital dotted i gives plain i`() {
        #expect(Slug.Fold("İ").description == "i")
    }

    @Test func `a fold is not a normalization form`() {
        #expect(Slug.Fold("\u{D55C}").description == "\u{1112}\u{1161}\u{11AB}")
        #expect(Slug.Fold("\u{FF21}").description == "\u{FF41}")
        #expect(Slug.Fold("\u{FB03}\u{133}\u{17F}").description == "ffiijs")
    }

    @Test func `nonspacing marks are dropped in every script, vowels written as marks included`() {
        #expect(Slug.Fold("\u{643}\u{64E}\u{62A}\u{64E}\u{628}\u{64E}").description == "\u{643}\u{62A}\u{628}")
        #expect(Slug.Fold("\u{5E9}\u{5B8}\u{5C1}\u{5DC}\u{5D5}\u{5B9}\u{5DD}").description == "\u{5E9}\u{5DC}\u{5D5}\u{5DD}")
        #expect(Slug.Fold("\u{915}\u{941}\u{91B}").description == "\u{915}\u{91B}")
        #expect(Slug.Fold("\u{E01}\u{E34}\u{E19}").description == "\u{E01}\u{E19}")
    }
}

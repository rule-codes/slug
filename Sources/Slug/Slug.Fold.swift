extension Slug {
    @frozen public struct Fold: Hashable, Sendable, CustomStringConvertible {
        public let description: String

        public init(_ text: some StringProtocol) {
            var folded = ""
            var space = false
            Decomposition.canonical(text) { decomposed in
                for scalar in decomposed.properties.lowercaseMapping.unicodeScalars {
                    if scalar.properties.generalCategory == .nonspacingMark { continue }
                    if scalar.properties.isWhitespace {
                        space = true
                        continue
                    }
                    if space, !folded.isEmpty { folded.append(" ") }
                    space = false
                    if let plain = Fold.plain[scalar] {
                        folded.append(plain)
                    } else {
                        folded.unicodeScalars.append(scalar)
                    }
                }
            }
            self.description = folded
        }
    }
}

extension Slug.Fold {
    static let plain: [Unicode.Scalar: String] = [
        "\u{DF}": "ss",
        "\u{E6}": "ae",
        "\u{F0}": "d",
        "\u{F8}": "o",
        "\u{FE}": "th",
        "\u{111}": "d",
        "\u{127}": "h",
        "\u{131}": "i",
        "\u{133}": "ij",
        "\u{138}": "k",
        "\u{140}": "l",
        "\u{142}": "l",
        "\u{149}": "n",
        "\u{14B}": "ng",
        "\u{153}": "oe",
        "\u{167}": "t",
        "\u{17F}": "s",
        "\u{180}": "b",
        "\u{192}": "f",
        "\u{19A}": "l",
        "\u{1B6}": "z",
        "\u{1E5}": "g",
        "\u{237}": "j",
        "\u{23C}": "c",
        "\u{247}": "e",
        "\u{249}": "j",
        "\u{24D}": "r",
        "\u{24F}": "y",
        "\u{268}": "i",
        "\u{275}": "o",
        "\u{289}": "u",
        "\u{1D7D}": "p",
        "\u{2C65}": "a",
        "\u{2C66}": "t",
        "\u{A741}": "k",
        "\u{FB00}": "ff",
        "\u{FB01}": "fi",
        "\u{FB02}": "fl",
        "\u{FB03}": "ffi",
        "\u{FB04}": "ffl",
        "\u{FB05}": "st",
        "\u{FB06}": "st",
    ]
}

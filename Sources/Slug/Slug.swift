@frozen public struct Slug: Hashable, LosslessStringConvertible, Sendable {
    public let description: String

    public init?(_ description: String) {
        guard Slug.accepts(description) else { return nil }
        self.description = description
    }

    private init(accepted description: String) {
        self.description = description
    }
}

extension Slug {
    public init?(label: some StringProtocol) {
        var text = ""
        var gap = false
        var units = Substring(Fold(label).description).utf8
        while let unit = units.first {
            if unit == 0xE2, units.starts(with: "\u{2019}".utf8) {
                units = units.dropFirst(3)
                continue
            }
            units = units.dropFirst()
            switch unit {
            case 0x2E, 0x27:
                continue

            case 0x61...0x7A, 0x30...0x39:
                if gap, !text.isEmpty { text.append("-") }
                gap = false
                text.append(Character(Unicode.Scalar(unit)))

            default:
                gap = true
            }
        }
        guard !text.isEmpty else { return nil }
        self.init(accepted: text)
    }

    public init(label: some StringProtocol, fallback: Slug) {
        self = Slug(label: label) ?? fallback
    }

    public func avoiding(_ taken: Set<Slug>) -> Slug {
        guard taken.contains(self) else { return self }
        var number = 2
        var candidate = Slug(accepted: "\(description)-\(number)")
        while taken.contains(candidate) {
            number += 1
            candidate = Slug(accepted: "\(description)-\(number)")
        }
        return candidate
    }

    private static func accepts(_ text: String) -> Bool {
        var previous: UInt8 = 0x2D
        for unit in text.utf8 {
            switch unit {
            case 0x61...0x7A, 0x30...0x39:
                break

            case 0x2D where previous != 0x2D:
                break

            default:
                return false
            }
            previous = unit
        }
        return previous != 0x2D
    }
}

import Slug
import Testing

extension Slug {
    @Suite struct Test {}
}

extension Slug.Test {
    @Suite struct Unit {}
    @Suite struct `Edge Case` {}

    static let labels: [String] = [
        "Crème Brûlée & Co.",
        "St. John's",
        "L\u{2019}été",
        "  Hello,   World!  ",
        "Straße nach Ærø",
        "Łódź / Đà Nẵng",
        "İstanbul",
        "ΑΒΓ abc",
        "한글 text",
        "a\u{20DD}b",
        "--a--b--",
        "a.b.c",
        "...",
        "100% Swift",
        "x\u{301}\u{323}y",
        "\u{FB01}n\u{FB02}",
        "tab\tand\nline",
        "Привет",
        "",
    ]

    static var scalars: [String] {
        (UInt32(0)...0x10FFFF).compactMap(Unicode.Scalar.init).map { "a\($0)b \($0)" }
    }
}

extension Slug.Test.Unit {
    @Test func `text of a slug makes that slug`() {
        for text in ["a", "0", "creme-brulee-co", "a-2", "x1-y2-z3"] {
            #expect(Slug(text)?.description == text)
        }
    }

    @Test func `text that breaks the rules fails`() {
        for text in ["", "A", "a b", "é", "a_b", "a.b", "-", "-a", "a-", "a--b", "a\n"] {
            #expect(Slug(text) == nil)
        }
    }

    @Test func `label gives its slug`() {
        #expect(Slug(label: "Crème Brûlée & Co.")?.description == "creme-brulee-co")
        #expect(Slug(label: "  Hello,   World!  ")?.description == "hello-world")
        #expect(Slug(label: "Straße nach Ærø")?.description == "strasse-nach-aero")
        #expect(Slug(label: "Łódź / Đà Nẵng")?.description == "lodz-da-nang")
        #expect(Slug(label: "100% Swift")?.description == "100-swift")
    }

    @Test func `full stop and apostrophe are dropped`() {
        #expect(Slug(label: "St. John's")?.description == "st-johns")
        #expect(Slug(label: "L\u{2019}été")?.description == "lete")
        #expect(Slug(label: "a.b.c")?.description == "abc")
    }

    @Test func `every other punctuation mark splits the slug, a left quotation mark included`() {
        for mark in ["\u{2018}", "\u{201D}", "\u{2013}", "_", "/", ":", "`", "{", "@", "["] {
            #expect(Slug(label: "a\(mark)b")?.description == "a-b")
        }
    }

    @Test func `label that leaves nothing gives the fallback`() throws {
        let fallback = try #require(Slug("untitled"))
        for label in ["", "   ", "...", "'\u{2019}", "&/!", "Привет"] {
            #expect(Slug(label: label) == nil)
            #expect(Slug(label: label, fallback: fallback) == fallback)
        }
        #expect(Slug(label: "Name", fallback: fallback).description == "name")
    }

    @Test func `free slug stays`() throws {
        let name = try #require(Slug("name"))
        let other = try #require(Slug("other"))
        #expect(name.avoiding([]) == name)
        #expect(name.avoiding([other]) == name)
    }

    @Test func `taken slug gives the first free number`() throws {
        let name = try #require(Slug("name"))
        let second = try #require(Slug("name-2"))
        let third = try #require(Slug("name-3"))
        let fifth = try #require(Slug("name-5"))
        #expect(name.avoiding([name]) == second)
        #expect(name.avoiding([name, second]) == third)
        #expect(name.avoiding([name, third]) == second)
        #expect(name.avoiding([name, second, third, fifth]).description == "name-4")
        #expect(second.avoiding([second]).description == "name-2-2")
    }

    @Test func `slug of a label is a valid slug`() {
        let broken = (Slug.Test.labels + Slug.Test.scalars).filter { label in
            guard let slug = Slug(label: label) else { return false }
            return Slug(slug.description) != slug
        }
        #expect(broken.isEmpty)
    }

    @Test func `slug of the text of a slug is that slug`() {
        let changed = (Slug.Test.labels + Slug.Test.scalars).filter { label in
            guard let slug = Slug(label: label) else { return false }
            return Slug(label: slug.description) != slug
        }
        #expect(changed.isEmpty)
    }
}

extension Slug.Test.`Edge Case` {
    @Test func `mark that is not nonspacing splits the slug`() {
        #expect(Slug(label: "a\u{20DD}b")?.description == "a-b")
    }

    @Test func `hyphens at the ends and in runs are dropped`() {
        #expect(Slug(label: "--a--b--")?.description == "a-b")
    }

    @Test func `capital dotted i gives plain i`() {
        #expect(Slug(label: "İstanbul")?.description == "istanbul")
    }
}

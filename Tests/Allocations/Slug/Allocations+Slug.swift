#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Slug
    import Testing

    extension Allocations {
        static let label = "Ærø Straße"
        static let fallback = Slug("page")!
        static let taken: Set<Slug> = [Slug("page")!, Slug("page-2")!]

        @Test
        func `Slug.init(label:)`() {
            Self.record("Slug.init(label:)", expected: 3) { Benchmark.consume(Slug(label: Self.label)) }
        }

        @Test
        func `Slug.init(label:fallback:)`() {
            Self.record("Slug.init(label:fallback:)", expected: 3) {
                Benchmark.consume(Slug(label: Self.label, fallback: Self.fallback))
            }
        }

        @Test
        func `Slug.Fold.init(_:)`() {
            Self.record("Slug.Fold.init(_:)", expected: 3) { Benchmark.consume(Slug.Fold(Self.label)) }
        }

        @Test
        func `Slug.avoiding(_:)`() {
            Self.record("Slug.avoiding(_:)", expected: 0) { Benchmark.consume(Self.fallback.avoiding(Self.taken)) }
        }
    }
#endif

# slug

Use this package when a text must become a short name in an address, such as the last part of a URL, or when two texts must match in a search although they differ in case, accents or spacing. Start from `Slug`. `Slug("creme-brulee-co")` takes text that is a slug already and gives `nil` for any other text. `Slug(label: "Crème Brûlée & Co.")` makes a slug from any text and gives `nil` when the text leaves nothing, as text in a script other than Latin does; `Slug(label:fallback:)` gives the fallback instead. `slug.avoiding(taken)` gives the slug, or the first free one of `name-2`, `name-3`, and so on. `Slug.Fold` is the folded form of a text: compare two folds with `==`, or search in `description`. A slug is made from the fold, so a search and an address agree on what the same text is.

## Laws

- A `Slug` holds only `a`–`z`, `0`–`9` and `-`. It is not empty, has no `-` at the start or the end, and has no two `-` in a row. Without the last two rules, the slug of a slug's own text would not be that slug.
- The slug of a label is always a valid `Slug`, and the slug of a slug's own text is that slug.
- Folding a fold changes nothing. Canonically equivalent texts give the same fold.
- A fold is not a normalization form. It decomposes canonically and does not compose again, so a Hangul syllable becomes its jamo. Compatibility variants stay: a full-width `Ａ` does not become `a`. The only exceptions are the Latin ligatures `ﬀ` to `ﬆ`, `ĳ`, `ŀ`, `ŉ` and `ſ`, which are in the table of plain letters.
- Folding drops every nonspacing mark, in every script. In scripts that write vowels as nonspacing marks, such as Arabic, Hebrew, Devanagari and Thai, the fold loses those vowels.
- Folding does not depend on a locale. `İ` and `I` both give `i`, also for Turkish text.
- `avoiding` reads the taken slugs only; it reserves nothing. Two callers with the same set get the same slug.
- Folding is a guest here. It is a wider idea than a slug, and no Institute package owned it when this package was made, so it lives in `Slug.Fold` until a package claims it. `Slug.Fold` and `Slug.Fold.Decomposition` use nothing else from this package and can move as they are; `Slug.init(label:)` is the only code that uses them.
- `Slug.Fold.Decomposition` is Normalization Form D of Unicode Standard Annex #15, with a table made from the Unicode Character Database. It is here because the standard library has no public normalization. It puts marks in canonical order also where the standard library does not: for a character with no combining class that decomposes into marks, such as U+0F73.

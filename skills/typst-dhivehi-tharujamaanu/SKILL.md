---
name: typst-dhivehi-tharujamaanu
description: >-
  Best practices for typesetting Dhivehi (Thaana) documents in Typst using the
  Tharujamaanu font: Dhivehi-first preamble, U+FDF2 (ﷲ) and Arabic script-run
  handling, vertical line-box metrics for Thaana fili, context-aware latn locl
  punctuation handling, bidi-safe LTR percentage formatting, and helper
  functions for embedded Arabic, Quranic, and English runs. Use when creating,
  styling, or debugging Dhivehi Typst documents set in Tharujamaanu.
---

# Typst Dhivehi (Tharujamaanu) Typography

Use this skill for Dhivehi-first Typst documents (`lang: "dv"`, `dir: rtl`) set
in the **Tharujamaanu** font.

## 1. Recommended Dhivehi-First Preamble

Drop this baseline setup at the top of a Dhivehi document (rule order matters —
see sections below for the reasoning behind each line):

```typst
#set text(
  font: "Tharujamaanu",
  size: 12pt,
  lang: "dv",
  script: "thaa",
  dir: rtl,
  top-edge: 0.85em,
  bottom-edge: -0.35em,
)
#set par(leading: 0.35em, spacing: 0.5em, justify: false)

// 1. Arabic runs of 2+ chars -> Arabic script (joining + attached U+FDF2 without Alif)
#show regex("(?:\p{Script=Arabic}\p{M}*){2,}"): set text(script: "arab", lang: "ar")

// 2. Embedded Latin words -> Latin script (restores kerning and fi/fl ligatures)
#show regex("\p{Script=Latin}+(?:\s+\p{Script=Latin}+)*"): set text(script: "latn", lang: "en")

// 3. Context-aware Latin locl punctuation adjacent to Latin/digits (all 17 locl glyphs)
#let _latin = "[\p{Latin}\p{Nd}]+"
#let _punct = "[-–—!.,:;?‘’“”'\"#…]+"
#show regex(
  "(?:" + _punct + ")?" + _latin + "(?:" + _punct + _latin + ")+%?(?:" + _punct + "(?:\s|$))?" +
  "|" +
  _latin + _punct + "(?:\s|$)" +
  "|" +
  _punct + _latin + "%?"
): it => {
  show regex(_punct): set text(script: "latn")
  it
}

// 4. Bidi-isolated LTR percentages (MUST come after rule 3 so % runs inside matched spans)
#show regex("\d+(?:\.\d+)?%"): it => box(text(dir: ltr, it))
```

## 2. Font Family, Weights & Optional Fallbacks

- **Use `"Tharujamaanu"`**, not `"Tharujamaanu ID"`. `Tharujamaanu ID` is an
  InDesign-specific build with its `locl` feature stripped to work around
  InDesign's `U+FDF2` handling; Typst does not need it and loses `locl`
  punctuation alignment if you use it.
- **Available weights:** `300` (Light), `400` (Regular), and `600` (Semibold).
  There is no `700` weight and no italic face: `*strong*` snaps cleanly to
  `600`, while `_emph_` stays upright.
- **Coverage & optional fallbacks:** Tharujamaanu covers Thaana, Latin, and
  basic Arabic (its Arabic glyphs derive from **KFGQPC Uthman Taha Naskh**), so
  no fallback font is required for standard Dhivehi documents. When a document
  needs dedicated Quranic or extended Arabic typography, suggested companion
  fonts are `"KFGQPC Uthmanic Script Hafs"` (installed on some systems as
  `"KFGQPC HAFS Uthmanic Script"` — verify with `typst fonts`) and
  `"KFGQPC Uthman Taha Naskh"`.

## 3. `U+FDF2` (`ﷲ`) & Embedded Arabic Runs

Because of a Unicode specification ambiguity, `U+FDF2` (`ﷲ`) carries different
semantic forms by script:

- Under **Thaana** (`script: "thaa"`): *alif + laam + laam + haa* (`الله`) —
  required for Dhivehi (`ﷲ ގެ`, `މާތް ﷲ`) and standalone Arabic (`بسم ﷲ`,
  `عبد ﷲ`).
- Under **Arabic** (`script: "arab"`): *laam + laam + haa* (`لله`, no Alif) —
  required when attached to a preceding Arabic letter (`لﷲ` → `لله`,
  `باﷲ` → `بالله`).

**Why `script: "thaa"` must be set globally (with Arabic and Latin `show` rules):**

1. Under Typst's default `script: auto`, `U+FDF2` has Unicode `Script=Arabic`,
   so HarfBuzz shapes standalone `ﷲ` under `arab` and drops the Alif in
   Dhivehi.
2. Attempting to fix this with `show "\u{FDF2}": set text(script: "thaa")`
   instead of a global `script: "thaa"` **fails** for attached Arabic forms
   (`لﷲ`, `باﷲ`): Typst recurses show rules into inner content, so the
   character-level `show "\u{FDF2}"` overrides the outer Arabic `{2,}` regex
   and breaks cursive joining / inserts a double Alif.
3. Setting `script: "thaa", lang: "dv"` globally makes standalone `ﷲ` inherit
   `thaa` (with Alif) with no competing character show rule. The `{2,}` Arabic
   regex then switches multi-character Arabic runs (including `لﷲ` and `باﷲ`)
   to `script: "arab", lang: "ar"`, restoring cursive joining and dropping the
   extra Alif.
4. Because global `script: "thaa"` also suppresses OpenType `latn` kerning,
   ligatures (`fi`, `fl`), and `latn` `locl` punctuation on embedded English,
   pair it with `#show regex("\p{Script=Latin}+(?:\s+\p{Script=Latin}+)*"): set text(script: "latn", lang: "en")`.

## 4. Helper Functions for English, Arabic & Quranic Runs

Because documents are Dhivehi-first, use explicit helper functions whenever an
embedded run needs a different font, direction, or styling:

```typst
// Embedded English / LTR run (optionally override font)
#let en(body, font: "Tharujamaanu") = box(
  text(font: font, lang: "en", script: "latn", dir: ltr, body),
)

// Embedded Arabic run (e.g., with KFGQPC Uthman Taha Naskh if needed).
// Note: inside #ar[...], script: "arab" makes standalone U+FDF2 render without Alif (لله),
// so spell الله with regular Arabic letters inside explicit Arabic blocks.
#let ar(body, font: "Tharujamaanu") = text(
  font: font, lang: "ar", script: "arab", dir: rtl, body,
)

// Quranic verse inside ornate brackets ﴿...﴾ (replace with your installed KFGQPC family name)
#let quran(body, font: ("KFGQPC Uthmanic Script Hafs", "Tharujamaanu")) = text(
  font: font, lang: "ar", script: "arab", dir: rtl, [﴿#body﴾],
)
```

For inline Quranic text already wrapped in `﴿...﴾` in the source, a show rule
also works (note: Typst warns if a listed fallback family is not installed, so
pass the exact name shown by `typst fonts`, e.g. `"KFGQPC HAFS Uthmanic Script"`):

```typst
#show regex("﴿[^﴾]*﴾"): set text(
  font: ("KFGQPC Uthmanic Script Hafs", "Tharujamaanu"),
  script: "arab",
  lang: "ar",
)
```

## 5. Vertical Metrics (`top-edge`, `bottom-edge`, `leading`)

Tharujamaanu's OpenType metrics are `UPM: 1000`, `ascent: 1123` (`1.123em`),
`descent: -562` (`-0.562em`), `sCapHeight: 700` (`715` in weight `600`), with
actual *fili* glyph extents reaching `yMax: 1070` and `yMin: -535` (`-581` in
weight `600`).

- **Why not defaults (`cap-height` / `baseline`):** Thaana *fili* extend well
  above `0.70em` and below `0em`, causing vowel marks to clip against adjacent
  lines, borders, and rules.
- **Why not `"ascender"` / `"descender"`:** `1.685em` line boxes create
  excessive vertical whitespace and frequent page overflows.
- **Why not `"bounds"` / `"bounds"`:** Line box height fluctuates per line
  depending on which *fili* appear, producing uneven vertical rhythm.

**Recommended presets:**

- **Compact / dense layouts:** `top-edge: 0.85em, bottom-edge: -0.35em` with
  `par(leading: 0.35em, spacing: 0.5em)`.
- **Longer running prose:** `top-edge: 0.75em, bottom-edge: -0.25em` with
  `par(leading: 0.72em)`.

**Footers:** Document-level `#set text(top-edge: ..., bottom-edge: ...)` is
inherited by `page(footer: ...)`. Only re-apply `top-edge` and `bottom-edge`
inside `page(footer: ...)` if your `set text` rule is scoped after `set page`
or overridden inside the footer.

## 6. Context-Aware `latn` `locl` Punctuation & RTL Ranges

In weights `300` and `400`, Tharujamaanu's `latn` `locl` table substitutes **17
punctuation glyphs** from their default/Thaana forms to Latin-aligned forms:

`!` `"` `#` `'` `,` `-` `.` `:` `;` `?` `–` `—` `‘` `’` `“` `”` `…`

Under global `script: "thaa"`, all 17 stay in their Thaana forms (e.g., low
en-dashes/hyphens in `0–1`, `1-2-3`, low colons in `10:30`, Thaana dots/commas
in `1,000.50`, and inverted Thaana curly quotes around English words).

**Why the chained context-aware rule in Section 1 is shaped the way it is:**

- **Leaves Dhivehi punctuation untouched:** Punctuation adjacent to Thaana
  (`ދިވެހި:`, `"ކޯޓޭޝަން"`, `ޖުމްލަ!`) stays in its Thaana form.
- **Handles chained tokens (`a-b-c`, `1-2-3`, `0.15.1`, `'it's'`):** A simple
  single-pair pattern like `latin + punct + latin` consumes the middle
  character and misses the second separator (`-c`, `.2`, trailing `'`).
  Repeating `(?:\p{punct}\p{latin})+` with optional leading/trailing
  punctuation matches the entire chain in one pass.
- **Preserves `%` ranges (`0–25%`, `0.5–12.5%`):** Including `%?` in the
  punctuation rule (and placing the `%` rule **after** it) prevents the
  leftmost-first regex matcher from splitting `0–25` away from `%`, so `25%`
  still gets bidi-isolated while `–` and `.` still get `latn` `locl`.
- **Weight `600` quirk (v1):** `tharujamaanu-600-v1.otf` omits the `latn` `locl`
  lookup (it only defines `locl` for `arab` and `cyrl`), so punctuation in bold
  / semibold (`600`) remains in the default form.
- **RTL range order:** In running Dhivehi prose (`dir: rtl`), numeric ranges
  denoted by en-dashes (`0–1`, `81–100`) are intentionally read right-to-left
  (`1–0`, `100–81`). Do **not** wrap ranges in `dir: ltr`.

## 7. Bidi-Safe LTR `%` Signs

In `dir: rtl`, percentages like `25%` render backwards (`%25`). Applying
`set text(dir: ltr)` directly to the regex match leaks into adjacent neutral
characters, reversing surrounding RTL runs and scrambling expressions such as
`(25%) (÷ 4)`.

Wrap the match in `box(...)` to isolate its bidi run:

```typst
#show regex("\d+(?:\.\d+)?%"): it => box(text(dir: ltr, it))
```

This keeps `25%` and `12.5%` LTR while preserving RTL flow for surrounding text
and RTL ranges such as `0–25%` (rendered `25%–0`).

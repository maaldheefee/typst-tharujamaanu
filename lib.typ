// tharujamaanu — Dhivehi-first typography setup and helpers for Typst.

#let _presets = (
  compact: (
    top-edge: 0.85em,
    bottom-edge: -0.35em,
    leading: 0.35em,
    spacing: 0.5em,
  ),
  prose: (
    top-edge: 0.75em,
    bottom-edge: -0.25em,
    leading: 0.72em,
    spacing: 0.55em,
  ),
)

/// Apply Dhivehi-first Tharujamaanu typography rules to a document.
///
/// Usage:
/// ```typst
/// #import "@local/tharujamaanu:0.1.0" as tharu
/// #show: tharu.setup.with(size: 13pt, preset: "prose")
/// ```
///
/// Handles:
/// 1. Thaana line-box metrics (`top-edge` / `bottom-edge`) so fili never clip.
/// 2. Standalone `U+FDF2` (`ﷲ`) rendered with Alif under `script: "thaa"`, while
///    multi-character Arabic runs switch to `script: "arab", lang: "ar"`.
/// 3. Embedded Latin words restored to `script: "latn", lang: "en"` (kerning & ligatures).
/// 4. Context-aware `latn` `locl` punctuation adjacent to Latin/digits (all 17 glyphs).
/// 5. Bidi-isolated LTR percentages (`25%`, `12.5%`) without scrambling RTL ranges.
///
/// - `preset` (str): `"compact"` (tables/forms/exams) or `"prose"` (articles/books).
/// - `size` (length): Base font size.
/// - `fill` (color): Base text color.
/// - `font` (str | array): Font family (defaults to `"Tharujamaanu"`).
/// - `top-edge` (auto | length | str): Override preset `top-edge`.
/// - `bottom-edge` (auto | length | str): Override preset `bottom-edge`.
/// - `leading` (auto | length): Override preset `par(leading: ...)`.
/// - `spacing` (auto | length): Override preset `par(spacing: ...)`.
/// - `justify` (bool): Paragraph justification.
/// - `quran-font` (none | str | array): Optional font applied to inline `﴿...﴾` spans.
/// -> content
#let setup(
  body,
  preset: "compact",
  size: 12pt,
  fill: rgb("#1A1A1A"),
  font: "Tharujamaanu",
  top-edge: auto,
  bottom-edge: auto,
  leading: auto,
  spacing: auto,
  justify: false,
  quran-font: none,
) = {
  assert(
    preset in _presets,
    message: "unknown tharujamaanu preset '" + preset + "'; expected 'compact' or 'prose'",
  )
  let p = _presets.at(preset)
  let te = if top-edge == auto { p.top-edge } else { top-edge }
  let be = if bottom-edge == auto { p.bottom-edge } else { bottom-edge }
  let ld = if leading == auto { p.leading } else { leading }
  let sp = if spacing == auto { p.spacing } else { spacing }

  set text(
    font: font,
    size: size,
    fill: fill,
    lang: "dv",
    script: "thaa",
    dir: rtl,
    top-edge: te,
    bottom-edge: be,
  )
  set par(leading: ld, spacing: sp, justify: justify)

  // 1. Arabic runs of 2+ chars -> Arabic script (joining + attached U+FDF2 without Alif)
  show regex("(?:\p{Script=Arabic}\p{M}*){2,}"): set text(script: "arab", lang: "ar")

  // 2. Embedded Latin words -> Latin script (restores kerning and fi/fl ligatures)
  show regex("\p{Script=Latin}+(?:\s+\p{Script=Latin}+)*"): set text(script: "latn", lang: "en")

  // 3. Context-aware Latin locl punctuation adjacent to Latin/digits (all 17 locl glyphs)
  let _latin = "[\p{Latin}\p{Nd}]+"
  let _punct = "[-–—!.,:;?‘’“”'\"#…]+"
  show regex(
    "(?:" + _punct + ")?" + _latin + "(?:" + _punct + _latin + ")+%?(?:" + _punct + "(?:\s|$))?" +
    "|" +
    _latin + _punct + "(?:\s|$)" +
    "|" +
    _punct + _latin + "%?"
  ): it => {
    show regex(_punct): set text(script: "latn")
    it
  }

  // 4. Bidi-isolated LTR percentages (must follow rule 3)
  show regex("\d+(?:\.\d+)?%"): it => box(text(dir: ltr, it))

  // Optional inline Quranic brackets ﴿...﴾
  show regex("﴿[^﴾]*﴾"): it => if quran-font != none {
    text(font: quran-font, script: "arab", lang: "ar", it)
  } else {
    it
  }

  body
}

/// Embedded English / LTR run isolated in a box.
#let en(body, font: "Tharujamaanu") = box(
  text(font: font, lang: "en", script: "latn", dir: ltr, body),
)

/// Embedded Arabic run (`script: "arab", lang: "ar", dir: rtl`).
/// Note: inside `#ar[...]`, spell الله with regular Arabic letters rather than U+FDF2.
#let ar(body, font: "Tharujamaanu") = text(
  font: font,
  lang: "ar",
  script: "arab",
  dir: rtl,
  body,
)

/// Inline Quranic verse wrapped in ornate brackets `﴿...﴾`.
#let quran-inline(body, font: "KFGQPC HAFS Uthmanic Script") = text(
  font: font,
  lang: "ar",
  script: "arab",
  dir: rtl,
  [﴿#body﴾],
)

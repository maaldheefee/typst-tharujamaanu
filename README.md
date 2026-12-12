# tharujamaanu

Dhivehi-first (`lang: "dv"`, `script: "thaa"`, `dir: rtl`) typography setup and helpers for the **Tharujamaanu** font in Typst.

## Features

- Proper Thaana line-box metrics (`"compact"` and `"prose"` presets) so vowel marks (*fili*) never clip against rules or adjacent lines.
- Correct `U+FDF2` (`ﷲ`) rendering in both Dhivehi (`ﷲ ގެ`) and attached Arabic (`لﷲ`, `باﷲ`).
- Restored OpenType kerning, ligatures, and context-aware `latn` `locl` punctuation for embedded English and numbers, while leaving Dhivehi punctuation untouched.
- Bidi-isolated LTR percentages (`25%`, `12.5%`) that do not scramble surrounding RTL prose or ranges (`0–25%`).
- Inline helpers: `en[...]`, `ar[...]`, and `quran-inline[...]`.

## Usage

```typst
#import "@local/tharujamaanu:0.1.0" as tharu

#show: tharu.setup.with(size: 13pt, preset: "prose")

ދިވެހި ލިޔުމެއްގައި ﷲ ގެ ނަންފުޅާއި #tharu.en[Typst 0.15] އަދި 25% ފަދަ އަދަދުތައް ރީތިކޮށް ލިޔެވޭނެއެވެ.
```

## AI Agent Skill

This repository also ships the `typst-dhivehi-tharujamaanu` skill ([skills/typst-dhivehi-tharujamaanu/SKILL.md](skills/typst-dhivehi-tharujamaanu/SKILL.md)) for AI coding agents (Antigravity, Claude Code, Codex, etc.):

```bash
npx skills add maaldheefee/typst-tharujamaanu
```

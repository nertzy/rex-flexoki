# Changelog

## Unreleased

## 0.4.0 - 2026-12-29

- Added Flexoki colorful headings (`h1`–`h6` mapped to `re`, `or`, `ye`, `gr`, `bl`, `pu` in `glow/rex-flexoki-{light,dark}.json` and ANSI slots `1`, `3`, `2`, `6`, `4`, `5` in `glow/rex-flexoki.json`), dropped `###`–`######` heading prefixes, stepped heading emphasis (`h1` bold underlined, `h2` bold, `h3`–`h4` regular, `h5`–`h6` italic), and completed Glow’s Chroma syntax table with `diff` roles (`generic_deleted`, `generic_inserted`, `generic_subheading`), string escapes, preprocessors, reserved keywords, exceptions, and `name_other`.
- Aligned Rex, pi, and Glow strictly with Flexoki’s semantic mappings: moved `userMessageBg`, `toolPendingBg`, `export.infoBg`, and Glow inline-code chips to `bg-2` (`base-50` / `base-950`); moved finished and failed pi tool cards to canonical Flexoki `green-50`/`950` and `red-50`/`950`; restored canonical `tx` (`base-200`) for dark primary text, `tx-2` for muted text, `dim`, pi code-fence delimiters (`mdCodeBlockBorder`), and Rex ANSI 7, `tx-3` for comments and Rex ANSI 8, `ui` for Glow horizontal rules, and canonical 600/400 swatches for all pi accents and Rex’s light cursor.
- Switched Rex terminal drag selection to inverted Flexoki cyan (`cyan-700` on paper, `cyan-500` on black, with canvas-colored text) and updated Glow’s ANSI-only style to use ANSI 7 for readable muted prose while keeping ANSI 8 for horizontal rules.
- Added pi’s real prompt editor and statusline footer to `script/previews.mjs` and regenerated `preview/light.png` and `preview/dark.png`.

## 0.3.1 - 2026-12-18

- Styled inline code in Glow’s light and dark themes as neutral text on a Flexoki `ui` chip (base-100 on paper, base-900 on black), and switched inline code in pi (`mdCode`) and Glow’s ANSI-only style to cyan so code snippets stay distinct from orange/amber warning text.

## 0.3.0 - 2026-12-12

- Restored distinct Flexoki hues on pi semantic text roles (links, diffs, accents, status text, and muted hierarchy) using 600/700 stops in light mode and 300 stops in dark mode while keeping 4.5:1 contrast across every message and tool surface.
- Moved Glow’s light and dark styles to canonical Flexoki 600/400 accents with readable `tx-2` grays for quotes, rules, strikethrough, comments, and punctuation, and updated the ANSI-only Glow style to use primary normal slots (`3`, `6`) and gray (`8`).
- Added blank-line spacing between Glow list and task items and horizontal cell padding in Glow tables.
- Matched Rex’s normal and bright ANSI accent colors exactly to Ghostty’s Flexoki palettes.
- Switched terminal drag selection to Flexoki’s iTerm2 grays so selected text stands out on message and tool backgrounds.
- Harmonized dark pi tool-card backgrounds to Flexoki’s 950 tint family (`#241E08`, `#1A220C`, `#301816`) so they sit below the user-message band and match light mode’s 50-level tints.
- Muted the dark pi user-message background to Flexoki base-900 to match light mode’s base-100 band.

## 0.2.0 - 2026-12-09

- Added a Glow style that follows the terminal palette and matching light and dark styles that highlight language-tagged code blocks. Inline code uses amber; unhighlighted fences use teal.
- Aligned syntax colors, links, warnings, and borders with Flexoki’s suggested roles. Adjusted shades where text needs more contrast on message or tool backgrounds.
- Gave selected pi rows a faint cyan tint while keeping the selection marker visible. Code and ordinary text remain readable on the row; Rex’s terminal selection stays distinct.
- Changed running pi tool blocks to yellow and balanced their brightness with green success and red error blocks.
- Replaced the Ruby dependency for theme imports and checks with Bash and jq.

## 0.1.0 - 2026-12-04

- Added light and dark Flexoki palettes for Rex, with optional matching pi themes.
- Gave light-mode messages a faint paper tint, streaming tools a pale blue-gray background, and completed tools a soft green background.

# Rex Flexoki

Light and dark [Flexoki](https://stephango.com/flexoki) palettes for [Rex](https://www.superlogical.com/rex), with optional matching themes for [pi](https://pi.dev) and [Glow](https://github.com/charmbracelet/glow). In a conversation, your messages get a warm gray stripe; replies stay on the paper or black background. Cyan marks the cursor, not the entire interface.

## Light preview

![Light theme: ANSI diff and status labels, a selected phrase, and a pi conversation on paper](preview/light.png)

## Dark preview

![Dark theme: the same ANSI inks, selection, and pi tool states on black](preview/dark.png)

The previews show indexed terminal colors above a pi conversation. The selected phrase illustrates Rex’s drag-selection colors. [Regenerate the screenshots](CONTRIBUTING.md#regenerate-the-screenshots) after changing a palette.

## Install in Rex

On the Mac running Rex, from this directory:

```sh
make install
```

This uses Rex's own import action. If more than one Mac app is connected, run `rex client ls` and pass the local app's ID as `REX_CLIENT`. Without the command-line tools (Make, Bash, and jq), use **Settings > Themes > Import Theme** on each file in [rex/](rex/).

In **Settings > Themes**, choose **rex-flexoki-light** for Light Mode and **rex-flexoki-dark** for Dark Mode. For the authored colors, turn off **Force theme palette for text** and **Use Display P3 color space** in **Settings > Terminal > Colors**. These palettes are checked in sRGB. **Tint with theme** affects Rex's interface, not pi's tool blocks.

## Read Markdown in a Rex pane

For syntax highlighting, choose the [paper style](glow/rex-flexoki-light.json) or the [dark style](glow/rex-flexoki-dark.json) to match the terminal background. Tag fenced blocks with their language (for example, `ruby`, `sh`, or `json`). Both styles use Flexoki's canonical 600 (paper) and 400 (dark) accents, neutral `ui` chips for inline code, and muted `tx-2` grays for quotes, rules, strikethrough, comments, and punctuation; Glow rounds fenced syntax colors to the 256-color palette its code formatter supports.

From this checkout, render a file on paper:

```sh
glow -s ./glow/rex-flexoki-light.json README.md
```

To open an interactive preview in dark mode, run:

```sh
rex split -c "$PWD" --focus=false -- glow --tui -s "$PWD/glow/rex-flexoki-dark.json" README.md
```

Press `q` to quit. Neither command changes your default.

For md-pane on macOS, point `MD_PANE_GLOW_STYLE` at the pair from this checkout:

```sh
export MD_PANE_GLOW_STYLE="$PWD/glow/rex-flexoki-{appearance}.json"
```

md-pane substitutes `light` or `dark` when it starts Glow. If macOS changes appearance, send `SIGWINCH` to the `md-pane-glow` wrapper to reload the matching file. The pattern is an md-pane setting; use a concrete file with Glow's `-s` flag.

For one style that follows the terminal palette without syntax highlighting, use [rex-flexoki.json](glow/rex-flexoki.json). Body text uses the terminal foreground, quotes and rules use muted gray, links use underlined cyan, and inline code and fenced blocks use cyan. To use it everywhere, run `glow config` and set `style` to the file's absolute path.

## Match pi to Rex

To try the themes without installing them or changing your saved pi setting:

```sh
pi --theme ./pi --use-theme rex-flexoki-light/rex-flexoki-dark
```

For regular use, run `make install-pi`. It copies the JSON files into `$PI_CODING_AGENT_DIR/themes` (default: `~/.pi/agent/themes`) without replacing edited copies. In pi's `/settings`, choose the light and dark themes. Installing a palette in Rex alone does not change pi's message backgrounds.

## Design

The themes follow [Flexoki's semantic mappings](https://stephango.com/flexoki#mappings). In the pi files, `bg` means background and `tx` means primary text; neither names a fixed swatch.

- **Code:** inline code sits on a neutral `ui` chip in Glow’s light and dark styles, and uses cyan where backgrounds are unavailable (pi and Glow’s ANSI-only style), keeping amber and orange reserved for warnings and functions. Keywords are green, functions orange, variables blue, strings and unhighlighted code blocks cyan, and numbers purple. Glow also distinguishes constants in yellow and import keywords in red when the language lexer identifies them.
- **Interface:** borders use Flexoki's neutral UI colors. Links and active controls use cyan; warning text is orange.
- **Conversation:** the user band is base-100 on paper and base-900 on black. Ordinary replies have no colored panel.
- **Tools:** yellow means running, green means finished, and red means failed. Within each theme, the fills have similar brightness so that no state dominates.
- **Pi selection:** a faint cyan tint reinforces the `›` marker in lists. Code and ordinary text both remain readable on the selected row.
- **Terminal:** drag selection uses warm grays from [Flexoki for iTerm2](https://github.com/kepano/flexoki/tree/8d723bac4a9ac46adfdf99d42155286977aac72a/iterm2): paper text on base-600 in light mode, black text on base-200 in dark mode. Ghostty and kitty use subtler neutral fills that are harder to see over a message band.

### Terminal inks

Rex matches the normal and bright **chromatic** ANSI slots in Ghostty’s Flexoki pair exactly. Red, green, yellow, blue, magenta, and cyan all use the same shade pairing:

| Appearance | Normal ink | Bright ink |
| --- | --- | --- |
| Light (paper) | 600 | 400 |
| Dark (black) | 400 | 600 |

“Bright” is the quieter ink in both appearances. Rex keeps its own neutral slots, default text, cyan cursor, and drag selection. Normal white and bright black remain distinct, readable grays.

Use the default foreground for prose. Bright white on paper and black on the dark canvas match their backgrounds; reserve those inks for labels on colored cells.

## Contrast and state cues

`make check` measures the shipped sRGB values:

- Pi code and ordinary text must reach 4.5:1 on the canvas, message and tool surfaces, and selected pi rows.
- Tool fills stay within 1.05:1 contrast of one another so hue, not brightness, distinguishes state.
- Default terminal text and the two gray text slots must reach 4.5:1 on the canvas.
- A terminal selection must differ from the canvas, user band, and tool fills by at least 3:1. Selected text must reach 4.5:1 on its fill.

ANSI accents are checked for exact agreement with Ghostty, not a minimum contrast. The weakest is bright yellow on paper (2.31:1). On black it is bright magenta (2.85:1). Glow’s terminal-only style uses primary ANSI cyan (`6`) and gray (`8`); the light and dark Glow styles use explicit canonical Flexoki hexes checked for exact swatch agreement, with 4.5:1 contrast enforced on muted grays, default code text, and inline code on its `ui` chip.

Flexoki recommends base-200 for primary text on black. Rex and pi use the brighter base-100 for ordinary text in dark mode. Code and status text stay within their Flexoki hue when a message band needs more contrast.

A palette cannot add speaker labels or announce a tool's state to a screen reader. Those cues belong to the application. The checks cover palette pairs, not full accessibility conformance or arbitrary colors printed by terminal programs.

## Palette sources and credits

The colors come from [Steph Ango's Flexoki palette](https://github.com/kepano/flexoki/blob/8d723bac4a9ac46adfdf99d42155286977aac72a/css/flexoki.css), under the [MIT license](LICENSE). The tool fills match the relative luminance of Flexoki yellow-50 on paper and yellow-950 on black. The message bands and tool-state fills are specific to this project.

The terminal reference is the Flexoki pair shipped by Ghostty ([light](https://github.com/mbadolato/iTerm2-Color-Schemes/blob/9ad0646b877dbc8162360d2d2be45feba568262e/ghostty/Flexoki%20Light), [dark](https://github.com/mbadolato/iTerm2-Color-Schemes/blob/9ad0646b877dbc8162360d2d2be45feba568262e/ghostty/Flexoki%20Dark)). The files in `rex/` use the Ghostty palette format that Rex imports.

See [Contributing](CONTRIBUTING.md) to check a change.

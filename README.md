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

For syntax highlighting, choose the [paper style](glow/rex-flexoki-light.json) or the [dark style](glow/rex-flexoki-dark.json) to match the terminal background. Tag fenced blocks with their language (for example, `ruby`, `sh`, `json`, or `diff`). Both styles use Flexoki's canonical 600 (paper) and 400 (dark) accents — including colorful headings matching Obsidian Minimal's Flexoki progression (H1–H6: red, orange, yellow, green, blue, purple; bold underlined H1, bold H2, regular H3–H4, italic H5–H6) — neutral `bg-2` chips for inline code, `ui` for horizontal rules, `tx-2` grays for quotes, strikethrough, image captions, and punctuation, and `tx-3` for comments; Glow rounds fenced syntax colors to the 256-color palette its code formatter supports.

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

For one style that follows the terminal palette without syntax highlighting, use [rex-flexoki.json](glow/rex-flexoki.json). Body text uses the terminal foreground, H1–H6 cycle through the six normal chromatic ANSI slots (red, yellow, green, cyan, blue, magenta), quotes and strikethrough use muted gray (ANSI 7), horizontal rules use faint gray (ANSI 8), links use underlined cyan, and inline code and fenced blocks use cyan. To use it everywhere, run `glow config` and set `style` to the file's absolute path.

## Match pi to Rex

To try the themes without installing them or changing your saved pi setting:

```sh
pi --theme ./pi --use-theme rex-flexoki-light/rex-flexoki-dark
```

For regular use, run `make install-pi`. It copies the JSON files into `$PI_CODING_AGENT_DIR/themes` (default: `~/.pi/agent/themes`) without replacing edited copies. In pi's `/settings`, choose the light and dark themes. Installing a palette in Rex alone does not change pi's message backgrounds.

## Design

The themes follow [Flexoki's semantic mappings](https://stephango.com/flexoki#mappings). In the pi files, `bg` means background and `tx` means primary text; neither names a fixed swatch.

- **Code:** inline code sits on a neutral `bg-2` chip in Glow’s light and dark styles, and uses cyan where backgrounds are unavailable (pi and Glow’s ANSI-only style), keeping amber and orange reserved for warnings and functions. Keywords are green, functions orange, variables blue, strings and unhighlighted code blocks cyan, numbers purple, types and constants yellow, and imports red. Comments use faint `tx-3`; pi code-fence delimiters (`mdCodeBlockBorder`), operators, and punctuation use muted `tx-2`.
- **Interface:** borders and horizontal rules use Flexoki’s neutral `ui` tokens. Links, active controls, and the terminal cursor use canonical cyan (`cy`); warning text is orange. Primary text uses Flexoki `tx` (black on paper, base-200 on black); muted text and pi’s statusline (`dim`) use `tx-2`.
- **Conversation:** the user band uses Flexoki’s secondary background `bg-2` (base-50 on paper, base-950 on black). Ordinary replies have no colored panel.
- **Tools:** running tools sit on neutral `bg-2`, finished tools use Flexoki green-50 / green-950, and failed tools use red-50 / red-950. Within each theme, the fills stay close in brightness so hue signals state without overpowering text.
- **Pi selection:** a faint cyan tint (`cyan-50` / `cyan-950`) reinforces the `›` marker in lists.
- **Terminal:** drag selection uses inverted Flexoki cyan (`cyan-700` on paper, `cyan-500` on black, with canvas-colored text) so selected ranges stand out over the canvas, user band, and tool fills while staying distinct from the `cy` cursor.

### Terminal inks

Rex matches the normal and bright **chromatic** ANSI slots in Ghostty’s Flexoki pair exactly. Red, green, yellow, blue, magenta, and cyan all use the same shade pairing:

| Appearance | Normal ink | Bright ink |
| --- | --- | --- |
| Light (paper) | 600 | 400 |
| Dark (black) | 400 | 600 |

“Bright” is the quieter ink in both appearances. Rex uses Flexoki’s canonical neutral tokens for default text (`tx`), normal white (`tx-2`, ANSI 7), and bright black (`tx-3`, ANSI 8), paired with a canonical cyan cursor (`cy`) and inverted cyan drag selection.

Use the default foreground for prose. Bright white on paper and black on the dark canvas match their backgrounds; reserve those inks for labels on colored cells.

## Contrast and state cues

`make check` measures the shipped sRGB values:

- Primary text in Rex, pi, and Glow uses Flexoki `tx` and reaches at least 7:1 across every pi surface.
- Muted prose roles (`muted`, `dim`, `mdCodeBlockBorder`, operators, punctuation, Glow quotes/strikethrough/captions, and Rex ANSI 7) use `tx-2` and reach at least 4.5:1 on the canvas (at least 4:1 across every pi surface).
- Tool fills (`bg-2`, green-50/950, red-50/950) stay within 1.10:1 contrast of one another so hue, not brightness, distinguishes state.
- A terminal selection must differ from the canvas, user band, and tool fills by at least 3:1, and selected text must reach 4.5:1 on its fill.

Chromatic accents across Rex, pi, and Glow are pinned to Flexoki’s canonical 600 (paper) and 400 (black) swatches rather than stepped out per hue to chase 4.5:1 on tinted bands. In pi, canonical accents stay above 3:1 on the canvas (weakest is light yellow `syntaxType` at 3.39:1; on black, red is 4.42:1). ANSI bright accents match Ghostty exactly (weakest is bright yellow on paper at 2.31:1; on black, bright magenta at 2.85:1). Comments and Rex ANSI 8 use canonical `tx-3` (2.00:1 on paper, 2.61:1 on black), and light cursor text on canonical `cy` is 4.43:1 (dark is 6.70:1).

Glow’s terminal-only style uses the six normal chromatic ANSI slots (`1`, `3`, `2`, `6`, `4`, `5`) for H1–H6, primary ANSI cyan (`6`) for links and code, muted gray (`7`) for quotes, strikethrough, and image captions, and faint gray (`8`) for horizontal rules. The light and dark Glow styles pin canonical Flexoki hexes, enforce 3:1 on headings and 4.5:1 on muted prose, default code text, and inline code on its `bg-2` chip, and use `ui` for decorative horizontal rules.

A palette cannot add speaker labels or announce a tool's state to a screen reader. Those cues belong to the application. The checks cover palette pairs, not full accessibility conformance or arbitrary colors printed by terminal programs.

## Palette sources and credits

The colors come from [Steph Ango's Flexoki palette](https://github.com/kepano/flexoki/blob/8d723bac4a9ac46adfdf99d42155286977aac72a/css/flexoki.css), under the [MIT license](LICENSE). The message band, Glow inline-code chip, and running tool card use `bg-2`; finished and failed tool cards use Flexoki’s 50 (paper) and 950 (black) green and red steps.

The terminal reference is the Flexoki pair shipped by Ghostty ([light](https://github.com/mbadolato/iTerm2-Color-Schemes/blob/9ad0646b877dbc8162360d2d2be45feba568262e/ghostty/Flexoki%20Light), [dark](https://github.com/mbadolato/iTerm2-Color-Schemes/blob/9ad0646b877dbc8162360d2d2be45feba568262e/ghostty/Flexoki%20Dark)). The files in `rex/` use the Ghostty palette format that Rex imports.

See [Contributing](CONTRIBUTING.md) to check a change.

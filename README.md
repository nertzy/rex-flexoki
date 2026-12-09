# Rex Flexoki

Light and dark [Flexoki](https://stephango.com/flexoki) palettes for [Rex](https://www.superlogical.com/rex), with optional matching themes for [pi](https://pi.dev) and [Glow](https://github.com/charmbracelet/glow). In a conversation, your messages get a warm gray stripe; replies stay on the paper or ink canvas. Cyan marks the cursor, not the entire interface.

## Light preview

![On paper: a gray user message, an unboxed reply, pale green, red, and yellow tool blocks](preview/light.png)

## Dark preview

![On ink: a gray user message, an unboxed reply, deep green, red, and yellow tool blocks](preview/dark.png)

Both previews show a sample pi conversation rendered from Rex's terminal capture, not its window chrome.

## Install in Rex

On the Mac running Rex, from this directory:

```sh
make install
```

This uses Rex's own import action. If more than one Mac app is connected, run `rex client ls` and pass the local app's ID as `REX_CLIENT`. Without Make or Ruby, use **Settings > Themes > Import Theme** on each file in [rex/](rex/).

In **Settings > Themes**, choose **rex-flexoki-light** for Light Mode and **rex-flexoki-dark** for Dark Mode. For the authored colors, turn off **Force theme palette for text** and **Use Display P3 color space** in **Settings > Terminal > Colors**. These palettes are checked in sRGB. **Tint with theme** affects Rex's interface, not pi's tool blocks.

## Read Markdown in a Rex pane

For syntax highlighting, choose the [paper style](glow/rex-flexoki-light.json) or the [ink style](glow/rex-flexoki-dark.json) to match the terminal background. Tag fenced blocks with their language (for example, `ruby`, `sh`, or `json`). Glow uses the same syntax colors as pi, rounded to the colors its renderer supports.

From this checkout, render a file on paper:

```sh
glow -s ./glow/rex-flexoki-light.json README.md
```

To open an interactive preview on ink, run:

```sh
rex split -c "$PWD" --focus=false -- glow --tui -s "$PWD/glow/rex-flexoki-dark.json" README.md
```

Press `q` to quit. Neither command changes your default.

For md-pane on macOS, point `MD_PANE_GLOW_STYLE` at the pair from this checkout:

```sh
export MD_PANE_GLOW_STYLE="$PWD/glow/rex-flexoki-{appearance}.json"
```

md-pane substitutes `light` or `dark` when it starts Glow. If macOS changes appearance, send `SIGWINCH` to the `md-pane-glow` wrapper to reload the matching file. The pattern is an md-pane setting; use a concrete file with Glow's `-s` flag.

For one style that follows the terminal palette without syntax highlighting, use [rex-flexoki.json](glow/rex-flexoki.json). Body text uses the terminal foreground, links use underlined blue, inline code uses amber, and fenced blocks use teal. To use it everywhere, run `glow config` and set `style` to the file's absolute path.

## Match pi to Rex

To try the themes without installing them or changing your saved pi setting:

```sh
pi --theme ./pi --use-theme rex-flexoki-light/rex-flexoki-dark
```

For regular use, run `make install-pi`. It copies the JSON files into `$PI_CODING_AGENT_DIR/themes` (default: `~/.pi/agent/themes`) without replacing edited copies. In pi's `/settings`, choose the light and dark themes. Installing a palette in Rex alone does not change pi's message backgrounds.

## Design

- **Conversation:** the user band uses a faint Flexoki base-100 tint on paper and base-700 on ink. Ordinary assistant text has no colored panel.
- **Tools:** yellow means running, green means finished, and red means failed. Within each theme, the fills have similar brightness so that no state dominates.
- **Pi selection:** a faint cyan tint reinforces the `›` marker in lists. Code and ordinary text both remain readable on the selected row.
- **Terminal:** selections get a cyan tint rather than the neutral user band. Bright ANSI colors stay distinct from their normal counterparts. Programs that paint their own backgrounds can override these choices.

## Contrast and state cues

`make check` measures the shipped sRGB values. Markdown, syntax, and tool text must reach 4.5:1 on the message and tool surfaces, including selected rows. The three tool fills stay within 1.05:1 contrast of each other in each theme. The fills sit close to the canvas in both themes; hue, rather than brightness, distinguishes the tool states. The selected terminal range must also differ from the canvas by at least 3:1.

Text that can appear on a colored band stays close to ink or paper. The cursor, editor borders, and terminal ANSI colors can use stronger accents because they do not have to work on every band.

A palette cannot add speaker labels or announce a tool's state to a screen reader. Those cues belong to the application. The checks cover palette pairs, not full accessibility conformance or arbitrary colors printed by terminal programs.

## Palette sources and credits

The colors come from [Steph Ango's Flexoki palette](https://github.com/kepano/flexoki/blob/8d723bac4a9ac46adfdf99d42155286977aac72a/css/flexoki.css), under the [MIT license](LICENSE). The tool fills match the relative luminance of Flexoki yellow-50 on paper and green-900 on ink. The Rex and pi role assignments are original to this project.

We compared against the [Flexoki themes bundled with cmux](https://github.com/manaflow-ai/cmux/tree/main/Resources/ghostty/themes). Those files are not vendored here. The files in `rex/` use the Ghostty palette format that Rex imports.

See [Contributing](CONTRIBUTING.md) to check a change.

# Rex Flexoki

Light and dark [Flexoki](https://stephango.com/flexoki) palettes for [Rex](https://www.superlogical.com/rex), with optional matching [pi](https://pi.dev) themes. In a conversation, your messages get a warm gray stripe; replies stay on the paper or ink canvas. Cyan marks the cursor, not the entire interface.

## Light preview

![On paper: a gray user message, an unboxed reply, a pale green finished tool and a pale blue-gray running tool](preview/light.png)

## Dark preview

![On ink: a gray user message, an unboxed reply, a deep green finished tool and a warm gray running tool](preview/dark.png)

Both previews show a sample pi conversation rendered from Rex's terminal capture, not its window chrome.

## Install in Rex

On the Mac running Rex, from this directory:

```sh
make install
```

This uses Rex's own import action. If more than one Mac app is connected, run `rex client ls` and pass the local app's ID as `REX_CLIENT`. Without Make or Ruby, use **Settings > Themes > Import Theme** on each file in [rex/](rex/).

In **Settings > Themes**, choose **rex-flexoki-light** for Light Mode and **rex-flexoki-dark** for Dark Mode. For the authored colors, turn off **Force theme palette for text** and **Use Display P3 color space** in **Settings > Terminal > Colors**. These palettes are checked in sRGB. **Tint with theme** affects Rex's interface, not pi's tool blocks.

## Match pi to Rex

To try the themes without installing them or changing your saved pi setting:

```sh
pi --theme ./pi --use-theme rex-flexoki-light/rex-flexoki-dark
```

For regular use, run `make install-pi`. It copies the JSON files into `$PI_CODING_AGENT_DIR/themes` (default: `~/.pi/agent/themes`) without replacing edited copies. In pi's `/settings`, choose the light and dark themes. Installing a palette in Rex alone does not change pi's message backgrounds.

## Design

- **Conversation:** the user band uses a faint Flexoki base-100 tint on paper and base-700 on ink. Ordinary assistant text has no colored panel.
- **Tools:** running tools use a faint blue-gray tint on paper and a neutral band on ink. A finished tool recedes to pale green on paper or near-black green on ink. Errors keep their own red-tinted surface.
- **Terminal:** selections get a cyan tint rather than the neutral user band. Bright ANSI colors stay distinct from their normal counterparts. Programs that paint their own backgrounds can override these choices.

## Contrast and state cues

`make check` measures the shipped sRGB values. Markdown, syntax, and tool text must reach 4.5:1 on the message and tool surfaces, including selected rows. On paper, running and finished tools use different hues rather than a dark fill. On ink, running blocks differ from both the canvas and completed output by at least 3:1. The selected terminal range must also differ from the canvas by at least 3:1.

Text that can appear on a colored band stays close to ink or paper. The cursor, editor borders, and terminal ANSI colors can use stronger accents because they do not have to work on every band.

A palette cannot add speaker labels or announce a tool's state to a screen reader. Those cues belong to the application. The checks cover palette pairs, not full accessibility conformance or arbitrary colors printed by terminal programs.

## Palette sources and credits

The colors come from [Steph Ango's Flexoki palette](https://github.com/kepano/flexoki/blob/8d723bac4a9ac46adfdf99d42155286977aac72a/css/flexoki.css), under the [MIT license](LICENSE). The dark running band interpolates between Flexoki base-700 and base-600 to preserve contrast without using a saturated fill. The Rex and pi role assignments are original to this project.

We compared against the [Flexoki themes bundled with cmux](https://github.com/manaflow-ai/cmux/tree/main/Resources/ghostty/themes). Those files are not vendored here. The files in `rex/` use the Ghostty palette format that Rex imports.

See [Contributing](CONTRIBUTING.md) to check a change.

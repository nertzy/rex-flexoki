# Rex Flexoki

Light and dark [Flexoki](https://stephango.com/flexoki) palettes for [Rex](https://www.superlogical.com/rex), with optional matching [pi](https://pi.dev) themes. In a conversation, your messages get a warm gray stripe; replies stay on the paper or ink canvas. Cyan marks the cursor, not the entire interface.

## Light preview

![Light terminal: a warm gray user message on paper above an unboxed reply](preview/light.png)

## Dark preview

![Dark terminal: a charcoal user message on ink above an unboxed reply](preview/dark.png)

Both previews show a sample pi conversation rendered from Rex's terminal capture, not its window chrome.

## Install in Rex

On the Mac running Rex, from this directory:

```sh
make install
```

This uses Rex's own import action. If more than one Mac app is connected, run `rex client ls` and pass the local app's ID as `REX_CLIENT`. Without Make or Ruby, use **Settings > Themes > Import Theme** on each file in [rex/](rex/).

In **Settings > Themes**, choose **rex-flexoki-light** for Light Mode and **rex-flexoki-dark** for Dark Mode. Rex controls its own interface surfaces; **Tint with theme** is optional.

## Match pi to Rex

To try the themes without installing them or changing your saved pi setting:

```sh
pi --theme ./pi --use-theme rex-flexoki-light/rex-flexoki-dark
```

For regular use, run `make install-pi`. It copies the JSON files into `$PI_CODING_AGENT_DIR/themes` (default: `~/.pi/agent/themes`) without replacing edited copies. In pi's `/settings`, choose the light and dark themes. Installing a palette in Rex alone does not change pi's message backgrounds.

## Design

- **Conversation:** the user band uses Flexoki base-200 on paper and base-800 on ink. Ordinary assistant text has no colored panel.
- **Tools:** successful output uses a quiet neutral surface. An error gets a red-tinted surface; a successful command doesn't turn a paragraph green.
- **Terminal:** selections get a cyan tint rather than the neutral user band. Bright ANSI colors stay distinct from their normal counterparts. Programs that paint their own backgrounds can override these choices.

## Palette sources and credits

The color values come directly from [Steph Ango's Flexoki palette](https://github.com/kepano/flexoki/blob/8d723bac4a9ac46adfdf99d42155286977aac72a/css/flexoki.css), under the [MIT license](LICENSE). The Rex and pi role assignments are original to this project.

We compared against the [Flexoki themes bundled with cmux](https://github.com/manaflow-ai/cmux/tree/main/Resources/ghostty/themes). Those files are not vendored here. The files in `rex/` use the Ghostty palette format that Rex imports.

See [Contributing](CONTRIBUTING.md) to check a change.

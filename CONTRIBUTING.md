# Contributing

Run `make check` with Bash and jq installed. On documentation changes, run `markdownlint-cli2 '**/*.md'`.

With Glow installed, `make check` also renders a Markdown sample with each shipped stylesheet. CI installs Glow and runs `make check-glow` explicitly so a missing renderer fails the job.

For a palette change, compare light and dark conversations in Rex with a user message, a reply, and tool output. Use a sample conversation free of personal information.

Use [issues](https://github.com/nertzy/rex-flexoki/issues) for bugs and proposals. For a vulnerability, follow [the security policy](SECURITY.md).

## Regenerate the screenshots

Run `make previews` to replace `preview/light.png` and `preview/dark.png`. The command renders a fixed sample with Pi’s message and tool components, captures it in temporary local Rex sessions, and writes PNGs with Pango.

It does not change your Rex palettes or execute the sample commands. No model or credentials are required.

You’ll need:

- Rex’s CLI connected to a local Rex server.
- Node.js and the `@earendil-works/pi-coding-agent` npm package (tested with Pi 1.12.0).
- Pango’s `pango-view`. Install the Lilex font for the same typography as the checked-in images.

A global npm installation of Pi is detected automatically. For a Pi package installed elsewhere, point `PI_PACKAGE_DIR` at the package directory containing its `dist/` folder:

```sh
PI_PACKAGE_DIR=/path/to/pi-coding-agent make previews
```

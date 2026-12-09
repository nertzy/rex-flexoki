# Contributing

Run `make check` with Bash and jq installed. On documentation changes, run `markdownlint-cli2 '**/*.md'`.

With Glow installed, `make check` also renders a Markdown sample with each shipped stylesheet. CI installs Glow and runs `make check-glow` explicitly so a missing renderer fails the job.

For a palette change, compare light and dark conversations in Rex with a user message, a reply, and tool output. Use a sample conversation free of personal information.

Use [issues](https://github.com/nertzy/rex-flexoki/issues) for bugs and proposals. For a vulnerability, follow [the security policy](SECURITY.md).

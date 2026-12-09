#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
command -v glow >/dev/null || { echo 'Glow is required for the renderer checks.' >&2; exit 1; }
unset NO_COLOR
export TERM=xterm-256color CLICOLOR_FORCE=1
# Capture direct output even when interactive modes are enabled in the user's config.
export GLOW_PAGER=false GLOW_TUI=false

# Find the SGR immediately before a whole token. Compare what Glow actually
# emits: distinct theme hex values can collapse to the same 256-color slot.
esc=$'\033['
style_of() {
  local token=$1 before style
  [[ $output == *"$token$esc"* ]] || return 1
  before=${output%%"$token$esc"*}
  style=${before##*"$esc"}
  [[ $style =~ ^[0-9\;]+m$ ]] || return 1
  printf '%s\n' "$style"
}
fail() { echo "$name: $*" >&2; exit 1; }
distinct() {
  local a b
  a=$(style_of "$1") && b=$(style_of "$2") && [[ $a == 38\;* && $b == 38\;* && $a != "$b" ]] ||
    fail "expected distinct foregrounds for $1 and $2"
}

for name in rex-flexoki rex-flexoki-light rex-flexoki-dark; do
  output=$(glow -s "./glow/$name.json" -w 60 - <<'MD'
# Heading

Ordinary prose.

A [link](https://example.org) and `inline code`.

```ruby
def greet = "hello"
```

```sh
printf '%s\n' "ready"
```

```json
{ "retries": 3 }
```
MD
  ) || fail 'Glow render failed'
  body=$'\n[[:blank:]]*Ordinary prose\\.[[:blank:]]*\n'
  [[ $output =~ $body ]] || fail 'expected plain body text'
  [[ $output == *https://example.org* ]] || fail 'expected link destination'
  style_of link >/dev/null || fail 'expected a styled link'
  style_of 'inline code' >/dev/null || fail 'expected styled inline code'
  plain=$(printf '%s' "$output" | sed -E $'s/\033\\[[;0-9]*m//g')
  for snippet in 'def greet = "hello"' "printf '%s\\n' \"ready\"" '{ "retries": 3 }'; do
    [[ $plain == *"$snippet"* ]] || fail "missing rendered code: $snippet"
  done
  if [[ $name != rex-flexoki ]]; then
    distinct def '"hello"'; distinct printf "'%s\\n'"; distinct '"retries"' 3
  fi
  echo "$name: Glow rendered prose, link, inline code and language fences"
done

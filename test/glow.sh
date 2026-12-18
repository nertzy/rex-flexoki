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
fg_of() {
  local style
  style=$(style_of "$1") || return 1
  [[ $style =~ (38;5;[0-9]+|38;2;[0-9]+;[0-9]+;[0-9]+) ]] || return 1
  printf '%s\n' "${BASH_REMATCH[1]}"
}
bg_of() {
  local style
  style=$(style_of "$1") || return 1
  [[ $style =~ (48;5;[0-9]+|48;2;[0-9]+;[0-9]+;[0-9]+) ]] || return 1
  printf '%s\n' "${BASH_REMATCH[1]}"
}
fail() { echo "$name: $*" >&2; exit 1; }
distinct() {
  local a b
  a=$(fg_of "$1") && b=$(fg_of "$2") && [[ $a != "$b" ]] ||
    fail "expected distinct foregrounds for $1 and $2"
}

for name in rex-flexoki rex-flexoki-light rex-flexoki-dark; do
  output=$(glow -s "./glow/$name.json" -w 60 - <<'MD'
# Heading

Ordinary prose.

A [link](https://example.org) and `inline code`.

> Quoted note.

~~retired~~

---

- Paper
- Ink

- [ ] Draft
- [x] Review

1. First
2. Next

| Shade | Use |
| ----- | --- |
| Amber | Key |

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
  if [[ $name == rex-flexoki ]]; then
    style_of 'inline code' >/dev/null || fail 'expected styled inline code'
  else
    chip=$'\xc2\xa0inline code\xc2\xa0'
    bg_of "$chip" >/dev/null || fail 'expected a background chip on inline code'
    distinct link "$chip"
  fi
  style_of Quoted >/dev/null || fail 'expected a styled quote'
  style_of retired >/dev/null || fail 'expected styled strikethrough'
  style_of '────────' >/dev/null || fail 'expected a styled rule'
  plain=$(printf '%s' "$output" | sed -E $'s/\033\\[[;0-9]*m//g')
  gap=$'[[:blank:]]*\n[[:blank:]]*\n[[:blank:]]*'
  [[ $plain =~ '• Paper'$gap'• Ink' ]] || fail 'expected a blank line between bullets'
  [[ $plain =~ '[ ] Draft'$gap'[x] Review' ]] || fail 'expected a blank line between tasks'
  [[ $plain == *'1. First'* && $plain == *'2. Next'* ]] || fail 'expected intact numbered markers'
  [[ $plain == *'│  Use'* && $plain == *'│  Key'* ]] || fail 'expected padded table cells'
  for snippet in 'def greet = "hello"' "printf '%s\\n' \"ready\"" '{ "retries": 3 }'; do
    [[ $plain == *"$snippet"* ]] || fail "missing rendered code: $snippet"
  done
  if [[ $name != rex-flexoki ]]; then
    distinct def '"hello"'; distinct printf "'%s\\n'"; distinct '"retries"' 3
  fi
  echo "$name: Glow rendered prose, links, lists, tables and code"
done

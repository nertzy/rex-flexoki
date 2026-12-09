#!/usr/bin/env bash
# Run from the repository root.
set -euo pipefail
export LC_ALL=C

checks=$(dirname "$0")/themes.jq

check_theme() {
  local mode=$1 name=rex-flexoki-$1 line key rgb slot
  local seen=' ' line_number=0
  local setting='^([a-z][a-z0-9-]*) = (#[[:xdigit:]]{6})$'
  local palette='^palette = ([0-9]|1[0-5])=(#[[:xdigit:]]{6})$'
  local -a args=()

  while IFS= read -r line || [[ -n $line ]]; do
    line_number=$((line_number + 1))
    line=${line%$'\r'}
    if [[ $line =~ $palette ]]; then
      key=${BASH_REMATCH[1]} rgb=${BASH_REMATCH[2]}
    elif [[ $line =~ $setting && ${BASH_REMATCH[1]} != palette ]]; then
      key=${BASH_REMATCH[1]} rgb=${BASH_REMATCH[2]}
    else
      printf 'rex/%s:%s: invalid palette entry or color setting: %s\n' "$name" "$line_number" "$line" >&2
      return 1
    fi
    if [[ $seen == *" $key "* ]]; then
      printf 'rex/%s:%s: duplicate entry for %s\n' "$name" "$line_number" "$key" >&2
      return 1
    fi
    seen+="$key "
    args+=(--arg "rex.$key" "$rgb")
  done < "rex/$name"

  for slot in {0..15}; do
    if [[ $seen != *" $slot "* ]]; then
      printf 'rex/%s: missing ANSI slot %s\n' "$name" "$slot" >&2
      return 1
    fi
  done

  jq -ner --arg mode "$mode" --arg name "$name" "${args[@]}" \
    --slurpfile pi "pi/$name.json" --slurpfile base glow/rex-flexoki.json \
    --slurpfile highlighted "glow/$name.json" -f "$checks"
}

check_theme light
check_theme dark

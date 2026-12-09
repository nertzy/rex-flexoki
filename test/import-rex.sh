#!/usr/bin/env bash
set -euo pipefail

# Record the CLI arguments, never import into a developer's real Rex app.
scratch=$(mktemp -d)
trap 'rm -rf "${scratch:?}"' EXIT
export PATH="$scratch:$PATH" REX_LOG="$scratch/actions" REX_CLIENTS
unset REX_CLIENT
cat > "$scratch/rex" <<'STUB'
#!/usr/bin/env bash
set -eu
if [[ "$*" == 'client ls --json' ]]; then
  printf '%s\n' "$REX_CLIENTS"
else
  [[ $# == 5 && $1 == -C && $3 == do && $4 == client.theme.import ]] || exit 2
  printf '%s %s\n' "$2" "$5" >> "$REX_LOG"
fi
STUB
chmod +x "$scratch/rex"
root=$(cd "$(dirname "$0")/.." && pwd)
app='{"client_id":"my-mac","info":{"kind":"app","platform":"macos"}}'
phone='{"client_id":"phone","info":{"kind":"app","platform":"ios"}}'
for REX_CLIENTS in "{\"clients\":[$phone]}" "{\"clients\":[$app,${app/my-mac/other-mac}]}"; do
  if bash "$root/script/import-rex.sh" > /dev/null 2>&1 || [[ -e $REX_LOG ]]; then
    echo 'Expected no imports without a unique Mac client.' >&2; exit 1
  fi
done
check_imports() {
  diff -u <(printf '%s path=%s/rex/rex-flexoki-%s\n' "$1" "$root" light "$1" "$root" dark) "$REX_LOG"
}
REX_CLIENTS="{\"clients\":[$phone,$app]}" bash "$root/script/import-rex.sh"
check_imports my-mac
: > "$REX_LOG"
REX_CLIENT=explicit REX_CLIENTS='invalid (must not list clients)' bash "$root/script/import-rex.sh"
check_imports explicit
printf '%s\n' 'Rex import: verified automatic selection, refusal, and explicit client.'

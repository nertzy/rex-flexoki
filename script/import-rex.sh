#!/usr/bin/env bash
set -euo pipefail

usage() { echo 'Usage: [REX_CLIENT=client-id] bash script/import-rex.sh'; }
case ${1:-} in
  -h|--help) usage; exit 0 ;;
  '') ;;
  *) usage >&2; exit 2 ;;
esac

root=$(cd "$(dirname "$0")/.." && pwd)
client=${REX_CLIENT:-}
if [[ -z $client ]]; then
  client=$(rex client ls --json | jq -er '
    [.clients[] | select(.info.kind == "app" and .info.platform == "macos")] |
    if length == 0 then error("Open Rex on this Mac, then retry.")
    elif length > 1 then error("Choose the local Mac app from rex client ls and set REX_CLIENT to its ID.")
    else .[0].client_id | select(type == "string" and length > 0) end')
fi

for appearance in light dark; do
  rex -C "$client" "do" client.theme.import "path=$root/rex/rex-flexoki-$appearance"
done

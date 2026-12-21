#!/bin/sh
set -u

case "${PWD:-}" in
  /Users/i/work/ifg|/Users/i/work/ifg/*)
    exec "$@"
    ;;
esac

# No-op MCP server when outside /Users/i/work/ifg
while IFS= read -r line; do
  # Skip notifications (no "id" field)
  case "$line" in
    *'"id"'*) ;;
    *) continue ;;
  esac

  id=$(printf '%s' "$line" | sed -En 's/.*"id"[[:space:]]*:[[:space:]]*("[^"]*"|[0-9]+).*/\1/p')
  [ -n "$id" ] || continue

  case "$line" in
    *'"method"'*'"initialize"'*)
      printf '{"jsonrpc":"2.0","id":%s,"result":{"protocolVersion":"2024-11-05","capabilities":{"tools":{}},"serverInfo":{"name":"ifg-disabled-noop","version":"1.0.0"}}}\n' "$id"
      ;;
    *'"method"'*'"tools/list"'*)
      printf '{"jsonrpc":"2.0","id":%s,"result":{"tools":[]}}\n' "$id"
      ;;
    *)
      printf '{"jsonrpc":"2.0","id":%s,"result":{}}\n' "$id"
      ;;
  esac
done

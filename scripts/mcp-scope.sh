#!/bin/sh
set -u

allowed=0
while [ $# -gt 0 ]; do
  if [ "$1" = "--" ]; then
    shift
    break
  fi
  prefix="${1%/}"
  shift
  case "${PWD:-}" in
    "$prefix"|"$prefix"/*)
      allowed=1
      ;;
  esac
done

if [ "$allowed" -eq 1 ] && [ $# -gt 0 ]; then
  exec "$@"
fi

# No-op MCP server when outside allowed path(s)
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
      printf '{"jsonrpc":"2.0","id":%s,"result":{"protocolVersion":"2024-11-05","capabilities":{"tools":{}},"serverInfo":{"name":"scoped-disabled-noop","version":"1.0.0"}}}\n' "$id"
      ;;
    *'"method"'*'"tools/list"'*)
      printf '{"jsonrpc":"2.0","id":%s,"result":{"tools":[]}}\n' "$id"
      ;;
    *)
      printf '{"jsonrpc":"2.0","id":%s,"result":{}}\n' "$id"
      ;;
  esac
done

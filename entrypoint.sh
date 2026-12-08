#!/bin/sh
set -e
PASSWORD="${TROJAN_PASSWORD:-$UUID}"
: "${PASSWORD:?TROJAN_PASSWORD or UUID env is required}"
WS_PATH="${WS_PATH:-/stream-b33da25e}"
cp /app/config.json /tmp/config.json
sed -i "s|__PASSWORD__|$PASSWORD|g" /tmp/config.json
sed -i "s|__WS_PATH__|$WS_PATH|g" /tmp/config.json
export WS_PATH
xray run -c /tmp/config.json &
exec /app/front

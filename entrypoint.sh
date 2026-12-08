#!/bin/sh
set -e
: "${UUID:?UUID env is required}"
WS_PATH="${WS_PATH:-/stream-b33da25e}"
cp /app/config.json /tmp/config.json
sed -i "s|__UUID__|$UUID|g" /tmp/config.json
sed -i "s|__WS_PATH__|$WS_PATH|g" /tmp/config.json
export WS_PATH
sing-box run -c /tmp/config.json &
exec /app/front

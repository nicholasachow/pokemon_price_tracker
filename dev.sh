#!/usr/bin/env bash
# Injects API keys from .env into a temp copy of index.html and serves it locally.
# Usage: ./dev.sh
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
source "$DIR/.env"

TMP="$DIR/.dev-index.html"
sed "s/%%TCG_API_KEY%%/$TCG_API_KEY/;s/%%PPT_API_KEY%%/$PPT_API_KEY/" "$DIR/index.html" > "$TMP"

echo "Serving at http://localhost:8000"
echo "Press Ctrl+C to stop"
cd "$DIR"
python3 -m http.server 8000 --bind 127.0.0.1 &
PID=$!

# Serve the injected file as index
mv index.html index.html.bak
mv "$TMP" index.html
trap "mv index.html.bak index.html 2>/dev/null; rm -f '$TMP'; kill $PID 2>/dev/null" EXIT

open http://localhost:8000
wait $PID

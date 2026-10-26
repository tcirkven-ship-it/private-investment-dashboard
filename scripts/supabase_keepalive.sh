#!/bin/bash
# Supabase keepalive: one lightweight REST request per run so the free-tier
# project does not pause after 7 days without API activity.
# Credentials are read from web/.env.local; nothing is printed.
#
# Installed system copy (used by the daily LaunchAgent, because macOS TCC
# blocks launchd from reading ~/Documents):
#   ~/Library/Application Support/Tihci/supabase_keepalive.sh
#   ~/Library/LaunchAgents/com.tihci.supabase-keepalive.plist
# To reinstall after rotating the anon key, regenerate the system copy from
# this script's logic, then: launchctl bootout gui/$(id -u) <plist>;
# launchctl bootstrap gui/$(id -u) <plist>
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
ENV_FILE="$ROOT/web/.env.local"

[ -f "$ENV_FILE" ] || exit 0

URL=$(grep '^NEXT_PUBLIC_SUPABASE_URL=' "$ENV_FILE" | head -1 | cut -d= -f2- | tr -d '"')
KEY=$(grep '^NEXT_PUBLIC_SUPABASE_ANON_KEY=' "$ENV_FILE" | head -1 | cut -d= -f2- | tr -d '"')

[ -n "$URL" ] || exit 0
[ -n "$KEY" ] || exit 0

# A tiny read against a public table counts as API activity.
CODE=$(curl -s -o /dev/null -w "%{http_code}" --max-time 20 \
  -H "apikey: $KEY" -H "Authorization: Bearer $KEY" \
  "$URL/rest/v1/benchmark_observations?select=ticker&limit=1")

echo "$(date -u +%Y-%m-%dT%H:%M:%SZ) keepalive HTTP $CODE"

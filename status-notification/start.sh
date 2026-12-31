#!/usr/bin/env bash
set -u

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
source "$SCRIPT_DIR/common.sh"

# 1通目をstartingで投稿する
response="$(slack_api 5 chat.postMessage "$(parent_payload starting)")" || exit 1

THREAD_TS="$(
    printf '%s' "$response" |
        python3 -c 'import json, sys; print(json.load(sys.stdin)["ts"])'
)"
printf '%s\n' "$THREAD_TS" > "$SECRETS_DIR/slack-thread-ts"
chmod 600 "$SECRETS_DIR/slack-thread-ts"

slack_api 5 reactions.add \
    "$(reaction_payload "$THREAD_TS" rocket)" >/dev/null || true

# SSH接続可能になるまで最大3分待つ
deadline=$((SECONDS + 180))
while [ "$SECONDS" -lt "$deadline" ]; do
    TAILSCALE_IP="$(tailscale ip -4 2>/dev/null | head -n 1)"

    if [ -n "$TAILSCALE_IP" ] &&
        timeout 2 bash -c "exec 3<>/dev/tcp/$TAILSCALE_IP/22" 2>/dev/null; then
        break
    fi

    sleep 2
done

if [ "$SECONDS" -ge "$deadline" ]; then
    echo "SSH did not become available within 3 minutes" >&2
    exit 1
fi

# Startedを投稿し、1通目をrunningへ更新する
now="$(TZ=Asia/Tokyo date '+%Y-%m-%d %H:%M:%S JST')"
started_text="Started
$now"

slack_api 5 chat.postMessage \
    "$(thread_payload "$THREAD_TS" "#66B280" "$started_text")" >/dev/null || exit 1

slack_api 5 chat.update \
    "$(parent_payload running "$THREAD_TS")" >/dev/null || true
slack_api 5 reactions.remove \
    "$(reaction_payload "$THREAD_TS" rocket)" >/dev/null || true
slack_api 5 reactions.add \
    "$(reaction_payload "$THREAD_TS" white_check_mark)" >/dev/null || true

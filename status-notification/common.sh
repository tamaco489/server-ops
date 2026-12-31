# start.shとstop.shで共通して使う定義
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
SECRETS_DIR="$REPO_DIR/tmp/secrets"

TOKEN="$(cat "$SECRETS_DIR/slack-bot-token")"
CHANNEL_ID="$(cat "$SECRETS_DIR/slack-channel-id")"
HOSTNAME_VALUE="$(hostname)"
MODEL="$(cat /sys/devices/virtual/dmi/id/product_name 2>/dev/null || echo unknown)"

# Slack APIへ投稿する。失敗したら指定間隔で最大3回試す
slack_api() {
    local retry_interval="$1"
    local method="$2"
    local payload="$3"

    for _ in 1 2 3; do
        if curl -fsS -X POST "https://slack.com/api/$method" \
            -H "Authorization: Bearer $TOKEN" \
            -H "Content-Type: application/json; charset=utf-8" \
            --data "$payload"; then
            return 0
        fi
        sleep "$retry_interval"
    done

    return 1
}

# 1通目の投稿と更新に使う内容を作る
parent_payload() {
    local status="$1"
    local thread_ts="${2:-}"

    python3 - "$CHANNEL_ID" "$HOSTNAME_VALUE" "$MODEL" "$status" "$thread_ts" <<'PYEOF'
import json
import sys

channel, hostname, model, status, thread_ts = sys.argv[1:]
text = f"Server Status\nserver: {hostname} ({model})\nstatus: {status}"
payload = {
    "channel": channel,
    "attachments": [{"color": "#FF69B4", "text": text}],
}
if thread_ts:
    payload["ts"] = thread_ts
print(json.dumps(payload))
PYEOF
}

# スレッドへの投稿内容を作る
thread_payload() {
    local thread_ts="$1"
    local color="$2"
    local text="$3"

    python3 - "$CHANNEL_ID" "$thread_ts" "$color" "$text" <<'PYEOF'
import json
import sys

channel, thread_ts, color, text = sys.argv[1:]
print(json.dumps({
    "channel": channel,
    "thread_ts": thread_ts,
    "attachments": [{"color": color, "text": text}],
}))
PYEOF
}

# リアクションの追加と削除に使う内容を作る
reaction_payload() {
    local thread_ts="$1"
    local name="$2"

    python3 - "$CHANNEL_ID" "$thread_ts" "$name" <<'PYEOF'
import json
import sys

channel, thread_ts, name = sys.argv[1:]
print(json.dumps({
    "channel": channel,
    "timestamp": thread_ts,
    "name": name,
}))
PYEOF
}

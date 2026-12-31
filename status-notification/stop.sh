#!/usr/bin/env bash
set -u

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
source "$SCRIPT_DIR/common.sh"

THREAD_TS="$(cat "$SECRETS_DIR/slack-thread-ts" 2>/dev/null || true)"
[ -n "$THREAD_TS" ] || exit 0

# Shutting downを投稿する。失敗してもシャットダウンを止めない
now="$(TZ=Asia/Tokyo date '+%Y-%m-%d %H:%M:%S JST')"
shutting_down_text="Shutting down
$now"

slack_api 2 chat.postMessage \
    "$(thread_payload "$THREAD_TS" "#74C1EC" "$shutting_down_text")" >/dev/null || true

# 1通目をstoppedへ更新する
slack_api 2 chat.update \
    "$(parent_payload stopped "$THREAD_TS")" >/dev/null || true
slack_api 2 reactions.remove \
    "$(reaction_payload "$THREAD_TS" white_check_mark)" >/dev/null || true
slack_api 2 reactions.remove \
    "$(reaction_payload "$THREAD_TS" rocket)" >/dev/null || true
slack_api 2 reactions.add \
    "$(reaction_payload "$THREAD_TS" no_entry)" >/dev/null || true

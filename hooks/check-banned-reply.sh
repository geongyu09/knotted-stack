#!/bin/bash
# Stop hook — 마지막 채팅 답변에서 rules/writing-rules.md 금지 패턴을 찾는다.
# 모드는 reply-check-mode.sh가 사용자 요청으로 바꾼 ~/.knotted-stack/reply-check를 따른다.
#   on: decision:"block"으로 위반 목록을 돌려보내 고친 답변을 다시 쓰게 한다.
#   warn: 답변은 다시 쓰지 않고 위반 표현만 사용자 화면에 알린다.
#   off(기본, 모드 파일이 없을 때): 검사하지 않는다.

INPUT=$(cat)
MODE=$(cat "$HOME/.knotted-stack/reply-check" 2>/dev/null || echo off)
[ "$MODE" = "off" ] && exit 0
# 다시 쓴 답변까지 막으면 끝없이 반복될 수 있으므로 한 번만 검사한다.
[ "$(echo "$INPUT" | jq -r '.stop_hook_active')" = "true" ] && exit 0
MSG=$(echo "$INPUT" | jq -r '.last_assistant_message // empty')
[ -n "$MSG" ] || exit 0

DIR="$(cd "$(dirname "$0")" && pwd)"
VIOLATIONS=$(printf '%s\n' "$MSG" | awk -v quotes=1 -f "$DIR/prose-lines.awk" | grep -E -f "$DIR/banned-patterns.txt" | head -15)
[ -n "$VIOLATIONS" ] || exit 0

if [ "$MODE" = "warn" ]; then
  jq -n --arg v "$VIOLATIONS" '{systemMessage: ("답변 검사(경고): 금지 표현이 들어 있습니다.\n" + $v)}'
else
  jq -n --arg v "$VIOLATIONS" --arg r "$(dirname "$DIR")/rules/writing-rules.md" \
    '{decision: "block", reason: ("금지 패턴 위반(" + $r + "): 방금 답변에서 아래 표현이 발견되었습니다. 규칙 파일의 anti-pattern 목록을 다시 읽고, 해당 문장을 다른 표현으로 고친 답변을 다시 쓰세요.\n\n" + $v)}'
fi
exit 0

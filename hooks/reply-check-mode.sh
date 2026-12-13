#!/bin/bash
# UserPromptSubmit hook — 사용자가 "답변 검사 꺼줘"처럼 직접 요청할 때만 답변 검사 모드를 바꾼다.
# 모델은 이 훅을 부를 수 없으므로, 훅에 막힌 모델이 스스로 검사를 끄지 못한다.
# 모드 파일은 check-banned-reply.sh가 답변을 마칠 때마다 읽는다. 파일이 없으면 off다.

PROMPT=$(jq -r '.prompt // empty')
# 여러 줄 메시지는 요청 문장이 아니므로 무시한다.
[[ "$PROMPT" == *$'\n'* ]] && exit 0

# 메시지 전체가 요청 문장일 때만 반응한다. "답변 검사를 끄면 어떻게 돼?" 같은 질문은 무시한다.
HEAD='^ *((이제|잠깐|다시|일단) )?(답변|금지 ?(표현|패턴)) ?검사 ?(를|는|은)? ?(좀 )?'
TAIL=' *[.!~]*$'
MODE_FILE="$HOME/.knotted-stack/reply-check"
CURRENT=$(cat "$MODE_FILE" 2>/dev/null || echo off)

if printf '%s' "$PROMPT" | grep -qE "${HEAD}(꺼|끄)( ?줘| ?주세요| ?줄래\??|자|기)?${TAIL}"; then
  MODE=off
elif printf '%s' "$PROMPT" | grep -qE "${HEAD}켜( ?줘| ?주세요| ?줄래\??|자|기)?${TAIL}"; then
  MODE=on
elif printf '%s' "$PROMPT" | grep -qE "${HEAD}(경고 ?(모드)?로|경고만)( ?(바꿔|해|전환해)?( ?줘| ?주세요)?)?${TAIL}"; then
  MODE=warn
elif printf '%s' "$PROMPT" | grep -qE "${HEAD}(상태|모드)( ?(알려 ?줘|보여 ?줘|확인))?\??${TAIL}"; then
  MODE=""
else
  exit 0
fi

label() { case "$1" in on) echo "켜짐(위반하면 답변을 다시 씀)" ;; warn) echo "경고(위반 표현만 알림)" ;; off) echo "꺼짐" ;; *) echo "$1" ;; esac; }

if [ -n "$MODE" ]; then
  mkdir -p "$(dirname "$MODE_FILE")" && printf '%s\n' "$MODE" > "$MODE_FILE"
  MSG="답변 검사를 $(label "$MODE")으로 바꿨습니다. 모든 프로젝트에 적용되며, 다음 답변부터 반영됩니다."
else
  MSG="답변 검사: $(label "$CURRENT")"
fi

# 모드 변경 요청은 모델에 보내지 않고 사용자 화면에만 결과를 보여 준다.
jq -n --arg m "$MSG" '{decision: "block", reason: $m}'
exit 0

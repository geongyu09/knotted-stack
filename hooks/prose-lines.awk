# 금지 패턴 검사 전처리: 코드 블록 내부 제외, 인라인 코드·HTML 주석 마커·URL 제거,
# 마크다운 구분선/표 구분 행/frontmatter 경계(--- 등) 제외.
# URL은 금지 패턴(예: `--`)이 아니라 링크 주소이므로 통째로 지운다
# (Storybook 프리뷰 `fe-feature--369.…` 같은 봇 생성 링크가 매번 걸리던 문제).
# quotes=1이면 큰따옴표 안도 지운다. 답변에서 금지 표현을 인용할 때 걸리지 않게 하려는 것이다.
/^```/ { code = !code; next }
code { next }
{
  line = $0
  gsub(/`[^`]*`/, "", line)
  if (quotes) gsub(/"[^"]*"/, "", line)
  gsub(/<!--|-->/, "", line)
  gsub(/https?:\/\/[^ \t)>\]"\x27]+/, "", line)
  if (line ~ /^[ \t]*[-|: \t]+$/) next
  print NR ": " line
}

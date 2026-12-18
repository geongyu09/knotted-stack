# knotted-stack

개인 하네스 스택을 담은 Claude Code 플러그인입니다. 세션이 시작될 때 짧은 라우팅 지시문을 넣고, 조건에 맞는 진입 스킬이 필요한 파일만 골라 읽습니다.

## 구성

| 영역 | 경로 | 내용 |
| --- | --- | --- |
| 라우팅 | `hooks/routing.md` | 조건과 스킬을 짝지은 표입니다. |
| 개발 | `skills/knot-mode/` | 진입 스킬, 개발 기본 규칙 `ponytail.md`, 플레이북 3개, 원칙 3개입니다. |
| 위임 | `skills/delegate/` | 위임 스킬, 작업자 규칙 `worker.md`, 프로필 `profiles.json`, 실행기 `scripts/agent.sh`입니다. |
| 설명 | `skills/how/`, `skills/why/`, `skills/teach/` | 동작 방식, 결정의 근거, 둘을 엮은 설명입니다. |
| 커밋 | `skills/commit/` | 변경 사항을 확인해 커밋 메시지를 제안하고, 승인을 받은 뒤 커밋과 푸시를 합니다. |
| 로드맵 | `skills/roadmap-init/` | 기획 문서를 받아 프로젝트에 SSOT 스킬 `spec`, 로드맵 스킬 `roadmap`, SSOT 규칙, 포인터만 담은 CLAUDE.md를 만듭니다. `/knotted-stack:roadmap-init`으로 직접 호출할 때만 실행됩니다. |
| 유튜브 | `skills/youtube-transcript-extractor/` | 유튜브 링크에서 자막을 텍스트 파일로 뽑고, 문제 정의와 해결 방식을 분석합니다. `youtube-transcript-api`, `beautifulsoup4`, `requests`가 필요합니다. |
| 면접 | `skills/interview-bundle/` | 이력서와 공고 같은 재료를 받아 면접관 지침, 질문지, 재료 원문을 모의 면접용 md 파일 하나로 묶습니다. |
| 맛집 | `skills/restaurant-finder/` | 지역, 날짜와 시간, 인원, 메뉴, 음주 여부를 받아 평점과 리뷰, 영업시간, 메뉴 가격을 확인한 식당을 메뉴 종류별 네이버 지도 링크와 인당 가격, 예상 웨이팅 시간으로 정리합니다. |
| 글쓰기 | `skills/writing-draft-outline/`, `skills/writing-draft-actualization/`, `skills/proofread/`, `skills/humanize-korean/` | 개요, 본문 작성, 첨삭, AI 문체 제거입니다. |
| 글쓰기 에이전트 | `agents/` | 문장 흐름 편집, 문장 비평, humanize 3종입니다. |
| 글쓰기 규칙 | `rules/writing-rules.md`, `hooks/check-banned-patterns.sh`, `hooks/check-banned-reply.sh`, `hooks/reply-check-mode.sh`, `hooks/prose-lines.awk`, `hooks/banned-patterns.txt` | 규칙 문서와, `.md`를 쓰거나 고칠 때와 답변을 마칠 때 금지 표현을 막는 훅입니다. |
| 규칙 관리 | `skills/add-banned-pattern/`, `skills/update-banned-patterns/` | 금지 표현 추가와 훅 정규식 동기화입니다. |

## 설치

```text
/plugin marketplace add geongyu09/knotted-stack
/plugin install knotted-stack@knotted-stack
```

새 버전을 받으려면 `claude plugin update knotted-stack@knotted-stack`을 실행합니다.

## 답변 검사 모드

답변을 마칠 때 금지 표현을 검사하는 Stop 훅은 설치 직후에는 꺼져 있으며, 채팅창에 `답변 검사 켜줘`를 입력해야 동작합니다. 켜진 상태에서 위반이 나오면 원래 답변 뒤에 고친 답변이 한 번 더 출력됩니다. 모드는 사용자가 채팅창에 표의 문장을 입력할 때만 UserPromptSubmit 훅이 바꾸며, 모델은 이 훅을 실행할 수 없습니다. 입력한 문장은 모델에 전달되지 않고 결과만 화면에 표시되며, 모든 프로젝트에 적용됩니다.

| 입력 | 모드 |
| --- | --- |
| `답변 검사 켜줘` | 켜짐: 위반하면 답변을 다시 쓰게 합니다. |
| `답변 검사 경고로 바꿔줘` | 경고: 답변은 다시 쓰지 않고 위반 표현만 알립니다. |
| `답변 검사 꺼줘` | 꺼짐: 검사하지 않습니다. |
| `답변 검사 상태` | 지금 모드를 보여 줍니다. |

"답변 검사" 대신 "금지 표현 검사"나 "금지 패턴 검사"라고 써도 되고, "꺼 줘", "끄자", "꺼줄래?"처럼 어미를 바꿔도 됩니다. 메시지 전체가 이 요청 문장 한 줄일 때만 반응하므로 "답변 검사를 끄면 어떻게 돼?" 같은 질문에는 반응하지 않습니다. 모드는 `~/.knotted-stack/reply-check`에 저장됩니다.

## 라이선스

MIT 라이선스로 배포합니다. 원문은 `LICENSE`에 있습니다.

## 점검

```sh
bash skills/delegate/scripts/agent.test.sh
claude plugin validate .
```

## 가져온 자료

- `skills/knot-mode/ponytail.md`는 ponytail(MIT, DietrichGebert)에서 가져왔습니다.
- 라이선스 원문은 `licenses/`에 있습니다.

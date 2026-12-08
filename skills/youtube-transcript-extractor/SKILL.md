---
name: youtube-transcript-extractor
description: 유튜브 영상 링크에서 자막과 스크립트를 추출하여 텍스트 파일로 저장합니다.
user-invocable: true
---

# Youtube Script Extractor

## 목적
사용자가 개발 컨퍼런스 등의 유튜브 URL을 제공하며 스크립트 추출이나 요약을 요청할 때, 파이썬 코드를 실행하여 영상의 전체 텍스트를 확보합니다.

## 실행 규칙
1. 사용자가 유튜브 URL을 제시하면 즉시 `python3 "${CLAUDE_SKILL_DIR}/extract_script.py" "[URL]"` 명령어를 실행하십시오. `ModuleNotFoundError`가 나면 `python3 -m pip install youtube-transcript-api beautifulsoup4 requests`로 의존성을 설치한 뒤 다시 실행하십시오.
2. 실행이 완료되어 텍스트 파일이 생성되면 해당 파일의 전체 내용을 읽어 대화 컨텍스트에 포함시키십시오.
3. 확보한 스크립트 내용을 바탕으로, 뛰어난 개발자들이 기존 시스템의 한계와 문제를 어떻게 정의하고 어떤 방식으로 해결책을 도출했는지 그 핵심 패턴을 분석하여 출력하십시오.

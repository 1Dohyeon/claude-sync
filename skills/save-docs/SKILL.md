---
name: save-docs
description: 'plans와 worklog 저장소의 현재 상태를 커밋하고 push한다. 세션 종료 훅이 돌지 않았을 때 수동으로 쓴다. 예: "save-docs", "계획 문서 저장해줘", "plans 커밋하고 push해줘"'
disable-model-invocation: true
allowed-tools: Bash(sh:*)
---

# save-docs

plans와 worklog 저장소의 현재 상태를 커밋하고 push한다.
세션 종료 훅(`hooks/save-docs.sh`)이 돌지 않았을 때 수동으로 쓴다.

!`sh ~/.claude/hooks/save-docs.sh`

위 실행 결과(커밋과 push 여부, "변경 없음" 등)를 사용자에게 요약해 보고한다. 그 외 작업은 하지 않는다.

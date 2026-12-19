---
name: work-mode
description: '개발 작업을 시작할 때 사용한다. 사용자가 건넨 것(기획 요청, 기획 문서 원문이나 링크, 구현이나 수정 요청)을 보고 읽을 playbook을 고른다. 기획, 요청 분석, 설계, 기능 추가, 버그 수정에 쓴다. 예: "기획해줘", "이 문서 분석해줘", "기능 추가해줘", "이 버그 고쳐줘", "개발 진행해"'
---

# work-mode

## 1. 일의 출발점을 구분한다

사용자가 건넨 것을 보고 읽을 문서를 정한다.

- 기획을 부탁했으면 [planning](playbooks/planning.md)을 읽는다. 끝나면 [triage](playbooks/triage.md)로 간다.
- 기획 문서 원문이 대화에 붙어 있으면 그 원문을 읽고 [triage](playbooks/triage.md)로 간다.
- 기획 문서 링크를 줬으면 MCP 등으로 읽고 [triage](playbooks/triage.md)로 간다.
  - 읽을 도구가 없으면 사용자에게 원문을 붙여 달라고 요청한다.
  - 읽지 못한 본문을 추측으로 채우지 않는다.
- 구현이나 수정을 바로 요청했으면 [triage](playbooks/triage.md)로 간다.

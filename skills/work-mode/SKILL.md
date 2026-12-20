---
name: work-mode
description: '개발 작업을 시작할 때 사용한다. 사용자가 건넨 것(기획 요청, 요청 문서 원문이나 링크, 구현이나 수정 요청)을 보고 읽을 playbook을 고른다. 기획, 요청 분석, 설계, 기능 추가, 버그 수정, 작업 마무리(done 처리)에 쓴다. 예: "기획해줘", "이 문서 분석해줘", "기능 추가해줘", "이 버그 고쳐줘", "개발 진행해", "done 처리해줘"'
---
# work-mode

- FLOW의 진입점은 예시 상황이지 절대적인 규칙은 아니다.
- 진입점에 맞는 FLOW를 읽고, FLOW 안의 번호 순서대로 문서를 읽으며 진행한다.

## FLOW 1. 요청 문서를 이해하고, 개발을 진행한다.

- 진입점: 사용자가 요청 문서 원문 또는 링크를 전달하며, "요청사항 분석해줘", "~ 계획 문서 읽고 개발 진행해줘"라고 요청한다.
- 전달한 문서가 이미 개발 계획 문서이면 1번과 2번을 건너뛰고 3번으로 간다.
- 아래 순서로 읽고 진행한다.
  1. [understand-requests.md](playbooks/understand-requests.md): 요청 문서를 읽고, 작업 규모를 파악하고, 사용자에게 어떻게 답할지 알려 준다.
  2. 규모가 standard 이상이면 [make-dev-plans.md](playbooks/make-dev-plans.md): 요청 문서를 바탕으로 개발 계획 문서를 수립하고 저장한다.
  3. [develop.md](playbooks/develop.md): 개발 계획을 확인하고, 개발을 진행하고, 검증하고, 보고한다.

## FLOW 2. 대화로 기획하고, 개발을 진행한다.

- 진입점: 사용자가 요청 문서 없이 "~ 기능 추가 및 수정하고 싶어", "~ 기능 개발해줘"라고 요청한다.
- 아래 순서로 읽고 진행한다.
  1. [planning.md](playbooks/planning.md): 사용자와 요청을 구체화하고, 빠진 부분을 채운다.
  2. 규모가 standard 이상이면 [make-dev-plans.md](playbooks/make-dev-plans.md): 정리한 요구를 바탕으로 개발 계획 문서를 수립하고 저장한다.
  3. [develop.md](playbooks/develop.md): 개발 계획을 확인하고, 개발을 진행하고, 검증하고, 보고한다.

## FLOW 3. 작업을 끝낸다

- 진입점: 사용자가 "done 처리해줘", "작업 끝났어, 정리해줘"라고 요청한다.
- [finish-working.md](playbooks/finish-working.md): 계획 문서를 done으로 옮겨 저장하고, worktree와 로컬 브랜치를 정리한다.
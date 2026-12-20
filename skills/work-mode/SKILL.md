---
name: work-mode
description: '개발 작업을 시작할 때 사용한다. 사용자가 건넨 것(기획 요청, 요청 문서 원문이나 링크, 구현이나 수정 요청)을 보고 읽을 playbook을 고른다. 기획, 요청 분석, 설계, 기능 추가, 버그 수정, 작업 마무리(done 처리), 리뷰에 쓴다. 예: "기획해줘", "이 문서 분석해줘", "기능 추가해줘", "이 버그 고쳐줘", "개발 진행해", "done 처리해줘", "이 PR 리뷰해줘", "3번 PR 리뷰해줘"'
---
# work-mode

- FLOW의 진입점은 예시 상황이지 절대적인 규칙은 아니다.
- 진입점에 맞는 FLOW를 읽고, FLOW 안의 번호 순서대로 문서를 읽으며 진행한다.
- 이미 진행 중인 작업의 뒤 단계(예: "done 처리해줘")를 요청받으면 그 FLOW의 해당 번호부터 읽는다.

## FLOW 1. 요청 문서를 이해하고, 개발을 진행한다.

- 진입점: 사용자가 요청 문서 원문 또는 링크를 전달하며, "요청사항 분석해줘", "~ 계획 문서 읽고 개발 진행해줘"라고 요청한다.
- 전달한 문서가 이미 개발 계획 문서이면 1번과 2번을 건너뛰고 3번으로 간다. requirements.md, design.md, tasks.md 형식이 아니면 standard로 보고, 브랜치와 베이스가 적혀 있지 않으면 추천과 함께 묻는다.
- 아래 순서로 읽고 진행한다.
  1. [understand-requests.md](playbooks/understand-requests.md): 요청 문서를 읽고, 작업 규모를 파악하고, 사용자에게 어떻게 답할지 알려 준다.
  2. 규모가 standard이면 [make-dev-plans.md](playbooks/make-dev-plans.md): 요청 문서를 바탕으로 개발 계획 문서를 수립하고 저장한다.
  3. [develop.md](playbooks/develop.md): 개발 계획을 확인하고, 개발을 진행하고, 검증하고, 보고한다.
  4. 사용자가 done 처리를 요청하면 [finish-working.md](playbooks/finish-working.md): 계획 문서를 done으로 옮겨 저장하고, worktree와 로컬 브랜치를 정리한다.

## FLOW 2. 대화로 기획하고, 개발을 진행한다.

- 진입점: 사용자가 요청 문서 없이 "~ 기능 추가 및 수정하고 싶어", "~ 기능 개발해줘"라고 요청한다.
- planning으로 정한 기획이 문서(노션, md 등)로 나왔으면 2번으로 가고, 대화로만 정해졌으면 2번을 건너뛰고 3번으로 간다. 규모가 standard가 아니면 3번을 건너뛰고 4번으로 간다.
- 아래 순서로 읽고 진행한다.
  1. [planning.md](playbooks/planning.md): 사용자와 요청을 구체화하고, 빠진 부분을 채운다.
  2. 기획 문서가 산출물로 나왔으면 [understand-requests.md](playbooks/understand-requests.md): 그 기획 문서를 요청 문서로 읽고, 작업 규모를 파악하고, 사용자에게 어떻게 답할지 알려 준다.
  3. 규모가 standard이면 [make-dev-plans.md](playbooks/make-dev-plans.md): 정리한 요구를 바탕으로 개발 계획 문서를 수립하고 저장한다.
  4. [develop.md](playbooks/develop.md): 개발 계획을 확인하고, 개발을 진행하고, 검증하고, 보고한다.
  5. 사용자가 done 처리를 요청하면 [finish-working.md](playbooks/finish-working.md): 계획 문서를 done으로 옮겨 저장하고, worktree와 로컬 브랜치를 정리한다.

## FLOW 3. 올라온 PR을 리뷰한다

- 진입점: 사용자가 PR 번호나 링크를 주며 리뷰를 요청한다. 남이 올린 PR과 내가 올린 PR 모두 해당한다. 예: "3번 PR 리뷰해줘", PR 링크
- [review-code.md](playbooks/review-code.md)를 읽고 올라온 PR을 범위로 리뷰한다.

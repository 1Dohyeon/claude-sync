# claude-sync v2.0

Claude Code 개인 설정 저장소의 2.0 버전이다. [pstack](https://github.com/cursor/plugins/tree/main/pstack)(Claude 포팅: [pstack-claude](https://github.com/michael-denyer/pstack-claude))의 구조를 참고해 처음부터 다시 만들었다. 플러그인으로 설치하지 않고, 필요한 부분만 개인 스킬로 옮겼다.

## 구조

진입점 스킬 하나가 작업 종류를 판단해 playbook을 고르고, playbook이 필요할 때 도구 스킬을 읽는다.

```
claude-sync (v2.0)
├── CLAUDE.md                  # 최소한만: 답변 언어, "개발 작업은 dev-mode 스킬로" 한 줄
├── settings.json              # 권한, 훅 등록
├── .gitignore
├── hooks/
│   ├── push-guard.sh          # 현재 브랜치와 push 대상 브랜치 이름이 다르면 차단
│   └── md-no-em-dash.sh       # md 파일에 엠대시를 쓰지 못하게 차단
├── rules/
│   ├── common/                # 항상 로드: working, response, memory, environments
│   ├── py/                    # *.py, *.pyi를 다룰 때만 로드
│   └── ts/                    # *.ts, *.tsx, *.js, *.jsx를 다룰 때만 로드
├── agents/
│   └── worker.md              # 구현을 맡는 서브에이전트
└── skills/
    ├── dev-mode/              # 진입점
    │   ├── SKILL.md           # 작업 종류 판단, playbook 선택, 자율성 규칙
    │   ├── worker-rules.md    # 서브에이전트가 처음에 읽을 규칙
    │   └── playbooks/
    │       ├── starting-work.md     # worktree 만들기, base 브랜치를 묻고 추천
    │       ├── task-analysis.md     # 노션 등 task 링크 분석, 규모 판단, 계획 문서
    │       ├── planning-with-dev.md # 기획과 개발을 함께 하는 작업
    │       ├── feature.md           # 영향 추적, 데이터 형태, 병렬화 체크포인트, 검증
    │       ├── bug-fix.md           # 재현, 원인 이분 탐색, 회귀 테스트, focused-fix 예외
    │       ├── refactoring.md
    │       ├── investigation.md
    │       ├── opening-a-pr.md      # PR 대상 브랜치 확인, PR 본문, push
    │       ├── pr-followup.md       # 리뷰 코멘트, CI 대응
    │       └── finishing-work.md    # "done 처리해줘": plans done 처리, worktree 정리
    ├── how/                   # 코드가 어떻게 동작하는지 설명
    ├── why/                   # 커밋과 PR 기록으로 왜 그렇게 되었는지 답함
    ├── architect/             # 코드 전에 타입, 시그니처, 모듈 경계를 잡음
    └── tdd/                   # 실패하는 테스트 먼저, RED와 GREEN 확인
```

- git 작업(worktree, push, PR)은 별도 스킬로 두지 않고 `starting-work`, `opening-a-pr`, `finishing-work` playbook에 넣는다. 작업 playbook이 시작과 끝에서 이 playbook들을 부른다.
- 회사마다 다른 규칙(브랜치 컨벤션, 공유 QA DB 마이그레이션 규칙 등)은 이 저장소가 아니라 해당 저장소의 CLAUDE.md, AGENTS.md에 둔다.

## 작업 흐름의 갈림길

- 계획을 승인받은 뒤에는 묻지 않고 진행한다. 다만 아래 두 가지는 되돌릴 수 있더라도 저장소 근거(원격 브랜치, 최근 머지된 PR의 base, CLAUDE.md)를 바탕으로 추천안을 내고 묻는다.
  - worktree의 base 브랜치
  - PR 대상 브랜치
- base와 PR 대상이 같으면 시작할 때 한 번만 묻는다. stacked PR처럼 다르면 PR을 올릴 때 다시 묻는다.

## push 안전장치

- worktree를 만들 때 브랜치에 upstream을 잡지 않는다(`--no-track`). 첫 push는 `git push -u origin <같은 이름>`으로 한다.
- `hooks/push-guard.sh`는 현재 브랜치 이름과 push 대상 브랜치 이름이 다르면 push를 막는다. base 브랜치(develop 등)를 upstream으로 둔 worktree에서 push해 base 브랜치에 들어가는 사고를 막기 위한 것이다. 개인 저장소에서 main에 직접 push하는 경우는 이름이 같으므로 막지 않는다.
  - 대상 브랜치는 refspec이 있으면 그 대상(`HEAD:develop`이면 develop), 없으면 현재 브랜치의 upstream으로 정한다.
  - 대상 브랜치 이름이 현재 브랜치와 다르면 차단한다.
  - 삭제 push(`--delete`, `-d`, `:<branch>`)와 태그 push는 통과시킨다.
  - force push(`--force`, `-f`, `--force-with-lease`, `+<refspec>`)와 detached HEAD는 확인 창을 띄운다. 한 명령에 `git push`가 둘 이상이거나 명령을 해석하지 못해도 확인 창을 띄운다.

## finishing-work ("done 처리해줘")

1. 지금 세션의 worktree와 브랜치를 대상으로 삼는다.
2. 상태를 점검한다: 커밋하지 않은 변경, push하지 않은 커밋(`git ls-remote`로 원격 SHA를 직접 조회해 비교), 이 브랜치의 PR(`gh pr list --head <branch> --state all`), worktree를 지우면 함께 사라지는 것.
3. `$PLANS_PATH/{owner}/{repo}/{branch}/`를 `$PLANS_PATH/done/{owner}/{repo}/{branch}/YYYYMMDDHHmm/`로 옮기고, plans 저장소를 커밋하고 push한다.
4. 아래 조건을 모두 만족하면 worktree와 로컬 브랜치를 지운다.
   - 커밋하지 않은 변경이 없다(추적하지 않는 파일 포함).
   - 로컬 HEAD가 원격 브랜치와 같다.
   - PR이 올라가 있다(열림 또는 머지).
   - skip-worktree, assume-unchanged 파일, stash, 멈춘 rebase나 merge가 없다.
   - 다른 곳에 없을 수 있는 ignored 파일(`.env` 등)이 없다. 메인 클론을 가리키는 심링크는 괜찮다.
   - reflog에만 있는 커밋이 없고, worktree가 잠겨 있지 않다.
5. worktree와 로컬 브랜치를 지운 뒤, 원격 브랜치도 지울지 사용자에게 yes 또는 no로 묻는다. PR이 열려 있으면 원격 브랜치를 지울 때 PR이 닫힌다는 점을 질문에 함께 적는다. yes면 지우고, no면 남긴다.
6. 조건에 걸리면 worktree는 남기고 plans만 처리한다. 커밋이나 push로 우회하지 않는다.
7. 옮긴 경로, 지운 worktree와 브랜치, 남겨 둔 것과 그 이유를 보고한다.

- worktree는 만든 도구로 지운다(예: belloga로 만든 worktree는 `belloga worktree remove`). `git worktree remove`에는 `--force`를 쓰지 않는다.
- PR이 열린 채 worktree를 지운 뒤 리뷰 코멘트가 달리면, `pr-followup`이 남아 있는 원격 브랜치로 worktree를 다시 만든다.

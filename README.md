# claude-sync v2.0

## Install

Claude에게 아래 한 줄을 그대로 전달합니다.

```
https://github.com/1Dohyeon/claude-sync 읽고 설치해줘
```

설치 절차는 Claude가 [SETTING_GUIDE.md](SETTING_GUIDE.md)를 따라 진행합니다.

## 구조

진입점 스킬 하나가 작업 종류를 판단해 playbook을 고르고, playbook이 필요할 때 도구 스킬을 읽는다.

```
claude-sync
├── CLAUDE.md                  # 최소한만: 답변 언어, "개발 작업은 dev-mode 스킬로" 한 줄
├── settings.json              # 권한, 훅 등록(PreToolUse, SessionStart, SessionEnd)
├── .gitignore
├── .env.example               # 기기별 경로 값의 기본값. .env(gitignore)로 복사해 이 기기 값을 적음
├── hooks/
│   ├── push-guard.sh          # 현재 브랜치와 push 대상 브랜치 이름이 다르면 차단
│   ├── md-no-em-dash.sh       # md 파일에 엠대시를 쓰지 못하게 차단
│   ├── save-docs.sh           # 세션 종료 때 plans, worklog 저장소를 커밋하고 push
│   ├── env-context.sh         # 세션 시작 때 경로 값을 컨텍스트와 환경 변수로 넣음
│   └── environment-path.sh    # .env(없으면 .env.example)의 경로 값을 읽는 함수
├── rules/
│   ├── common/                # 항상 로드: working, response, memory
│   ├── py/                    # *.py, *.pyi를 다룰 때만 로드
│   └── ts/                    # *.ts, *.tsx, *.js, *.jsx를 다룰 때만 로드
├── agents/
│   └── worker.md              # 구현을 맡는 서브에이전트
├── mods/
│   └── context-band/          # 컨텍스트 사용량 막대 mod
├── templates/                 # 계획 문서 틀: requirements.md, design.md, tasks.md
└── skills/
    ├── dev-mode/              # 진입점
    │   ├── SKILL.md           # 작업 종류 판단, playbook 선택, 자율성 규칙
    │   ├── worker-rules.md    # 서브에이전트가 처음에 읽을 규칙
    │   ├── plans.md           # 계획 문서의 위치, 찾는 순서, 세 문서 형식, 결정 기록
    │   └── playbooks/
    │       ├── starting-work.md     # worktree 만들기, base 브랜치를 묻고 추천
    │       ├── task-analysis.md     # 노션 등 task 링크 분석, 유형과 규모, PR 구조, 계획 문서 승인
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
    ├── tdd/                   # 실패하는 테스트 먼저, RED와 GREEN 확인
    └── save-docs/             # save-docs.sh를 수동으로 실행(/save-docs)
```

- git 작업(worktree, push, PR)은 별도 스킬로 두지 않고 `starting-work`, `opening-a-pr`, `finishing-work` playbook에 넣는다. 작업 playbook이 시작과 끝에서 이 playbook들을 부른다.
- 회사마다 다른 규칙(브랜치 컨벤션, 공유 QA DB 마이그레이션 규칙 등)은 이 저장소가 아니라 해당 저장소의 CLAUDE.md, AGENTS.md에 둔다.
- 계획 문서는 `task-analysis`가 `dev-mode/plans.md`의 형식(requirements.md, design.md, tasks.md)으로 쓰고, 승인받은 뒤 구현으로 넘어간다.
- 기기마다 다른 경로(`PLANS_PATH`, `WORKTREES_PATH`, `WORKLOG_PATH`)는 저장소 루트 `.env`(gitignore)에 두고, 값이 없으면 커밋된 `.env.example`의 기본값을 쓴다. 훅은 `environment-path.sh`로 이 값을 읽는다. 스킬은 세션 시작 때 `env-context.sh`(SessionStart 훅)가 컨텍스트와 환경 변수로 넣어 준 값을 쓴다.
- `save-docs.sh`는 세션이 끝날 때 plans와 worklog 저장소를 커밋하고 push한다. 오프라인이거나 충돌해도 세션을 막지 않는다.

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
   - worktree가 잠겨 있지 않다.
5. worktree와 로컬 브랜치를 지운 뒤, 원격 브랜치도 지울지 사용자에게 yes 또는 no로 묻는다. PR이 열려 있으면 원격 브랜치를 지울 때 PR이 닫힌다는 점을 질문에 함께 적는다. yes면 지우고, no면 남긴다.
6. 조건에 걸리면 worktree는 남기고 plans만 처리한다. 커밋이나 push로 우회하지 않는다.
7. 옮긴 경로, 지운 worktree와 브랜치, 남겨 둔 것과 그 이유를 보고한다.

- worktree는 만든 도구로 지운다(예: belloga로 만든 worktree는 `belloga worktree remove`). `git worktree remove`에는 `--force`를 쓰지 않는다.
- PR이 열린 채 worktree를 지운 뒤 리뷰 코멘트가 달리면, `pr-followup`이 남아 있는 원격 브랜치로 worktree를 다시 만든다.

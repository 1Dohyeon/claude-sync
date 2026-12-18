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
│   ├── notion-no-mention.sh   # Notion 호출에 사람 멘션이 있으면 막음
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

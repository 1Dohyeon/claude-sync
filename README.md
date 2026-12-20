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
├── CLAUDE.md                  # 최소한만: 기획, 개발, 코딩 작업 전에 /work-mode를 호출
├── SETTING_GUIDE.md           # 설치 절차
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
│   └── scope-checker.md       # 요청의 종류와 규모(standard인지)를 판정하는 읽기 전용 서브에이전트
├── mods/
│   └── context-band/          # 컨텍스트 사용량 막대 mod
├── templates/                 # 계획 문서 틀
│   ├── requirements.md        # 무엇을 이루면 끝인가
│   ├── design.md              # 어디를 어떻게 바꾸는가
│   ├── tasks.md               # 작업 순서와 확인 방법, 브랜치와 베이스
│   ├── adr.md                 # 기획 동작에 관한 결정
│   └── adr.dev.md             # 개발에 관한 결정
└── skills/
    ├── work-mode/             # 진입점
    │   ├── SKILL.md           # FLOW 1(요청 문서), FLOW 2(대화 기획), FLOW 3(done 처리) 중 하나를 골라 진행
    │   └── playbooks/
    │       ├── understand-requests.md # 요청 문서를 읽고 종류와 규모를 정하고 요구를 정리
    │       ├── planning.md            # 요청 문서 없이 대화로 요구를 구체화
    │       ├── make-dev-plans.md      # standard일 때 계획 문서 다섯 개를 쓰고 승인받음
    │       ├── develop.md             # 작업 공간을 정하고 tasks.md대로 구현, 검증, 보고
    │       └── finish-working.md      # "done 처리해줘": plans done 처리, worktree와 로컬 브랜치 정리
    ├── git/                   # 요청에 맞는 문서 하나를 골라 따름
    │   ├── SKILL.md
    │   ├── worktree.md        # 베이스 브랜치 고르기, worktree 만들기와 정리
    │   ├── commit.md          # 커밋 단위와 메시지
    │   └── push-pr.md         # push, PR 생성과 수정, 머지
    ├── how/                   # 코드가 어떻게 동작하는지 설명
    ├── why/                   # 커밋과 PR 기록으로 왜 그렇게 되었는지 답함
    ├── tdd/                   # 실패하는 테스트 먼저, RED와 GREEN 확인
    └── save-docs/             # save-docs.sh를 수동으로 실행(/save-docs)
```

## 작업 흐름

- 요청 문서가 있으면 FLOW 1(understand-requests), 없으면 FLOW 2(planning)로 요구를 정리한다.
- 규모가 standard이면 make-dev-plans가 계획 문서 다섯 개와 브랜치, 베이스, 중간 보고 지점을 정해 승인받는다.
- 승인 뒤에는 묻지 않고 tasks.md 끝까지 진행하며, 작업 하나마다 확인 방법을 실행하고 커밋한다.
- 묻지 않고 정한 갈림길은 adr.md, adr.dev.md에 "미확인"으로 적는다.
- `중간 보고` 줄과 모든 작업이 끝난 때에만 보고하고 멈춘다. push와 PR은 하지 않는다.
- 사용자가 쌓인 커밋을 리뷰한 뒤 요청하면 push, PR 생성, 머지를 한다.
- "done 처리해줘"를 받으면 계획 문서를 `$PLANS_PATH/done/`으로 옮겨 저장하고, worktree와 로컬 브랜치를 지운다. 원격 브랜치는 남긴다.

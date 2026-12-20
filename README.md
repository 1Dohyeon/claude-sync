# claude-sync v2.0

## Install

Claude에게 아래 한 줄을 그대로 전달합니다.

```
https://github.com/1Dohyeon/claude-sync 읽고 설치해줘
```

설치 절차는 Claude가 [SETTING_GUIDE.md](SETTING_GUIDE.md)를 따라 진행합니다.

## 구조

진입점 스킬이 작업 종류를 판단해 playbook을 고르고, playbook이 필요할 때 도구 스킬과 에이전트를 쓴다.

```
claude-sync
├── CLAUDE.md          # 항상 로드되는 최소 지시: 어느 스킬을 먼저 부를지
├── settings.json      # 권한과 훅 등록
├── .env.example       # 기기별 경로 값의 기본값. .env로 복사해 이 기기 값을 적음
├── SETTING_GUIDE.md   # 설치 절차
├── rules/             # 항상 또는 파일 종류에 따라 로드되는 작업 규칙
├── skills/            # work-mode(진입점과 playbook), 도구 스킬
├── agents/            # 서브에이전트 정의
├── hooks/             # 도구 호출 전후, 세션 시작과 종료 때 도는 스크립트
├── templates/         # 계획 문서 틀
└── mods/              # Claude 화면 mod
```

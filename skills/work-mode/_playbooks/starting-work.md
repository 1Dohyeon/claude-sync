# starting-work

새 작업의 브랜치와 worktree를 만든다.
base 브랜치와 PR 대상 브랜치는 추천과 함께 묻고, 나머지는 묻지 않고 정한다.

`<main>`은 메인 클론 경로, `<dir>`은 새 worktree 경로다.

## 1. 이미 작업 브랜치에 있는지 본다

- 지금 폴더가 base가 아닌 작업 브랜치의 worktree이고 이번 작업을 위한 브랜치이면 새로 만들지 않는다. 5단계로 간다.
- 사용자가 요청에 base, PR 대상, 브랜치 이름을 적었으면 그것을 쓰고 해당 질문을 건너뛴다.

## 2. 저장소 규칙을 읽는다

- 메인 클론의 `CLAUDE.md`, `AGENTS.md`, `.claude/`에서 base 브랜치, 브랜치 이름 컨벤션, worktree 준비 절차(의존성 설치, env 파일)를 찾는다.
- 저장소 규칙이 이 playbook과 다르면 저장소 규칙을 따른다.

## 3. base와 PR 대상을 추천하고 묻는다

근거를 모은다.

```sh
git -C <main> ls-remote --heads origin
gh pr list --state merged --limit 20 --json baseRefName --jq '.[].baseRefName' | sort | uniq -c
```

- 추천 순서: 저장소 규칙이 정한 브랜치, 최근 머지된 PR이 가장 많이 향한 브랜치, `develop`, `main` 가운데 원격에 있는 것.
- 원격 브랜치는 `git branch -r`이 아니라 `git ls-remote`로 확인한다.
  - 사유: `git branch -r`은 마지막 fetch 때의 사본이라 지워진 브랜치가 남아 있을 수 있다.
- 한 번의 질문에 아래를 함께 적는다.
  - 추천하는 base와 근거(규칙 문장, PR 개수 등)
  - PR 대상도 base와 같은 브랜치로 둔다는 것
  - 만들 브랜치 이름(저장소 컨벤션, 없으면 `feat/<요약>`, `fix/<요약>` 같은 형식)
- 사용자가 PR 대상을 base와 다르게 정하면(stacked PR 등) 그 대상은 PR을 올릴 때 다시 묻는다.

## 4. worktree를 만든다

### 위치

- 앱(belloga 등)이나 훅이 worktree 위치나 만드는 도구를 안내하면 그것을 따른다.
- 안내가 없으면 `$WORKTREES_PATH/{owner}/{repo}/{branch}/`에 둔다. `WORKTREES_PATH`의 값은 저장소 루트 `.env`(없으면 `.env.example`)에 있고, 세션 시작 때 SessionStart 훅이 컨텍스트와 환경 변수로 넣는다. 명령에 경로를 쓸 때는 환경 변수(`$WORKTREES_PATH`)에 기대지 않고 컨텍스트에 주입된 실제 경로를 넣는다. 셸에 따라(예: Windows PowerShell) 환경 변수가 비어 있을 수 있다.
- `{owner}`, `{repo}`는 `git -C <main> remote get-url origin`에서 얻는다. 브랜치 이름의 `/`는 폴더 계층이 된다.

### 만들기

upstream 없이 만든다. 원격 브랜치는 첫 push 때 생긴다([opening-a-pr](opening-a-pr.md)).

```sh
git -C <main> fetch origin <base>
git -C <main> worktree add -b <branch> <dir> origin/<base> --no-track
```

- 사유: `--no-track`이 없으면 upstream이 `origin/<base>`로 잡혀, 이후 `git push`가 base 브랜치를 향한다.
- 앱의 도구로 만들었으면 그 도구의 명령을 쓰고, 아래 확인은 똑같이 한다.

### 확인

```sh
git -C <dir> status -sb
```

- `## <branch>`(upstream 없음)로 나와야 한다.
- `## <branch>...origin/<base>`로 나오면 `git -C <dir> branch --unset-upstream`으로 푼다.

### 준비

- 저장소 규칙이 정한 준비 절차(의존성 설치 등)를 따른다.
- 설치로 생긴 lockfile 변경은 되돌린다. 의존성 버전이 실제로 바뀌었으면 보고에 적는다.
- env 파일은 저장소 규칙을 따르고, 규칙이 없으면 메인 클론의 파일을 심링크로 연결한다. 복사하지 않는다. 심링크가 만들어지지 않으면 복사로 대신하지 않고 멈춘다.
- 마지막에 `git -C <dir> status -sb`로 작업 트리가 깨끗한지 본다.

## 5. 계획 문서 폴더를 정한다

- [task-analysis](task-analysis.md)에서 계획 문서를 이미 만들었으면 그 폴더를 쓴다.
- 없으면 [plans.md](../plans.md)의 "위치 정하기"로 이 작업의 계획 문서 폴더를 정한다.
- `requirements.md`의 브랜치 줄에 base 브랜치와 PR 대상 브랜치를 적는다. 형식은 [plans.md](../plans.md)의 "requirements.md"에 있다.

## 6. 보고

- base, PR 대상, 브랜치 이름과 각각의 근거
- worktree 전체 경로와 만든 도구
- `git status -sb` 결과
- 준비 단계에서 한 것과 하지 못한 것
- 계획 문서 폴더 경로

# worktree

작업 브랜치를 worktree로 만들거나, 머지된 브랜치와 worktree를 정리할 때 읽는다.
`<main-dir>`은 메인 클론 경로, `<dir>`은 worktree 경로다.

## 1. 베이스 브랜치를 고른다

- tasks.md 맨 위에 베이스가 적혀 있으면 묻지 않고 그것을 쓴다.
- 없으면 저장소 규칙(`CONTRIBUTING.md`, `CLAUDE.md`, `README.md` 등)이 정한 브랜치, 없으면 `develop`, 그것도 없으면 `main` 순으로 추천한다.
- 원격에 있는지는 `git ls-remote --heads origin <base>`로 확인한다.
- tasks.md에 베이스가 없으면 추천한 베이스와 근거를 보이고 사용자에게 묻는다.
  - 사유: 베이스를 잘못 고르면 PR에 관계없는 커밋이 섞이거나 빠져서, 만든 뒤에 바로잡기 번거롭다.

## 2. worktree를 만든다

- 위치는 묻지 않고 아래 순서로 정한다. 사용자가 경로를 지정했으면 그 경로를 쓴다.
  1. 세션을 연 앱이나 훅이 안내하는 위치가 있으면 그곳에 둔다.
  2. 없으면 `$WORKTREES_PATH/{owner}/{repo}/{branch}/`에 둔다.
     - `WORKTREES_PATH`는 환경 변수에 기대지 않고, 컨텍스트에 주입된 실제 경로를 쓴다.
     - `{owner}/{repo}`는 `git remote get-url origin`에서 얻는다. 원격이 없으면 `_local/{메인 클론 폴더 이름}`을 쓴다.
     - 브랜치 이름의 `/`는 폴더 계층이 된다.
- 만들기 직전에 베이스를 최신으로 맞추고, `origin/<base>`에서 worktree와 로컬 브랜치를 함께 만든다.

```sh
git -C <main-dir> fetch origin <base>
git -C <main-dir> worktree add --no-track -b <branch> <dir> origin/<base>
```

- 원격 브랜치는 만들지 않는다. 처음 push할 때 [push-pr.md](push-pr.md)대로 생긴다.
- `--no-track`을 빼지 않는다.
  - 사유: 빼면 upstream이 `origin/<base>`로 잡혀, 이후 `git push`와 `git pull`이 베이스를 대상으로 동작한다.
- `git -C <dir> status -sb`가 `## <branch>`(upstream 없음)로 나와야 한다. `...origin/<base>`가 붙으면 `git -C <dir> branch --unset-upstream`으로 푼다.

## 3. worktree를 준비한다

- 저장소의 패키지 매니저로 의존성을 설치한다. 설치로 바뀐 lockfile은 `git -C <dir> checkout -- <lockfile>`로 되돌리고, 버전이 실제로 바뀌었으면 보고에 적는다.
- env 파일은 메인 클론에서 worktree로 복사한다. 심링크는 쓰지 않는다.
  - 사유: 심링크면 worktree에서 일어나는 쓰기(셋업 스크립트, `cp .env.example .env`, 에디터 저장)가 메인 클론 원본을 덮어쓰고, `ln -sf`의 인자 순서가 바뀌면 원본이 지워진다. 실제로 이렇게 값을 잃은 적이 있다.
- 복사하기 전에 저장소가 env 접근을 막는지 본다: `.claude/settings*.json`의 `deny`, 훅, `CLAUDE.md`, `AGENTS.md`, `CONTRIBUTING.md`. 막혀 있으면 복사하지 않고 필요한 파일 목록만 사용자에게 알린다.
  - 사유: `Read` deny는 Bash의 `cp`를 막지 않아서, 확인하지 않으면 저장소가 금지한 일을 조용히 하게 된다.
- 복사할 파일은 아래 순서로 정한다.
  1. 저장소 문서가 worktree마다 env를 따로 만들라고 하면 복사하지 않고 그 안내를 따른다.
  2. 저장소 루트에 `.worktreeinclude`가 있으면 그 패턴(`.gitignore` 문법)에 맞으면서 gitignore된 파일만 복사한다.
  3. 없으면 메인 클론에서 gitignore된 env 파일(`.env`, `.env.*`, 하위 폴더 포함)을 복사한다. `.env.example`처럼 추적되는 파일은 worktree에 이미 있으므로 뺀다.
- 메인 클론은 읽기만 한다. 파일마다 아래처럼 복사하고, 복사 전후에 원본 해시를 비교한다.

```sh
sha256sum <main-dir>/<f>
mkdir -p "$(dirname <dir>/<f>)"
cp -n <main-dir>/<f> <dir>/<f>
sha256sum <main-dir>/<f> <dir>/<f>
```

- `-n`은 빼지 않는다. 인자 순서가 바뀌어도 메인 클론에 이미 있는 파일은 덮어쓰지 않는다.
- 메인 클론 해시가 복사 전과 다르면 멈추고 보고한다. worktree 쪽 해시가 원본과 다르면(이미 다른 파일이 있어 덮어쓰지 않은 경우) 그 사실을 보고한다.
- 끝나면 `git -C <dir> status -sb`로 작업 트리가 clean한지 보고, 정한 베이스와 worktree 전체 경로를 보고한다.

## 4. 정리한다

- "worktree 삭제해줘"는 worktree 폴더와 그 로컬 브랜치를 지우는 것이다. 원격 추적 ref는 건드리지 않고, 원격 브랜치는 사용자가 요청할 때만 지운다.
- 메인 클론에 체크아웃된 브랜치를 지울 때는 폴더 삭제만 빼고 같은 확인을 한다. 현재 브랜치이면 먼저 다른 브랜치로 옮긴다.

### 잃을 것이 없는지 먼저 본다

- 아래 가운데 하나라도 걸리면 멈추고 보고한다. 조용히 우회하거나 강제로 지우지 않는다.

| `git -C <dir> status -sb` | 판정 |
| --- | --- |
| `## <branch>...origin/<branch>`, clean | 통과 |
| `[behind N]`만 | 통과 |
| `[ahead N]` | push하지 않은 커밋이 있다. 멈춘다 |
| 변경되거나 스테이징된 파일 | 멈춘다 |
| `## <branch>`(upstream 없음) 또는 `origin/<branch>: gone` | 아래 반영 확인으로 간다 |

- `git -C <dir> stash list`에 그 브랜치의 항목(`WIP on <branch>:`, `On <branch>:`)이 없어야 한다. stash는 모든 worktree가 함께 쓴다.
- 반영 확인: 원격 사본이 없으면 베이스에 반영됐는지가 지워도 되는 근거다.
  - `git -C <dir> branch --merged origin/<base>`에 있으면 반영됨이다.
  - 없으면 `git -C <dir> cherry origin/<base> <branch>`를 보고, 모든 줄이 `-`면 반영됨이다. 사유: 머지 전에 리베이스하는 저장소에서는 `--merged`에 걸리지 않는다.
  - `+`가 남으면 커밋 제목으로 `git -C <dir> log origin/<base> --oneline --grep=<제목 일부>`를 찾고, 같은 제목의 커밋과 diff가 비는지 본다.
  - 어느 것도 확인되지 않으면 로컬에만 있는 커밋이므로 멈추고 보고한다.

### 지운다

```sh
git -C <main-dir> worktree remove <dir>
git -C <main-dir> branch -D <branch>
```

- worktree를 먼저 지운다. 순서를 바꾸면 `checked out at ...`으로 거부된다.
- `-D`는 위 확인을 통과했을 때만 쓴다.
- Windows에서 `Filename too long`으로 실패하면 `rm -f <dir>/.git`, `git -C <main-dir> worktree prune`, `rm -rf <dir>` 순으로 지운다. 이 `rm -rf`는 위 확인을 통과한 폴더에만 쓰고, 그래도 남으면 다른 우회 없이 오류 원문과 남은 경로를 보고한다.

### 확인한다

- `git -C <main-dir> worktree list`와 `git -C <main-dir> branch -vv`에서 지운 worktree와 브랜치가 사라졌는지 보고한다.
- 원격 브랜치를 지우지 않았으면 그 사실도 함께 적는다.

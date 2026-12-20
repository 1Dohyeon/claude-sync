# push-pr

커밋을 push하거나, PR을 만들고 고치고 머지할 때 읽는다.

## 1. push한다

- 작업 브랜치는 [worktree.md](worktree.md)대로 원격 브랜치 없이 만들어지고, 원격 브랜치는 처음 push할 때 생긴다.
- push 전에 `git status -sb`로 upstream을 보고 아래대로 push한다.

| status 출력 | push 명령 |
| --- | --- |
| `## <branch>` | `git push -u origin <branch>` |
| `## <branch>...origin/<branch>` | `git push` |
| `## <branch>...origin/<base>` | push하지 않고 `git branch --unset-upstream`으로 푼 뒤 `git push -u origin <branch>` |

- 이름이 다른 브랜치로 가는 push는 `hooks/push-guard.sh`가 막고, force push는 확인 창을 띄운다. 막히면 우회하지 않고 막힌 이유를 보고한다.
- 베이스 브랜치(`main`, `develop` 등)에 직접 push하는 것은 사용자가 요청했거나, 저장소의 CLAUDE.md나 AGENTS.md가 베이스 브랜치에서 작업한다고 정했을 때만 한다.
- force push는 사용자가 요청할 때만 한다.
  - 사유: 원격의 커밋을 덮어써서 다른 사람이 받은 히스토리와 어긋난다.

## 2. PR을 만든다

- PR 대상 브랜치는 추천과 함께 묻는다. 추천은 worktree를 만든 베이스다.
- 본문에는 이번에 한 것만 쓴다. 하지 않은 일을 나열하는 절을 두지 않는다.

## 3. 머지한다

- 머지(`git merge`, `gh pr merge`)는 사용자가 요청할 때만 한다.

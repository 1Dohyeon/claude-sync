# finishing-work

"done 처리해줘"를 받으면 계획 문서를 done으로 옮기고, 잃을 것이 없을 때만 worktree와 로컬 브랜치를 지운다.
이 playbook의 단계(plans 커밋과 push, worktree와 로컬 브랜치 삭제)는 사용자가 지시한 것으로 본다. 원격 브랜치 삭제만 따로 묻는다.

`<main>`은 메인 클론 경로, `<dir>`은 대상 worktree 경로다.

## 1. 대상을 정한다

- 지금 세션의 worktree와 브랜치를 대상으로 삼는다.
- `{owner}`, `{repo}`는 `git -C <dir> remote get-url origin`에서, `<branch>`는 `git -C <dir> branch --show-current`에서 얻는다.
- 메인 클론이나 base 브랜치에 있으면 대상이 없는 것이다. 멈추고 어느 작업을 끝낼지 묻는다.

## 2. 상태를 점검한다

```sh
git -C <dir> status --porcelain --untracked-files=all --ignore-submodules=none
git -C <dir> rev-parse HEAD
git ls-remote origin refs/heads/<branch>
gh pr list --head <branch> --state all --json number,state,url,baseRefName
```

- 커밋하지 않은 변경이 있는지(추적하지 않는 파일 포함)
- 로컬 HEAD가 원격 브랜치 SHA와 같은지(`git ls-remote`로 원격을 직접 조회한다. 원격 추적 ref는 보지 않는다)
- 이 브랜치의 PR이 있는지, 상태(열림, 머지, 닫힘)는 무엇인지

worktree를 지우면 함께 사라지는 것도 본다.
`git worktree remove`는 아래 항목이 있어도 묻지 않고 지울 수 있다.

```sh
git -C <dir> ls-files -v
git -C <dir> stash list
git -C <dir> rev-parse --git-path rebase-merge --git-path rebase-apply --git-path MERGE_HEAD
git -C <dir> status --porcelain --ignored=matching
git -C <dir> log --oneline $(git -C <dir> reflog --format=%H HEAD) --not --branches --tags --remotes
git -C <main> worktree list --porcelain
```

- skip-worktree, assume-unchanged 파일: `ls-files -v`에서 `S`나 소문자로 시작하는 줄이다. `git status`에 나오지 않는 변경이 있을 수 있다.
- stash와 멈춘 rebase, merge: `stash list`의 항목, 그리고 `rev-parse --git-path`가 가리킨 경로(`rebase-merge`, `rebase-apply`, `MERGE_HEAD`) 가운데 실제로 있는 것이다. 멈춘 `rebase --autostash`나 `merge --autostash`가 둔 변경은 `git status`에 나오지 않는다.
- 다른 곳에 없을 수 있는 ignored 파일: `--ignored=matching`의 `!!` 줄 가운데 빌드·캐시 폴더(`node_modules/`, `dist/`, `.venv/` 등)를 뺀 것이다(`.env`, `.claude/settings.local.json` 등).
  - [starting-work](starting-work.md)가 메인 클론 파일을 가리키는 심링크로 만든 env 파일은 잃는 것이 아니다. `ls -l`로 심링크인지 본다.
- 어떤 브랜치, 태그, 원격에도 없고 reflog에만 있는 커밋: detached HEAD에서 만든 커밋, amend나 rebase 전의 커밋 등이다. `log ... --not --branches --tags --remotes`에 나온 줄이다.
- 잠긴 worktree: `worktree list --porcelain`에서 `<dir>` 항목에 `locked` 줄이 있다. 다른 도구나 에이전트가 쓰고 있다는 뜻이다.

## 3. 계획 문서를 done으로 옮긴다

- `$PLANS_PATH/{owner}/{repo}/{branch}/`를 `$PLANS_PATH/done/{owner}/{repo}/{branch}/YYYYMMDDHHmm/`로 옮긴다. `PLANS_PATH`의 값은 [`rules/common/environments.md`](../../../rules/common/environments.md)에 있다.
  - `YYYYMMDDHHmm`은 지금 시각(로컬 시간, `date +%Y%m%d%H%M`)이다.
  - 사유: 같은 브랜치 이름으로 여러 번 끝낸 작업이 시각 폴더로 나뉜다.
- 옮긴 뒤 plans 저장소에서 커밋하고 push한다.

```sh
git -C "$PLANS_PATH" add -A
git -C "$PLANS_PATH" commit -m "done: {owner}/{repo}/{branch}"
git -C "$PLANS_PATH" push
```

- 앱이나 훅이 안내한 위치에 둔 계획 문서는 그 안내의 완료 규칙을 따른다.
- 계획 문서 폴더를 찾지 못했으면 "찾지 못했다"고 보고에 적고 다음 단계로 간다.
- plans 저장소의 커밋이나 push가 실패하면 오류 원문을 보고에 적고, 4단계는 그대로 진행한다.

## 4. worktree와 로컬 브랜치를 정리한다

2단계 결과로 아래 조건을 본다.

- 커밋하지 않은 변경이 없다(추적하지 않는 파일 포함).
- 로컬 HEAD가 원격 브랜치와 같다.
- PR이 올라가 있다(열림 또는 머지).
- skip-worktree, assume-unchanged 파일이 없다.
- stash가 없고, 멈춘 rebase나 merge가 없다.
- 다른 곳에 없을 수 있는 ignored 파일이 없다(메인 클론을 가리키는 심링크는 괜찮다).
- reflog에만 있는 커밋이 없다.
- worktree가 잠겨 있지 않다.

### 조건을 모두 만족하면

1. worktree를 지운다. 만든 도구로 지운다(belloga로 만든 worktree는 `belloga worktree remove`, git으로 만든 worktree는 아래 명령).

   ```sh
   git -C <main> worktree remove <dir>
   ```

2. 로컬 브랜치를 지운다. 원격과 같음을 2단계에서 확인했으므로 `-D`를 쓴다. 도구가 브랜치까지 지웠으면 건너뛴다.

   ```sh
   git -C <main> branch -D <branch>
   ```

3. 원격 브랜치도 지울지 사용자에게 yes 또는 no로 묻는다. PR이 열려 있으면 원격 브랜치를 지울 때 그 PR이 닫힌다는 점을 질문에 함께 적는다.
   - yes면 `git -C <main> push origin --delete <branch>`로 지운다.
   - no면 남긴다.

- `git worktree remove`에 `--force`를 쓰지 않는다. `--force` 없이 거절되면 2단계에서 놓친 것이 있다는 뜻이므로 오류 원문과 함께 멈춘다.
- 명령은 메인 클론 경로(`-C <main>`)로 실행한다. 지우는 worktree 안에서 실행하면 실패하거나 세션의 작업 폴더가 사라진다.
- 지우는 명령이 실패하면 다른 방법으로 우회하지 않고 오류 원문과 함께 멈춘다.

### 조건에 하나라도 걸리면

- worktree와 로컬 브랜치는 남기고, 3단계의 plans 처리만 한 상태로 끝낸다.
- 커밋, push, PR 생성으로 조건을 맞추지 않는다.
  - 사유: 남은 변경이 버릴 것인지, 올려야 할 것인지는 사용자가 정할 일이다.
- 원격 브랜치 삭제도 묻지 않는다.

## 5. 보고

- 계획 문서를 옮긴 경로와 plans 저장소의 커밋, push 결과
- 지운 worktree와 브랜치(로컬, 원격)
- 남겨 둔 것과 그 이유: 걸린 조건마다 2단계 명령의 실제 출력 줄을 그대로 붙인다.

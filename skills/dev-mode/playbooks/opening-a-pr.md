# opening-a-pr

검증이 끝난 작업 브랜치를 push하고 PR을 만든다.
PR 대상이 base와 다를 때만 다시 묻고, push와 PR 생성은 묻지 않고 한다.

## 1. 올릴 준비가 됐는지 본다

- `git status --porcelain`이 비어 있어야 한다. 커밋하지 않은 변경이 있으면 이번 작업의 것인지 보고, 이번 작업의 것이면 worker에 커밋을 맡긴다.
- [SKILL.md](../SKILL.md)의 "검증"을 마쳤는지 본다. 마치지 않았으면 그것부터 한다.

## 2. PR 대상을 정한다

- 계획 문서를 [plans.md](../plans.md)의 "찾는 순서"로 찾아, `requirements.md` 브랜치 줄의 PR 대상을 쓴다. 계획 문서가 없으면 [starting-work](starting-work.md)의 3단계처럼 근거를 모아 추천과 함께 묻는다.
- PR 대상이 base와 같으면 묻지 않는다.
- PR 대상이 base와 다르면(stacked PR 등) 지금 다시 묻는다. 아래 근거로 추천을 함께 낸다.
  - 부모 브랜치가 아직 원격에 있는지(`git ls-remote --heads origin <부모>`)
  - 부모 브랜치의 PR이 이미 머지됐는지(`gh pr list --head <부모> --state all`)
  - 사유: 시작할 때 정한 부모 브랜치가 그사이 머지되거나 지워졌을 수 있다.

## 3. push한다

```sh
git status -sb
```

| status 출력 | push 명령 |
| --- | --- |
| `## <branch>` (upstream 없음) | `git push -u origin <branch>` |
| `## <branch>...origin/<branch>` | `git push` |
| `## <branch>...origin/<base>` | push하지 않고 `git branch --unset-upstream`으로 푼 뒤 `git push -u origin <branch>` |

- push 대상 이름은 항상 현재 브랜치 이름과 같다. 다르면 `hooks/push-guard.sh`가 막는다.
- push가 거절되면(non-fast-forward 등) force push로 밀지 않고 원인과 오류 원문을 보고한다. force push는 사용자가 확인한 뒤에만 한다.

## 4. 이미 PR이 있는지 본다

```sh
gh pr list --head <branch> --state open --json number,url,baseRefName
```

- 열린 PR이 있으면 새로 만들지 않는다. push로 커밋이 반영됐으니 본문이 달라져야 할 때만 `gh pr edit`로 고친다.

## 5. 본문을 쓴다

- 저장소에 PR 템플릿(`.github/pull_request_template.md`, `.github/PULL_REQUEST_TEMPLATE/` 등)이 있으면 그 형식을 따른다.
- 템플릿이 없으면 아래 절로 쓴다.
  - `## 왜`: 이 변경이 필요한 이유와 목표
  - `## 무엇을 바꿨나`: 핵심 변경
  - `## 영향 범위`: 이 변경이 닿는 호출부, 공유 상태, 데이터
  - `## 검증`: 실행한 명령과 결과, 실제 동작을 어떻게 확인했는지
- 본문은 1분 안에 읽히도록 40줄 이하로 쓴다. 비어 있는 절은 뺀다.
- 이번에 한 것만 쓴다. "이 PR에 없는 것"처럼 하지 않은 일을 나열하는 절을 두지 않는다.
- 긴 로그나 표는 본문에 넣지 않고 PR 코멘트나 파일로 두고 링크한다.
- 커밋과 PR 본문에 AI 표기(`Co-Authored-By`, `Generated with` 등)를 넣지 않는다.
- 제목은 저장소 컨벤션을 따르고, 없으면 커밋 제목과 같은 `type: 요약` 형식으로 쓴다.

## 6. PR을 만든다

```sh
gh pr create --base <PR 대상> --head <branch> --title "<제목>" --body-file <본문 파일>
```

- 저장소 규칙이 draft를 요구하지 않으면 리뷰할 수 있는 상태로 연다.
- 본문 파일은 저장소 밖 임시 폴더에 쓴다.
- 머지는 사용자가 요청할 때만 한다.

## 7. 보고

- PR URL, 대상 브랜치, 제목
- push 출력과 원격 SHA(`git ls-remote origin refs/heads/<branch>`)가 로컬 HEAD와 같은지
- 다시 물은 것이 있으면 그 답

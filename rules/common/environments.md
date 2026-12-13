# ENVIRONMENTS

기기와 사용자에 따라 달라지는 값이다. 스킬은 경로를 따로 적지 않고 여기 적힌 값을 쓴다. 값을 바꾸려면 아래 블록의 `=` 뒤를 고친다.

```sh
# 계획 문서의 2순위 위치(plans 폴더 자체)다. 문서는 $PLANS_PATH/{owner}/{repo}/{branch}/ 에 둔다. 기본값은 ~/plans 다.
# `finishing-work` playbook은 done 처리할 때 문서를 $PLANS_PATH/done/{owner}/{repo}/{branch}/YYYYMMDDHHmm/ 로 옮긴다.
# `hooks/save-docs.sh`가 이 값을 읽어 세션 종료 때 plans 저장소를 커밋하고 push한다.
PLANS_PATH=~/plans

# `starting-work` playbook이 worktree를 두는 2순위 위치다. worktree는 $WORKTREES_PATH/{owner}/{repo}/{branch}/ 에 둔다. 기본값은 ~/worktrees 다.
WORKTREES_PATH=~/worktrees

# worklog 스킬이 작업 일기를 두는 곳이다. 문서는 $WORKLOG_PATH/{YYYY}/{MM}/ 에 둔다. 기본값은 ~/worklog 다.
# `hooks/save-docs.sh`가 이 값을 읽어 세션 종료 때 worklog 저장소를 커밋하고 push한다.
WORKLOG_PATH=~/worklog

# ffc 스킬이 규칙 위반 기록을 두는 곳이다. 문서는 $FFC_PATH/{YYYY}/{MM}/ 에 둔다. 기본값은 ~/ffc 다.
FFC_PATH=~/ffc
```

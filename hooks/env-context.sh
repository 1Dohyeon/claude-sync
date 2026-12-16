#!/bin/sh
# SessionStart 훅. 저장소 루트 .env(없으면 .env.example)의 경로 값을 세션에 넣는다.
#   - stdout: SessionStart 훅의 일반 stdout은 Claude 컨텍스트에 들어가므로 값을 한 줄로 알린다.
#   - $CLAUDE_ENV_FILE: 설정돼 있으면 export 줄을 덧붙여(>>) 이후 Bash 명령에서 $PLANS_PATH 등을 쓰게 한다.
# 원칙: 어떤 오류에도 세션을 막지 않는다(항상 exit 0).

# 훅 계약상 stdin으로 JSON이 올 수 있으나 여기선 쓰지 않는다(있으면 소진만).
{ command -p cat 2>/dev/null || cat; } >/dev/null 2>&1 || :

. "$(dirname "$0")/environment-path.sh" 2>/dev/null || exit 0

plans=$(environment_path PLANS_PATH "$HOME/plans")
worktrees=$(environment_path WORKTREES_PATH "$HOME/worktrees")
worklog=$(environment_path WORKLOG_PATH "$HOME/worklog")

# $1: 변수 이름, $2: 값. 값 안의 작은따옴표는 '\''로 바꿔 작은따옴표로 감싼다.
export_line() {
    escaped=$(printf '%s' "$2" | sed "s/'/'\\\\''/g")
    printf "export %s='%s'\n" "$1" "$escaped"
}

if [ -n "$CLAUDE_ENV_FILE" ]; then
    {
        export_line PLANS_PATH "$plans"
        export_line WORKTREES_PATH "$worktrees"
        export_line WORKLOG_PATH "$worklog"
    } 2>/dev/null >> "$CLAUDE_ENV_FILE" || :
fi

echo "claude-sync 경로 값(.env): PLANS_PATH=$plans, WORKTREES_PATH=$worktrees, WORKLOG_PATH=$worklog"
exit 0

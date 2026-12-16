#!/bin/sh
# SessionStart 훅. 저장소 루트 .env(없으면 .env.example)의 경로 값을 세션에 넣는다.
#   - stdout: SessionStart 훅의 일반 stdout은 Claude 컨텍스트에 들어가므로 값을 한 줄로 알린다.
#   - $CLAUDE_ENV_FILE: 설정돼 있으면 export 줄을 덧붙여(>>) 이후 Bash 명령에서 $PLANS_PATH 등을 쓰게 한다.
#   - cygpath가 있으면(Windows Git Bash) 값을 /c/... 대신 C:/... 꼴로 바꿔 내보낸다.
#   - .env가 없거나 .env에 키가 빠져 기본값을 쓰면 그 사실과 키 이름을 출력 머리에 적는다.
# 원칙: 어떤 오류에도 세션을 막지 않는다(항상 exit 0).

# 훅 계약상 stdin으로 JSON이 올 수 있으나 여기선 쓰지 않는다(있으면 소진만).
{ command -p cat 2>/dev/null || cat; } >/dev/null 2>&1 || :

. "$(dirname "$0")/environment-path.sh" 2>/dev/null || exit 0

# $1: 경로 값. cygpath가 있으면 -m 꼴(C:/...)로 바꿔 출력하고, 없거나 실패하면 그대로 출력한다.
windows_path() {
    if command -v cygpath >/dev/null 2>&1 && converted=$(cygpath -m "$1" 2>/dev/null) && [ -n "$converted" ]; then
        printf '%s\n' "$converted"
    else
        printf '%s\n' "$1"
    fi
}

plans=$(windows_path "$(environment_path PLANS_PATH "$HOME/plans")")
worktrees=$(windows_path "$(environment_path WORKTREES_PATH "$HOME/worktrees")")
worklog=$(windows_path "$(environment_path WORKLOG_PATH "$HOME/worklog")")

# 값이 어디서 왔는지: .env가 없으면 안내를 붙이고, .env에 없거나 빈 키는 이름을 모은다.
hint=""
if [ -f "$repo_root/.env" ]; then
    missing=""
    for key in PLANS_PATH WORKTREES_PATH WORKLOG_PATH; do
        if [ -z "$(environment_read "$key" "$repo_root/.env")" ]; then
            missing="${missing:+$missing, }$key"
        fi
    done
    if [ -n "$missing" ]; then
        source_note=".env에 없어 기본값 사용: $missing"
    else
        source_note=".env"
    fi
else
    source_note=".env 없음, .env.example 기본값 사용"
    hint=". $(windows_path "$repo_root/.env")를 만들어 이 기기 경로를 적어야 한다."
fi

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

echo "claude-sync 경로 값($source_note): PLANS_PATH=$plans, WORKTREES_PATH=$worktrees, WORKLOG_PATH=$worklog$hint"
exit 0

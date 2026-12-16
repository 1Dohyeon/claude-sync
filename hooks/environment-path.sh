#!/bin/sh
# 저장소 루트의 .env에서 기기별 경로 값을 읽는 함수다. 훅 스크립트가 . 로 불러 쓴다.
#   - 값을 찾는 순서: .env(gitignore, 이 기기 값) → .env.example(커밋된 기본값) → 호출할 때 준 기본값
#   - .env는 . 로 불러오지 않고 KEY= 줄만 sed로 읽는다(파일 안의 코드가 실행되지 않게).
#   - 값의 CR과 앞뒤 공백을 지우고, 따옴표로 감싼 값은 따옴표를 벗기고, 맨 앞 ~는 $HOME으로 펼친다.
# 이 파일은 소싱되므로 $0은 호출한 훅 스크립트다.
# ~/.claude/hooks가 저장소 hooks/를 가리키는 심링크라서 cd -P로 실제 경로를 따라가 저장소 루트를 찾는다.
# (cd -P 없이 cd 하면 hooks/..를 글자대로 줄여 ~/.claude가 나온다.)

repo_root=$(cd -P "$(dirname "$0")/.." && pwd -P)

# $1: 변수 이름, $2: 파일 경로. 값이 없거나 비어 있으면 빈 문자열을 출력한다.
environment_read() {
    sed -n "s/^[[:space:]]*$1[[:space:]]*=//p" "$2" 2>/dev/null | head -n 1 | tr -d '\r' |
        sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//' \
            -e 's/^"\(.*\)"$/\1/' -e "s/^'\\(.*\\)'\$/\\1/"
}

# $1: 변수 이름, $2: .env와 .env.example 모두에 값이 없을 때 쓸 경로
environment_path() {
    value=$(environment_read "$1" "$repo_root/.env")
    if [ -z "$value" ]; then
        value=$(environment_read "$1" "$repo_root/.env.example")
    fi
    if [ -z "$value" ]; then
        value=$2
    fi
    case $value in
        "~"*) value="$HOME${value#"~"}" ;;
    esac
    printf '%s\n' "$value"
}

#!/bin/sh
# git push 대상 브랜치 이름이 현재 브랜치 이름과 다르면 push를 막는다(PreToolUse, Bash).
#   - base 브랜치(develop 등)를 upstream으로 둔 worktree에서 git push를 해 base 브랜치에 들어가는 사고를 막는다.
#   - 대상 이름은 refspec이 있으면 그 대상(dst), 없으면 upstream(branch.<현재>.merge)에서 얻는다.
#   - 삭제 push(--delete, -d, :<branch>)와 태그 push는 통과시킨다.
#   - force push, detached HEAD, 한 명령에 git push가 둘 이상인 경우, 해석하지 못한 경우는 확인 창(ask)을 띄운다.
#   - 대상 저장소는 git -C <경로>, 앞선 cd <경로>, 훅 입력의 cwd 순으로 정한다.
# jq 없이 sh, sed, git만 쓴다. 명령 문자열은 따옴표와 백슬래시만 처리하는 간이 토크나이저로 나눈다.
# 문제가 없으면 아무것도 출력하지 않고 통과한다.

input=$({ command -p cat 2>/dev/null || cat; } 2>/dev/null)

case $input in *push*) ;; *) exit 0 ;; esac

nl='
'
ph=$(printf '\001')

# JSON 문자열 값 하나를 꺼내 흔한 이스케이프만 푼다. 줄바꿈(\n)은 명령 구분자로 본다.
json_str() {
    printf '%s' "$input" \
        | sed -n -E 's/.*"'"$1"'"[[:space:]]*:[[:space:]]*"(([^"\\]|\\.)*)".*/\1/p' \
        | sed -n '1p' \
        | sed "s/\\\\\\\\/$ph/g; s/\\\\\"/\"/g; s/\\\\n/;/g; s/\\\\t/ /g; s/\\\\\\//\\//g; s/$ph/\\\\/g"
}

json_esc() {
    printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g'
}

decide() {
    printf '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"%s","permissionDecisionReason":"%s"}}' "$1" "$(json_esc "$2")"
    exit 0
}

ask() {
    decide ask "$1"
}

cmd=$(json_str command)
case $cmd in *push*) ;; *) exit 0 ;; esac
cwd=$(json_str cwd)
[ -n "$cwd" ] || cwd=$PWD

# 토크나이저: 토큰을 한 줄에 하나씩 tokens에 쌓고, ; & | ( ) 자리에는 구분자($ph) 줄을 넣는다.
tokens=
tok=
has=0
emit() {
    if [ "$has" = 1 ]; then tokens=$tokens$tok$nl; fi
    tok=
    has=0
}
special="\"'\\ 	;&|()"
# s가 special 문자 하나로 시작할 때 그 문자를 c에 넣는다. ${s%"${s#?}"}는 bash에서 긴 문자열에 느려 쓰지 않는다.
lead() {
    case $1 in
        \'*) c="'" ;;
        \"*) c='"' ;;
        \\*) c='\' ;;
        \&*) c='&' ;;
        \;*) c=';' ;;
        \|*) c='|' ;;
        \(*) c='(' ;;
        \)*) c=')' ;;
        *) c=' ' ;;
    esac
}
s=$cmd
while [ -n "$s" ]; do
    pre=${s%%["$special"]*}
    if [ -n "$pre" ]; then
        tok=$tok$pre
        has=1
        s=${s#"$pre"}
    fi
    [ -n "$s" ] || break
    lead "$s"
    s=${s#?}
    case $c in
        "'")
            q=${s%%\'*}
            [ "$q" != "$s" ] || ask "push 명령을 해석하지 못했습니다(닫히지 않은 작은따옴표). push 대상을 확인하세요."
            tok=$tok$q
            has=1
            s=${s#"$q"}
            s=${s#?}
            ;;
        '"')
            while :; do
                q=${s%%[\"\\]*}
                [ "$q" != "$s" ] || ask "push 명령을 해석하지 못했습니다(닫히지 않은 큰따옴표). push 대상을 확인하세요."
                tok=$tok$q
                s=${s#"$q"}
                lead "$s"
                s=${s#?}
                [ "$c" = '"' ] && break
                # 큰따옴표 안의 백슬래시는 " 와 \ 앞에서만 이스케이프로 본다.
                case $s in
                    [\"\\]*) lead "$s"; tok=$tok$c; s=${s#?} ;;
                    *) tok=$tok\\ ;;
                esac
            done
            has=1
            ;;
        \\)
            # 이스케이프된 문자가 special이면 여기서 붙이고, 아니면 다음 반복에서 일반 글자로 붙는다.
            case $s in
                ["$special"]*) lead "$s"; tok=$tok$c; s=${s#?} ;;
            esac
            has=1
            ;;
        '&')
            # 2>&1 같은 리다이렉션은 토큰에 붙인다.
            case $tok in
                *[\<\>]) tok=$tok$c ;;
                *) emit; tokens=$tokens$ph$nl ;;
            esac
            ;;
        ';' | '|' | '(' | ')')
            emit
            tokens=$tokens$ph$nl
            ;;
        *) emit ;;
    esac
done
emit

# 상대 경로를 기준 디렉터리에 붙인다.
resolve() {
    case $2 in
        "~") printf '%s' "$HOME" ;;
        "~/"*) printf '%s' "$HOME/${2#\~/}" ;;
        /* | [A-Za-z]:*) printf '%s' "$2" ;;
        *) printf '%s' "$1/$2" ;;
    esac
}

pushes=0
dir=$cwd
push_dir=
push_args=

handle_segment() {
    while [ $# -gt 0 ]; do
        case $1 in
            *=*) shift ;;
            *) break ;;
        esac
    done
    [ $# -gt 0 ] || return 0
    case $1 in
        cd)
            shift
            while [ $# -gt 0 ]; do
                case $1 in
                    -P | -L | -e | -@) shift ;;
                    --) shift; break ;;
                    *) break ;;
                esac
            done
            if [ $# -eq 0 ]; then
                dir=$HOME
            elif [ "$1" = - ]; then
                dir=
            elif [ -n "$dir" ]; then
                dir=$(resolve "$dir" "$1")
            fi
            ;;
        git)
            shift
            gdir=$dir
            while [ $# -gt 0 ]; do
                case $1 in
                    -C)
                        [ $# -ge 2 ] || return 0
                        [ -n "$gdir" ] && gdir=$(resolve "$gdir" "$2")
                        shift 2
                        ;;
                    -c) shift 2 ;;
                    --git-dir | --git-dir=* | --work-tree | --work-tree=*) gdir= ; shift ;;
                    -*) shift ;;
                    *) break ;;
                esac
            done
            [ "${1-}" = push ] || return 0
            shift
            pushes=$((pushes + 1))
            push_dir=$gdir
            push_args=$(printf '%s\n' "$@")
            ;;
    esac
}

run_segment() {
    oldifs=$IFS
    IFS=$nl
    set -f
    # shellcheck disable=SC2086
    handle_segment $seg
    set +f
    IFS=$oldifs
}

seg=
while IFS= read -r t; do
    if [ "$t" = "$ph" ]; then
        run_segment
        seg=
    else
        seg=$seg$t$nl
    fi
done <<EOF
$tokens
EOF
run_segment

[ "$pushes" -eq 0 ] && exit 0
[ "$pushes" -gt 1 ] && ask "한 명령에 git push가 둘 이상 있어 push 대상을 하나씩 검사하지 못했습니다. push 대상 브랜치를 확인하세요."
[ -n "$push_dir" ] || ask "push할 저장소 경로를 정하지 못했습니다. push 대상 브랜치를 확인하세요."
git -C "$push_dir" rev-parse --git-dir >/dev/null 2>&1 || ask "push할 저장소를 찾지 못했습니다($push_dir). push 대상 브랜치를 확인하세요."

g() {
    git -C "$push_dir" "$@" 2>/dev/null
}

is_tag() {
    g show-ref --verify -q "refs/tags/$1" && ! g show-ref --verify -q "refs/heads/$1"
}

force=0
tags=0
remote=
refspecs=
skip=0
opts_done=0
oldifs=$IFS
IFS=$nl
set -f
for a in $push_args; do
    if [ "$skip" = 1 ]; then
        skip=0
        continue
    fi
    if [ "$opts_done" = 0 ]; then
        case $a in
            *[\<\>]*)
                case $a in *[\<\>]) skip=1 ;; esac
                continue
                ;;
            --delete) exit 0 ;;
            --tags) tags=1; continue ;;
            --force | --force-with-lease | --force-with-lease=* | --force-if-includes) force=1; continue ;;
            --all | --mirror | --branches | --prune)
                ask "여러 브랜치를 한꺼번에 push하는 옵션($a)입니다. push 대상 브랜치를 확인하세요."
                ;;
            -o | --push-option | --repo | --receive-pack | --exec) skip=1; continue ;;
            --) opts_done=1; continue ;;
            --*) continue ;;
            -?*)
                case $a in *d*) exit 0 ;; esac
                case $a in *f*) force=1 ;; esac
                case $a in *o) skip=1 ;; esac
                continue
                ;;
        esac
    fi
    if [ -z "$remote" ]; then
        remote=$a
    else
        refspecs=$refspecs$a$nl
    fi
done
set +f
IFS=$oldifs

cur=$(g symbolic-ref --short -q HEAD)

targets=
if [ -z "$refspecs" ]; then
    [ "$tags" = 1 ] && exit 0
    [ -n "$cur" ] || ask "detached HEAD 상태라 현재 브랜치가 없습니다. push 대상 브랜치를 확인하세요."
    if [ "$(g config push.default)" = current ]; then
        targets=$cur
    else
        merge=$(g config "branch.$cur.merge")
        # upstream이 없으면 git이 스스로 실패한다.
        [ -n "$merge" ] || { [ "$force" = 1 ] && ask "force push입니다. 덮어쓸 대상을 확인하세요."; exit 0; }
        targets=${merge#refs/heads/}
    fi
else
    IFS=$nl
    set -f
    for r in $refspecs; do
        case $r in
            +*) force=1; r=${r#+} ;;
        esac
        case $r in
            :*) continue ;;
            *:*) src=${r%%:*}; dst=${r#*:} ;;
            *) src=$r; dst=$r ;;
        esac
        case $dst in
            "") ask "push refspec($r)을 해석하지 못했습니다. push 대상 브랜치를 확인하세요." ;;
            refs/tags/*) continue ;;
            refs/heads/*) dst=${dst#refs/heads/} ;;
            refs/*) ask "브랜치나 태그가 아닌 ref($dst)로 push합니다. push 대상을 확인하세요." ;;
            HEAD | @)
                [ "$src" = "$dst" ] || ask "push refspec($r)을 해석하지 못했습니다. push 대상 브랜치를 확인하세요."
                [ -n "$cur" ] || ask "detached HEAD 상태라 현재 브랜치가 없습니다. push 대상 브랜치를 확인하세요."
                dst=$cur
                ;;
            *)
                is_tag "$dst" && continue
                case $src in
                    refs/tags/*) continue ;;
                    refs/* | HEAD | @ | *[~^]*) ;;
                    *) is_tag "$src" && continue ;;
                esac
                ;;
        esac
        targets=$targets$dst$nl
    done
    set +f
    IFS=$oldifs
    [ -n "$targets" ] || exit 0
fi

[ -n "$cur" ] || ask "detached HEAD 상태라 현재 브랜치가 없습니다. push 대상 브랜치를 확인하세요."

IFS=$nl
set -f
for t in $targets; do
    if [ "$t" != "$cur" ]; then
        decide deny "push 대상 브랜치($t)가 현재 브랜치($cur)와 이름이 달라 막았습니다. base 브랜치에 잘못 push하는 것을 막기 위한 검사입니다. "'`'"git push -u origin $cur"'`'"로 같은 이름 브랜치에 push하세요."
    fi
done
set +f
IFS=$oldifs

[ "$force" = 1 ] && ask "force push입니다. 덮어쓸 대상을 확인하세요."

exit 0

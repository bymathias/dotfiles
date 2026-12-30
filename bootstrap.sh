#!/usr/bin/env bash
#
# Symlink .dotfiles into $HOME, one piece at a time.
# url: https://github.com/bymathias/dotfiles
#
#   ./bootstrap.sh                 base: shell, readline, git, curl, wget
#   ./bootstrap.sh waybar nvim     base is not touched; links ~/.config/waybar, ~/.config/nvim
#   ./bootstrap.sh -l              list available modules and their state
#   ./bootstrap.sh -n foot         dry run: show what would happen
#
# Existing real files/dirs are moved to <name>.<date>.backup, never deleted.
# Re-running is safe: links that already point here are left alone.
#
set -euo pipefail

DOT_HOME="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOT_BACKUP="$(date +'%Y-%m-%d').backup"
DRY_RUN=0

# Files linked by a bare ./bootstrap.sh
BASE_FILES=(.bashrc .bash_profile .inputrc .gitconfig .curlrc .wgetrc)

# Modules that are not a plain config/<name> -> ~/.config/<name>
EXTRA_MODULES=(tmux claude)

# config/<name> modules linked file by file instead of as a whole directory,
# because ~/.config/<name> also holds local or machine state:
#   niri     config.kdl stays local (niri's default + `include "nuxy.kdl"`)
#   systemd  ~/.config/systemd/user also holds the enable symlinks
#   opencode ~/.config/opencode also gets opencode.json and plugin installs
FILE_MODULES=(niri systemd opencode)

# ============================================================= #
#   HELPERS
# ============================================================= #

__log_info() { printf '[i] \e[0;4m%s\e[0m\n' "$1"; }
__log_warn() { printf '[!] %s\n' "$1" >&2; }
__cmd()      { command -v "$1" >/dev/null 2>&1; }

__run() {
    if (( DRY_RUN )); then printf '    would run: %s\n' "$*"; else "$@"; fi
}

# __link <source relative to repo> <target relative to $HOME>
__link() {
    local src="$DOT_HOME/$1" dst="$HOME/$2" bak

    [[ -e "$src" ]] || { __log_warn "missing in repo: $1"; return 1; }

    if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then
        printf '    ok   ~/%s\n' "$2"
        return 0
    fi

    __run mkdir -p "$(dirname "$dst")"

    if [[ -L "$dst" ]]; then
        __run rm "$dst"
    elif [[ -e "$dst" ]]; then
        bak="$dst.$DOT_BACKUP"
        [[ -e "$bak" ]] && bak="$dst.$(date +'%Y-%m-%d_%H%M%S').backup"
        __run mv "$dst" "$bak"
    fi

    __run ln -sv "$src" "$dst"
}

__modules() {
    local d
    for d in "$DOT_HOME"/config/*/; do basename "$d"; done
    printf '%s\n' "${EXTRA_MODULES[@]}"
}

__state() {
    local dst="$HOME/$1"
    if [[ -L "$dst" && "$(readlink "$dst")" == "$DOT_HOME/$2" ]]; then echo linked
    elif [[ -e "$dst" ]]; then echo "local file"
    else echo -; fi
}

__usage() {
    sed -n '3,13s/^# \{0,1\}//p' "${BASH_SOURCE[0]}"
}

# ============================================================= #
#   BASE AND MODULES
# ============================================================= #

__base() {
    local f
    __log_info "Base"
    for f in "${BASE_FILES[@]}"; do __link "$f" "$f"; done

    # One ssh-agent per login; SSH_AUTH_SOCK is set in bash/config.bash
    if __cmd systemctl && systemctl --user cat ssh-agent.socket >/dev/null 2>&1; then
        if systemctl --user is-enabled --quiet ssh-agent.socket; then
            printf '    ok   ssh-agent.socket enabled\n'
        else
            __run systemctl --user enable --now ssh-agent.socket
        fi
    else
        __log_warn "no ssh-agent.socket user unit; skipped"
    fi
}

__module() {
    local name="$1"
    __log_info "$name"
    case "$name" in
        tmux)
            __link .tmux.conf .tmux.conf
            __link tmux .tmux
            ;;
        claude)
            __link claude/CLAUDE.md .claude/CLAUDE.md
            ;;
        *)
            if [[ " ${FILE_MODULES[*]} " == *" $name "* ]]; then
                local f
                while IFS= read -r f; do
                    __link "${f#"$DOT_HOME"/}" ".${f#"$DOT_HOME"/}"
                done < <(find "$DOT_HOME/config/$name" -type f | sort)
                if [[ "$name" == systemd ]] && (( ! DRY_RUN )) && __cmd systemctl; then
                    systemctl --user daemon-reload || true
                fi
            elif [[ -d "$DOT_HOME/config/$name" ]]; then
                __link "config/$name" ".config/$name"
            else
                __log_warn "unknown module: $name (try -l)"
                return 1
            fi
            ;;
    esac
}

__list() {
    local m f
    printf '%-10s %s\n' base "$(__state .bashrc .bashrc)"
    while read -r m; do
        case "$m" in
            tmux)   printf '%-10s %s\n' "$m" "$(__state .tmux tmux)" ;;
            claude) printf '%-10s %s\n' "$m" "$(__state .claude/CLAUDE.md claude/CLAUDE.md)" ;;
            *)
                if [[ " ${FILE_MODULES[*]} " != *" $m "* ]]; then
                    printf '%-10s %s\n' "$m" "$(__state ".config/$m" "config/$m")"
                    continue
                fi
                f="$(find "$DOT_HOME/config/$m" -type f | sort | head -1)"; f="${f#"$DOT_HOME"/}"
                printf '%-10s %s (file-level)\n' "$m" "$(__state ".$f" "$f")" ;;
        esac
    done < <(__modules)
}

# ============================================================= #
#   MAIN
# ============================================================= #

while getopts ':nlh' opt; do
    case "$opt" in
        n) DRY_RUN=1 ;;
        l) __list; exit 0 ;;
        h) __usage; exit 0 ;;
        *) __usage; exit 1 ;;
    esac
done
shift $((OPTIND - 1))

if (( $# == 0 )); then
    __base
else
    rc=0
    for m in "$@"; do __module "$m" || rc=1; done
    exit "$rc"
fi

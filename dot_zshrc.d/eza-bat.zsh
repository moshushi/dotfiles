# ==============================================================================
# НАСТРОЙКА EZA / LS
# ==============================================================================
if command -v eza >/dev/null 2>&1; then
    # Базовый и расширенный вывод eza (размеры в человеческих единицах по умолчанию с -l)
    alias l='eza -lh --icons=auto --group-directories-first'
    alias ls='eza --icons=auto --group-directories-first'
    alias ll='eza -lhGF --git --icons=auto --group-directories-first'
    alias la='eza -lahg --icons=auto --git --group-directories-first --color-scale --'
    
    # Фильтрация по директориям и файлам (включая скрытые)
    alias ld='eza -lD --icons=auto'
    alias lda='eza -laD --icons=auto'
    alias lf='eza -lf --icons --icons=auto'
    alias lfa='eza -laf --icons --icons=auto'
    
    # Дерево каталогов и сортировки
    alias lt='eza --tree --level=2 --icons=auto --group-directories-first'
    alias lta='eza --tree --level=2 -a --icons=auto --group-directories-first --ignore-glob=".git|.venv|node_modules|__pycache__"'
    alias lgit='eza -lh --git --tree --icons=auto --group-directories-first'
    alias ltime='eza -lhd --sort=modified --icons=auto --group-directories-first'
    alias lsize='eza -lah --sort=size --reverse --icons=auto --group-directories-first'
else
    # Фоллбеки для стандартного ls (если eza не установлен)
    if [ "$(uname)" = "Darwin" ]; then
        _LS_CMD="\ls -G"
    else
        _LS_CMD="\ls --color=always"
    fi

    alias l="$_LS_CMD -lh"
    alias ls="$_LS_CMD -h"
    alias ll="$_LS_CMD -lhF"
    
    if [ "$(uname)" = "Linux" ]; then
        alias la="$_LS_CMD -laHiS --time-style=long-iso"
    else
        alias la="$_LS_CMD -laHiS"
    fi
    
    alias ld="$_LS_CMD -lhd */"
    alias lda="$_LS_CMD -lahd .*/ */"
    alias lf="$_LS_CMD -lh | grep -v '^d'"
    alias lfa="$_LS_CMD -lah | grep -v '^d'"
    alias lt='tree -L 2 2>/dev/null || echo "Утилита tree не установлена"'
    alias lta='tree -a -L 2 -I ".git|.venv|node_modules|__pycache__" 2>/dev/null || echo "Утилита tree не установлена"'
    alias lgit='git status -v && git ls-files'
    alias ltime="$_LS_CMD -lhd --sort=time"
    alias lsize="$_LS_CMD -lahS"
    unset _LS_CMD
fi

# ==============================================================================
# НАСТРОЙКА BAT / CAT
# ==============================================================================
if command -v bat >/dev/null 2>&1; then
    _BAT_CMD="bat"
elif command -v batcat >/dev/null 2>&1; then
    _BAT_CMD="batcat"
fi

if [ -n "$_BAT_CMD" ]; then
    export PAGER="$_BAT_CMD --paging=always"
    export MANPAGER="sh -c 'col -bx | $_BAT_CMD -l man -p'"

    # alias cat="$_BAT_CMD --style=plain" 
    alias bat="$_BAT_CMD"
    alias batp="$_BAT_CMD --style=plain"
    alias catn="$_BAT_CMD --style=numbers" 
    alias catb="$_BAT_CMD --style=full" 

    if command -v fzf >/dev/null 2>&1; then
        alias fif="fzf --preview '$_BAT_CMD --style=numbers --color=always --line-range :500 {}'"
    else
        alias fif="echo 'fzf не установлен'"
    fi

    if command -v jq >/dev/null 2>&1; then
        alias jcat="jq . | $_BAT_CMD -l json --style=plain"
    else
        alias jcat="$_BAT_CMD -l json --style=plain"
    fi

    bat-log() {
        if [ -f "$1" ]; then
            $_BAT_CMD --tail=100 -f "$1" -l log
        else
            echo "Файл не найден"
        fi
    }

    clean-conf() {
        if [ -f "$1" ]; then
            grep -v -E '^\s*(#|;|$)' "$1" | "$_BAT_CMD" --style=plain
        else
            echo "Файл не найден"
        fi
    }
else
    alias catn="grep -n '^'"
    alias fif="echo 'fzf/bat не установлены'"
    alias jcat="jq . 2>/dev/null || cat"
    
    bat-log() { tail -n 100 -f "$1"; }
    clean-conf() { [ -f "$1" ] && grep -v -E '^\s*(#|;|$)' "$1"; }
fi
unset _BAT_CMD

alias ap='ansible-playbook'

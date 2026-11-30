# Управляется через chezmoi (dot_zshrc.d/git-docker.zsh)
# Алиасы для Git, Docker и DevContainer

# --- GIT (в дополнение к lazygit) ---
alias lg="lazygit"
alias gs="git status -sb"
alias gd="git diff"
alias gds="git diff --staged"
alias gl="git log --oneline --graph --decorate -n 20"
alias gaa="git add -A"
alias gc="git commit -m"
alias gp="git push"
alias gpl="git pull --rebase"

# --- CHEZMOI ---
alias cz="chezmoi"
alias czu="chezmoi update"
alias cza="chezmoi apply"

# --- DOCKER И DEVCONTAINER (только на хосте) ---
if [ ! -f /.dockerenv ] && command -v docker >/dev/null 2>&1; then
    alias dps='docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"'
    alias dpa='docker ps -a --format "table {{.Names}}\t{{.Status}}\t{{.Image}}"'
    alias dcup="docker compose up -d"
    alias dcdown="docker compose down"
    alias dclogs="docker compose logs -f --tail=100"
    alias dprune="docker system prune -f"
fi

if [ ! -f /.dockerenv ] && command -v devcontainer >/dev/null 2>&1; then
    alias dcu="devcontainer up --workspace-folder ."
    alias dce="devcontainer exec --workspace-folder . zsh"
    alias dcr="devcontainer up --remove-existing-container --workspace-folder ."
fi

    # Безопасное выключение и перезагрузка (остановка Docker + отмонтирование Windows-раздела)
    off() {
        docker stop $(docker ps -q) 2>/dev/null
        sudo umount /mnt/windows 2>/dev/null
        systemctl poweroff
    }
    reb() {
        docker stop $(docker ps -q) 2>/dev/null
        sudo umount /mnt/windows 2>/dev/null
        systemctl reboot
    }

# Управляется через chezmoi (dot_zshrc.d/sdet.zsh)
# Алиасы для Python (uv), pytest, ruff и REST API (hurl / httpyac)

alias v="nvim"

# --- PYTHON & UV ---
alias uvs="uv sync"
alias uva="uv add"
alias uvad="uv add --dev"
alias uvr="uv run"

# --- PYTEST & RUFF ---
alias pt="uv run pytest -v"
alias ptf="uv run pytest -v --lf"
alias ptx="uv run pytest -n auto"
alias ruffc="uv run ruff check --fix . && uv run ruff format ."

# --- REST API ---
alias ht="hurl --test"
alias hv="hurl --very-verbose"
alias hy="httpyac send --all"

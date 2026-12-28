# ~/.zsh/fzf.zsh – fzf integration for the shell
# Requires: fzf, fd, bat, eza  (all in packages.nix)
# Colours: Petrol Lagoon palette

# ── fzf defaults: fd for files, bat for previews ─────────────────────────────
export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
export FZF_DEFAULT_OPTS="
  --height=60%
  --layout=reverse
  --border=sharp
  --info=inline
  --prompt='❯ '
  --pointer='▶'
  --marker='✓'
  --color=bg+:#152325,bg:#0c1618,spinner:#6cc48e,hl:#e0736e
  --color=fg:#c2d8d8,header:#35d0c0,info:#9d8ccc,pointer:#35d0c0
  --color=marker:#6cc48e,fg+:#dfeeee,prompt:#35d0c0,hl+:#e0736e
  --bind='ctrl-/:toggle-preview'
  --bind='ctrl-a:select-all'
  --bind='ctrl-d:deselect-all'
"

# Ctrl-T: fuzzy file picker with bat preview
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_CTRL_T_OPTS="
  --preview 'bat --style=numbers --color=always --line-range=:200 {}'
  --preview-window='right:55%:wrap'
"

# Alt-C: fuzzy directory jump with eza tree preview.
# Searches from $HOME (not just the current directory) so deep paths are one jump away.
# Tune: FZF_ALT_C_DEPTH (default 8); add more --exclude entries for folders you never jump into.
export FZF_ALT_C_COMMAND="fd --type d --hidden --follow --max-depth ${FZF_ALT_C_DEPTH:-8} \
  --exclude .git --exclude node_modules --exclude target --exclude .cache --exclude .direnv \
  --exclude result --exclude .cargo --exclude .rustup --exclude go/pkg . ~"
export FZF_ALT_C_OPTS="
  --preview 'eza --tree --icons --level=2 --color=always {}'
  --preview-window='right:40%'
"

# Ctrl-R: history search (no preview needed; show timestamps)
export FZF_CTRL_R_OPTS="
  --preview 'echo {}'
  --preview-window='down:3:wrap'
  --sort
  --exact
"

# Load fzf shell integration (key bindings: Ctrl-T, Ctrl-R, Alt-C, and completion).
# Preferred: fzf >= 0.48 prints its own integration (works on NixOS and Arch alike).
# Fallback: the files shipped by older packages (Arch, Debian/Ubuntu).
if command -v fzf &>/dev/null; then
    _fzf_init="$(fzf --zsh 2>/dev/null)"
    if [[ -n "$_fzf_init" ]]; then
        eval "$_fzf_init"
    else
        for _f in /usr/share/fzf/key-bindings.zsh /usr/share/fzf/completion.zsh \
                  /usr/share/doc/fzf/examples/key-bindings.zsh /usr/share/doc/fzf/examples/completion.zsh; do
            [[ -r "$_f" ]] && source "$_f"
        done
        unset _f
    fi
    unset _fzf_init
fi

# ── ff: fuzzy open file in nvim ───────────────────────────────────────────────
ff() {
    # Problem: navigating to nested files with cd+ls loops is slow.
    local file
    file=$(fzf --preview 'bat --style=numbers --color=always --line-range=:200 {}') || return
    [[ -n "$file" ]] && nvim "$file"
}

# ── fh: fuzzy history execute ────────────────────────────────────────────────
fh() {
    # Problem: Ctrl-R is one item; fh lets you browse and execute any history entry.
    local cmd
    cmd=$(fc -l 1 | fzf --tac --no-sort --exact --query="${*:-}" | sed 's/^ *[0-9]* *//') || return
    [[ -n "$cmd" ]] && eval "$cmd"
}

# ── fkill: fuzzy process kill ─────────────────────────────────────────────────
fkill() {
    # Problem: finding a PID to kill is multiple steps without this.
    local pid
    pid=$(ps -u "$USER" -o pid,cmd --no-headers |
          fzf --multi --preview 'echo {}' --preview-window=down:3:wrap |
          awk '{print $1}') || return
    [[ -n "$pid" ]] && kill -"${1:-9}" $pid
}

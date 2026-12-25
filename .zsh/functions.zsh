# ~/.zsh/functions.zsh – shell functions
# Each function has a header comment naming the problem it solves.

# ── mkcd: create directory and enter it ───────────────────────────────────────
mkcd() {
    # Problem: mkdir then cd is two commands; one is always enough.
    [[ -z "$1" ]] && { echo "Usage: mkcd <dir>" >&2; return 1; }
    mkdir -p "$1" && cd "$1"
}

# ── gclone: clone a GitHub repo and cd into it ────────────────────────────────
gclone() {
    # Problem: git clone then cd is tedious for repos cloned frequently.
    # Usage: gclone owner/repo OR gclone full-url

    local target="$1"
    [[ -z "$target" ]] && { echo "Usage: gclone <owner/repo|url>" >&2; return 1; }

    # Convert short-form owner/repo to SSH URL.
    if [[ "$target" != *://* && "$target" != git@* ]]; then
        target="git@github.com:${target}.git"
    fi

    local repo_name
    repo_name="$(basename "${target%.git}")"

    git clone "$target" && cd "$repo_name"
}

# ── rinit: initialize a new Rust project ──────────────────────────────────────
rinit() {
    # Problem: creating a Rust project requires several manual setup steps.
    # Usage: rinit [project-name]

    local project="${1:-$(basename "$PWD")}"

    if [[ -e "$project" ]]; then
        echo "Path already exists: $project" >&2
        return 1
    fi

    cargo new "$project" --bin || return 1
    cd "$project" || return 1

    echo "Initialized Rust project: $project"
    echo "Run: cargo run"
}

# ── rlib: initialize a Rust library ───────────────────────────────────────────
rlib() {
    # Problem: starting a reusable Rust library requires remembering Cargo flags.
    # Usage: rlib [project-name]

    local project="${1:-$(basename "$PWD")}"

    if [[ -e "$project" ]]; then
        echo "Path already exists: $project" >&2
        return 1
    fi

    cargo new "$project" --lib || return 1
    cd "$project" || return 1

    echo "Initialized Rust library: $project"
}

# ── rrun: build and run the current Rust project ───────────────────────────────
rrun() {
    # Problem: repeatedly typing cargo run interrupts development flow.
    cargo run "$@"
}

# ── rcheck: check Rust code without producing an executable ────────────────────
rcheck() {
    # Problem: cargo check is faster than a full build during development.
    cargo check "$@"
}

# ── rtest: run Rust tests ─────────────────────────────────────────────────────
rtest() {
    # Problem: running project tests should be quick to invoke.
    cargo test "$@"
}

# ── rbuild: build the Rust project ────────────────────────────────────────────
rbuild() {
    # Problem: building debug or release binaries requires remembering flags.
    # Usage: rbuild [release]

    if [[ "$1" == "release" ]]; then
        cargo build --release
    else
        cargo build
    fi
}

# ── rfmt: format Rust source code ──────────────────────────────────────────────
rfmt() {
    # Problem: formatting Rust code manually is unnecessary.
    cargo fmt --all "$@"
}

# ── rlint: run Rust Clippy ────────────────────────────────────────────────────
rlint() {
    # Problem: identifying common Rust mistakes and improving code quality.
    cargo clippy --all-targets --all-features -- "$@"
}

# ── rdoc: generate and open Rust documentation ────────────────────────────────
rdoc() {
    # Problem: generating project documentation requires remembering Cargo flags.
    cargo doc --open "$@"
}

# ── gotest-watch: run tests on file change using entr ─────────────────────────
rwatch() {
    # Problem: waiting to re-run Rust tests manually breaks development flow.
    if ! command -v entr &>/dev/null; then
        echo "entr is not installed (sudo pacman -S entr)" >&2
        return 1
    fi

    find src tests -type f -name '*.rs' 2>/dev/null | entr -c cargo test
}

# ── port: show what's listening on a port ─────────────────────────────────────
port() {
    # Problem: ss/netstat output is noisy; just show who owns the port.
    [[ -z "$1" ]] && { echo "Usage: port <number>" >&2; return 1; }
    ss -tlnp "sport = :$1"
}

# ── killport: kill whatever is listening on a port ────────────────────────────
killport() {
    # Problem: freeing a port is a three-command lookup without this.
    [[ -z "$1" ]] && { echo "Usage: killport <number>" >&2; return 1; }

    local pid
    pid="$(ss -tlnp "sport = :$1" | grep -oP 'pid=\K[0-9]+' | sort -u)"

    if [[ -z "$pid" ]]; then
        echo "Nothing listening on port $1"
        return 0
    fi

    echo "Killing PID(s) $pid on port $1"
    echo "$pid" | xargs -r kill
}

# ── glog: show last N git commits in oneline format (default 10) ──────────────
glog() {
    # Problem: git log with options is long to type; most useful default is oneline+graph.
    git log --oneline --graph --decorate --all "-${1:-10}"
}

# ── dotfiles: jump to the dotfiles repo ───────────────────────────────────────
dotfiles() {
    # Problem: the dotfiles repo path changes between machines; one function, one place.
    local df_dir="${DOTFILES_DIR:-${HOME}/Alien/dotfiles}"

    if [[ -d "$df_dir" ]]; then
        cd "$df_dir"
    else
        echo "Dotfiles directory not found: $df_dir" >&2
        return 1
    fi
}

# ── json: pretty-print JSON (stdin or file) ────────────────────────────────────
json() {
    # Problem: raw JSON from curl is unreadable; bat adds syntax highlighting.
    if [[ -n "$1" ]]; then
        jq . "$1" | bat --language=json --paging=never
    else
        jq . | bat --language=json --paging=never
    fi
}


# --- COMMAND HELPERS ------------------------

# Print the original command before executing it.
# "$@" preserves argument boundaries and quoting.
run() {
    print -r -- ""
    print -P -- "%F{cyan}----- Original command ----- %f"
    print -r -- "$*"
    print -P -- "%F{cyan}----------------------------%f"
    "$@"
}

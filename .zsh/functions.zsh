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

# ── rwatch: run Rust tests on file change using entr ──────────────────────────
rwatch() {
    # Problem: waiting to re-run Rust tests manually breaks development flow.
    if ! command -v entr &>/dev/null; then
        echo "entr is not installed (add \"entr\" to packages.nix on NixOS, or install it with your package manager)" >&2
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

# ~/.zsh/nix.zsh – generate a dev environment file from package names.
#
#   nixinit ripgrep fd jq            → flake.nix  (default, use with `nix develop`)
#   nixinit -s python3 nodejs        → shell.nix  (use with `nix-shell`)
#   nixinit -f go gopls              → overwrite an existing file
#   nixinit -n java-dev -c 'java -version' jdk21
#                                    → set the shell name; add a command to the shellHook (-c is repeatable)
#   nixinit python3Packages.requests → packages from sub-sets work too ("pkgs." prefix is stripped)
#
# Every file gets `name` (default: current folder name) and a shellHook that prints a ready
# message, followed by any -c commands.
#
# Environment overrides:
#   NIXINIT_NIXPKGS  nixpkgs flake URL  (default: github:NixOS/nixpkgs/nixos-unstable)
#   NIXINIT_SYSTEM   target system      (default: x86_64-linux)

_nixinit_help() {
    cat <<'HELP'
nixinit – create a dev environment file (flake.nix or shell.nix) from package names

USAGE
  nixinit [options] <package> [<package> ...]

OPTIONS
  -s, --shell        write shell.nix (for `nix-shell`) instead of flake.nix
  -f, --force        overwrite the file if it already exists
  -n, --name NAME    name of the environment            (default: current folder name)
  -c, --cmd  CMD     command to run when you enter the environment;
                     put quotes around it, and repeat -c for several commands
  -h, --help         show this help

EXAMPLES
  nixinit ripgrep fd jq
        flake.nix with three tools; enter with `nix develop` (or: np)

  nixinit -s python3 nodejs
        shell.nix instead; enter with `nix-shell`

  nixinit -n java-development -c 'java -version' jdk21
        names the environment, and runs `java -version` every time you enter it

  nixinit -c 'node --version' -c 'npm --version' nodejs
        two commands, one per -c

  nixinit python3Packages.requests
        packages inside a set (like python3Packages) work too

Without -n and -c you still get a name and an "environment ready!" message.
Package names are not checked here; find them with: nix search nixpkgs <name>
HELP
}

nixinit() {
    local kind=flake force=0 pkg name=""
    local -a pkgs cmds
    local usage="Usage: nixinit [-s|--shell] [-f|--force] [-n NAME] [-c CMD]... <package>..."

    while [[ $# -gt 0 ]]; do
        case "$1" in
            -s|--shell) kind=shell ;;
            -f|--force) force=1 ;;
            -n|--name)
                [[ -n "$2" ]] || { echo "nixinit: $1 needs a value" >&2; return 1; }
                name="$2"; shift ;;
            -c|--cmd)
                [[ -n "$2" ]] || { echo "nixinit: $1 needs a command" >&2; return 1; }
                cmds+=("$2"); shift ;;
            -h|--help) _nixinit_help; return 0 ;;
            --) shift; break ;;
            -*) echo "nixinit: unknown option: $1" >&2; return 1 ;;
            *) break ;;
        esac
        shift
    done

    # Remaining arguments are package names.
    for pkg in "$@"; do
        pkg="${pkg#pkgs.}"
        if [[ ! "$pkg" =~ ^[A-Za-z_][A-Za-z0-9_.+-]*$ ]]; then
            echo "nixinit: not a valid package attribute name: $pkg" >&2
            return 1
        fi
        # skip duplicates
        if [[ " ${pkgs[*]} " != *" $pkg "* ]]; then
            pkgs+=("$pkg")
        fi
    done

    if [[ ${#pkgs[@]} -eq 0 ]]; then
        echo "$usage" >&2
        return 1
    fi

    local file="flake.nix"
    [[ "$kind" == shell ]] && file="shell.nix"

    if [[ -e "$file" && $force -eq 0 ]]; then
        echo "nixinit: $file already exists (use -f to overwrite)" >&2
        return 1
    fi

    # Shell name: keep it to safe characters so it can sit inside a Nix string.
    [[ -n "$name" ]] || name="$(basename "$PWD")"
    name="$(printf '%s' "$name" | tr -c 'A-Za-z0-9._-' '-')"
    [[ -n "$name" ]] || name="dev"

    # Indentation inside the generated file (the flake nests everything deeper).
    local base="  " list="" hook="" p c
    [[ "$kind" == flake ]] && base="        "
    for p in "${pkgs[@]}"; do
        list+="${base}  ${p}"$'\n'
    done

    # shellHook lines. Inside a Nix ''...'' string, '' and ${ must be escaped.
    hook+="${base}  echo \"${name} environment ready!\""$'\n'
    for c in "${cmds[@]}"; do
        c="$(printf '%s' "$c" | sed -e "s/''/'''/g" -e 's/\${/'"''"'${/g')"
        hook+="${base}  ${c}"$'\n'
    done

    if [[ "$kind" == shell ]]; then
        cat > "$file" <<NIX
{ pkgs ? import <nixpkgs> { } }:

pkgs.mkShell {
  name = "${name}";

  packages = with pkgs; [
${list}  ];

  shellHook = ''
${hook}  '';
}
NIX
    else
        local nixpkgs="${NIXINIT_NIXPKGS:-github:NixOS/nixpkgs/nixos-unstable}"
        local system="${NIXINIT_SYSTEM:-x86_64-linux}"
        cat > "$file" <<NIX
{
  description = "${name}";

  inputs.nixpkgs.url = "$nixpkgs";

  outputs = { self, nixpkgs }:
    let
      system = "$system";
      pkgs = nixpkgs.legacyPackages.\${system};
    in
    {
      devShells.\${system}.default = pkgs.mkShell {
        name = "${name}";

        packages = with pkgs; [
${list}        ];

        shellHook = ''
${hook}        '';
      };
    };
}
NIX
        # Flakes ignore files git does not know about; register it so `nix develop` sees it.
        if git rev-parse --is-inside-work-tree &>/dev/null; then
            git add --intent-to-add -- "$file" 2>/dev/null \
                && echo "nixinit: registered $file with git (intent-to-add) so flakes can see it"
        fi
    fi

    echo "nixinit: wrote $file (name: $name) with: ${pkgs[*]}"
    if [[ "$kind" == shell ]]; then
        echo "  enter it with:  nix-shell"
    else
        echo "  enter it with:  nix develop      (or: np)"
    fi
}

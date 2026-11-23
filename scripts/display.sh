#!/usr/bin/env bash
# display.sh apply <output> <WxH@R> <scale> [<X>x<Y>]   change a monitor now and remember it
# display.sh reset <output>                              forget the remembered setting
#
# "Now" is `hyprctl eval` running hl.monitor(...) (Hyprland >= 0.55 reads Lua).
# "Remember" is one line per output in ~/.config/hypr/monitor-local.lua, which
# hypr/monitors.lua loads after its default rule. Every argument is checked
# against a strict pattern first because it ends up inside Lua source.
set -u

conf="${XDG_CONFIG_HOME:-$HOME/.config}/hypr/monitor-local.lua"

die() { echo "display.sh: $*" >&2; exit 1; }

ok_output() { [[ $1 =~ ^[A-Za-z0-9_.:-]+$ ]]; }
ok_mode()   { [[ $1 =~ ^[0-9]{3,5}x[0-9]{3,5}@[0-9]+(\.[0-9]+)?$ ]]; }
ok_scale()  { [[ $1 =~ ^[0-9](\.[0-9]{1,2})?$ ]]; }
ok_pos()    { [[ $1 =~ ^-?[0-9]{1,5}x-?[0-9]{1,5}$ ]]; }

forget() {   # drop the saved line for output $1
    [[ -f $conf ]] || return 0
    grep -vF "output = \"$1\"" "$conf" > "$conf.tmp"
    mv "$conf.tmp" "$conf"
}

case "${1:-}" in
apply)
    output=${2:-}; mode=${3:-}; scale=${4:-}; pos=${5:-auto}
    ok_output "$output" || die "bad output name"
    ok_mode "$mode"     || die "bad mode"
    ok_scale "$scale"   || die "bad scale"
    [[ $pos == auto ]] || ok_pos "$pos" || die "bad position"
    rule="hl.monitor({ output = \"$output\", mode = \"$mode\", position = \"$pos\", scale = $scale })"
    hyprctl eval "$rule" >/dev/null || die "hyprctl eval failed"
    mkdir -p "$(dirname "$conf")"
    forget "$output"
    echo "$rule" >> "$conf"
    ;;
reset)
    output=${2:-}
    ok_output "$output" || die "bad output name"
    forget "$output"
    echo "Removed the saved rule. It takes effect at the next Hyprland start."
    ;;
*)
    die "usage: display.sh apply <output> <WxH@R> <scale> [XxY] | reset <output>"
    ;;
esac

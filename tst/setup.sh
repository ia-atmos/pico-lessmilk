#!/bin/bash
# Gets what the originals need, into `build/ref`:
#   - atmos-lessmilk: the programs in the old Atmos
#   - rocks-0.7, rocks-0.8: the two old versions of Atmos that they are for
#   - lessmilk: the games of lessmilk.com, in Phaser
#
# Requires git, gcc, curl, Lua 5.4, LuaRocks, SDL2 (with image, mixer, ttf, and
# gfx), and Python 3 with NumPy and Pillow. And Node.js with Playwright, for
# `web.sh`.
set -e
cd "$(dirname "$0")/.."
REF=${REF:-$PWD/build/ref}
mkdir -p "$REF"
cd "$REF"

if [ ! -e atmos-lessmilk ]; then
    git clone -q https://github.com/jessicacoliveira/atmos-lessmilk
    git -C atmos-lessmilk checkout -q b4bfd9934c7707846039328d1276a79ab77108e1
fi

rocks () {      # <dir> <rock> <version>...
    local dir=$1; shift
    [ -e "$dir" ] && return
    while [ $# -gt 0 ]; do
        luarocks --lua-version 5.4 --tree "$PWD/$dir" install "$1" "$2"; shift 2
    done
}
rocks rocks-0.8 pico-sdl 0.7-1 atmos-env-pico 0.4-1 atmos-lang 0.8-1
rocks rocks-0.7 pico-sdl 0.6-3 atmos-env-pico 0.3-1 atmos-lang 0.7-2

site () {       # <game> <bundle>
    [ -e "lessmilk/$1/game.js" ] && return
    mkdir -p "lessmilk/$1"
    echo '<!DOCTYPE html><html><head><meta charset="utf-8"><style>body{margin:0}</style><script src="game.js"></script></head><body><div id="game"></div></body></html>' > "lessmilk/$1/index.html"
    curl -sf -o "lessmilk/$1/game.js" "https://d33wubrfki0l68.cloudfront.net/bundles/$2.js"
    grep -oE '"(images|sounds|levels)/[^"]+"' "lessmilk/$1/game.js" | tr -d '"' | sort -u | while read -r f; do
        curl -sf --create-dirs -o "lessmilk/$1/$f" "https://www.lessmilk.com/$1/$f" || echo "missing: $1/$f"
    done
}
site run 627b51f865378494b9f3a860534c7383509b8a4c
site box-jump 8a41c7b5c423d723b83c9ee42b5f1852d9fe0b12
site connected 756013d502e82080c919e4ab794ee224e6ede170
site crazy-snake b38b85bdab47598d75ec4758281127363ef43bbc
site dark-blue 5400b27a533c591847e98869bc450b109aaa71e0
site fill-the-holes 2eaa4766030590afd3a66b1debabdf50e6021ee2
site i-hate-rabbits 762058be4ea4843ce76befa7191ec0cc7a116fd5
site man-vs-penguins 55cbe4fa7986a4e21f213bce0211dc7fa56d41b8
site pixel-war-1 dad9972a143234426836e5f7ddd2e90ddfdb253d
site princess-quest 910efd37f94c308bef5a17e22ea74747c3c2e71b
site save-the-city ec53c58c8a326984bab5f76bf73c87b371bb7342
site the-three-hearts 4ed7132a6387c3f5c9cf1dd026dd2a1747319061

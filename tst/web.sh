#!/bin/bash
# Runs the originals of lessmilk.com with the scripts of `tst/scripts`, for a
# comparison side by side (see `phaser.js` and `side.py`):
#
#       tst/web.sh [<game>...]
cd "$(dirname "$0")/.." || exit 1
declare -A SITE=(
    [Run]=run [War]=pixel-war-1 [Jump]=box-jump
    [Penguins]=man-vs-penguins [Rabbits]=i-hate-rabbits
    [City]=save-the-city [Connected]=connected
    [Holes]=fill-the-holes [Princess]=princess-quest
    [Blue]=dark-blue [Hearts]=the-three-hearts
    [Snake]=crazy-snake
)
GAMES=("$@"); [ $# = 0 ] && GAMES=("${!SITE[@]}")
run () {
    . "tst/scripts/$1.sh"
    export KEYS MOUSE MS
    local d=build/cmp/$1/web
    rm -rf "$d"
    node tst/phaser.js "build/ref/lessmilk/${SITE[$1]}" "$d" "$FRAMES" "$(( 100 / ${MS:-10} * 5 ))" 2>&1 | sed "s/^/$1: /"
    echo "$1: $(ls "$d"/*.png | wc -l) shots; sounds: $(awk '{print $2}' "$d/sound.log" | sort | uniq -c | tr -s ' \n' ' '); ends in $(tail -1 "$d/states.log")"
}
export -f run
for g in "${GAMES[@]}"; do
    ( run "$g" ) &
    while [ "$(jobs -r | wc -l)" -ge "$(( ($(nproc) + 1) / 2 ))" ]; do wait -n; done
done
wait

#!/bin/bash
# Runs the originals of lessmilk.com with the scripts of `tst/scripts`, for a
# comparison side by side (see `phaser.js` and `side.py`):
#
#       tst/web.sh [<game>...]
cd "$(dirname "$0")/.." || exit 1
declare -A SITE=(
    [Run]=run [pixel_war]=pixel-war-1 [box_jump]=box-jump
    [man_penguins]=man-vs-penguins [i_hate_rabbits]=i-hate-rabbits
    [save_the_city]=save-the-city [connected]=connected
    [fill_the_holes]=fill-the-holes [princess_quest]=princess-quest
    [dark_blue]=dark-blue [the_three_hearts]=the-three-hearts
    [crazy_snake]=crazy-snake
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

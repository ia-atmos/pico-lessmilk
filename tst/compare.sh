#!/bin/bash
# Compares the ports with the original programs, with the same script of keys
# and mouse, the same time, and the same random numbers:
#
#       tst/compare.sh [-v] [<game>...]
#
# See `setup.sh` for what it needs. Results go to `build/cmp/<game>/{ref,new}`.
cd "$(dirname "$0")/.." || exit 1
ROOT=$PWD
REF=${REF:-$ROOT/build/ref}
ATMOS=${ATMOS:-$ROOT/../ia-atmos/lang/atmos}
OUT=$ROOT/build/cmp
V=; [ "$1" = -v ] && { V=-v; shift; }
declare -A ORIG=(     # the directory of each game in atmos-lessmilk
    [Run]=Run [War]=pixel_war [Jump]=box_jump [Penguins]=man_penguins
    [Rabbits]=i_hate_rabbits [City]=save_the_city [Connected]=connected
    [Holes]=fill_the_holes [Princess]=princess_quest [Blue]=dark_blue
    [Hearts]=the_three_hearts [Snake]=crazy_snake
)
GAMES=("$@"); [ $# = 0 ] && GAMES=($(cd tst/scripts && ls | sed 's/\.sh$//'))

export SDL_VIDEODRIVER=dummy SDL_AUDIODRIVER=dummy PICO_TESTS=1
mkdir -p "$OUT"
gcc -shared -fPIC -O1 -o "$OUT/sound.so" tst/sound.c -ldl || exit 1

one () {
    . "$ROOT/tst/scripts/$1.sh"     # ROCKS, FRAMES, KEYS, MOUSE, ...
    local g=${1%%-*} d=$OUT/$1      # <game>-<variant>
    rm -rf "$d"; mkdir -p "$d/ref" "$d/new" "$d/src/$g"
    local step=${STEP:-10}
    shots () { for ((f=step; f<=FRAMES; f+=step)); do printf '%s:%s/%s.png,' $f "$1" $f; done; }
    export PICO_ATM_FRAMES=$FRAMES:${MS:-10} PICO_ATM_KEYS=$KEYS PICO_ATM_MOUSE=$MOUSE
    export SEED=${SEED:-1}
    [ $ROCKS = 0.7 ] && export TEXT=${TEXT:-font}   # see ref.lua

    # the original, unchanged, but for the initial state that a variant sets
    local r=$REF/rocks-$ROCKS o=$REF/atmos-lessmilk/${ORIG[$g]}
    if [ -n "$SED_REF" ]; then
        cp -r "$o" "$d/orig"; o=$d/orig
        sed -i "$SED_REF" "$o/main.atm"
    fi
    (
        cd "$o" || exit
        export PICO_ATM_SHOT=$(shots "$d/ref") SOUND_LOG=$d/ref/sound.log
        export LUA_PATH="$r/share/lua/5.4/?.lua;$r/share/lua/5.4/?/init.lua;;"
        export LUA_CPATH="$r/lib/lua/5.4/?.so;;"
        LD_PRELOAD=$OUT/sound.so lua5.4 "$ROOT/tst/ref.lua" \
            "$r"/lib/luarocks/rocks-5.4/atmos-lang/*/bin/atmos main.atm
    ) > "$d/ref.log" 2>&1 &

    # the port: a copy, whose only change is the seed
    cp "$ROOT/$g"/*.atm "$ROOT/$g/main.cfg" "$d/src/$g/"
    ln -s "$ROOT/$g/media" "$d/src/$g/media"
    ln -s "$ROOT/lib" "$d/src/lib"
    sed -i "s/math\.randomseed()/math.randomseed($SEED)/" "$d/src/$g/main.atm"
    [ -n "$SED_NEW" ] && sed -i "$SED_NEW" "$d/src/$g/"*.atm
    (
        cd "$d/src/$g" || exit
        "$ATMOS" --env="$(dirname "$ATMOS")/../env-pico/" --emit=exe:./x main &&
        PICO_ATM_SHOT=$(shots "$d/new") SOUND_LOG=$d/new/sound.log \
            LD_PRELOAD=$OUT/sound.so ./x
    ) > "$d/new.log" 2>&1
    wait
    local s; for s in ref new; do
        [ -e "$d/$s/sound.log" ] || { echo "$1: $s failed: $(grep -v iCCP "$d/$s.log" | head -5 | cut -c1-400)" > "$d/result"; return; }
    done
    echo "$1: $(python3 "$ROOT/tst/diff.py" "$d/ref" "$d/new" $V 2>&1 | tail -n 40)" > "$d/result"
    grep -v "iCCP" "$d/new.log" | head -5 | cut -c1-400 >> "$d/result"
    grep -v "iCCP" "$d/ref.log" | head -5 | cut -c1-400 >> "$d/result"
}

for g in "${GAMES[@]}"; do
    one "$g" &
    while [ "$(jobs -rp | wc -l)" -ge $((($(nproc)+1)/2)) ]; do wait -n; done
done
wait
for g in "${GAMES[@]}"; do cat "$OUT/$g/result"; done

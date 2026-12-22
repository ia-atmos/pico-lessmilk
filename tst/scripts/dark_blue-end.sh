ROCKS=0.7
FRAMES=1600
# the same as `dark_blue`, but with no coins: goes through all levels
SED_REF='s/loop _,c in lvl.coins {/loop _,c in [] {/'
SED_NEW='s/loop _, c in lvl.coins {/loop _, c in [] {/'
KEYS=200:dn:Arrow.Up,203:up:Arrow.Up,900:dn:Arrow.Up,903:up:Arrow.Up

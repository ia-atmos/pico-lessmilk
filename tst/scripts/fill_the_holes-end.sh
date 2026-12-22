ROCKS=0.7
FRAMES=2800
# the same as `fill_the_holes`, but the levels end by themselves; the original
# breaks in the levels with no hint, from the 8th on, so that it gets a space
SED_REF='s,await until (total_holes == 0),await 500ms,; s,draw.text(lvl.hint,draw.text(lvl.hint ++ " ",'
SED_NEW='s/await :clock until total == 0/await 500ms/'
MOUSE=50:dn:250:185,53:up:250:185

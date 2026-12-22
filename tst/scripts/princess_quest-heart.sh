ROCKS=0.7
FRAMES=3000
# the same as `princess_quest`, but with the new platforms in the middle, and
# only hearts
SED_REF='s,math.random(11\, 89)/100,(math.random(11\, 89)*0)+0.4,g; s,\[1\, 1\, 1\, 1\, 2\, 2\, 2\, 3\, 5\, 5\],[5\, 5\, 5\, 5\, 5\, 5\, 5\, 5\, 5\, 5],'
SED_NEW='s,math.random(11\, 90) / 100,(math.random(11\, 90)*0)+0.4,g; s,\[1\, 1\, 1\, 1\, 2\, 2\, 2\, 3\, 5\, 5\],[5\, 5\, 5\, 5\, 5\, 5\, 5\, 5\, 5\, 5],'
KEYS=100:dn:Arrow.Up,103:up:Arrow.Up,150:dn:Arrow.Left,206:up:Arrow.Left,250:dn:Arrow.Right,298:up:Arrow.Right,470:dn:Arrow.Left,482:up:Arrow.Left

ROCKS=0.8
FRAMES=4000
# moves around, waits to be hit, and restarts
# the enemies of the original also cross from out of the screen to out of it
SED_REF='/^            val kind = if math.random(1,2) == 1/d
s/val spawn_side = .*/val kind = if math.random(1,2) == 1 => :enemy1 => :enemy2 ; val sz = ENEMY.size@kind ; val spawn_side = math.random(1, 4)/
s/1 => (0, math.random(), 1, math.random())/1 => (0.006-(sz.w\/2), math.random(), 1+sz.w, math.random())/
s/2 => (1, math.random(), 0, math.random())/2 => (0.994+(sz.w\/2), math.random(), 0-sz.w, math.random())/
s/3 => (math.random(), 0, math.random(), 1)/3 => (math.random(), 0.006-(sz.h\/2), math.random(), 1+sz.h)/
s/4 => (math.random(), 1, math.random(), 0)/4 => (math.random(), 0.994+(sz.h\/2), math.random(), 0-sz.h)/'
KEYS=100:dn:Arrow.Up,150:up:Arrow.Up,200:dn:Arrow.Left,240:up:Arrow.Left,300:dn:Arrow.Down,360:up:Arrow.Down,420:dn:Arrow.Right,500:up:Arrow.Right,2000:dn:Arrow.Up,2010:up:Arrow.Up,2600:dn:Arrow.Left,2660:up:Arrow.Left,3500:dn:Arrow.Up,3510:up:Arrow.Up

ROCKS=0.8
FRAMES=4000
# moves around, waits to be hit, and restarts
# the enemies of the original also cross from out of the screen to out of it
# the heights of the texts, and the place of the hint, are the same too
# the sizes are those of the images in both, as `pico.get.image` gives them
SED_REF='s/y=0.2, h=0.085/y=0.275, h=0.085/
s/y=0.4, h=0.085/y=0.455, h=0.085/
s/y=0.6, h=0.085/y=0.635, h=0.085/
s/y=0.7, h=0.085/y=0.725, h=0.085/
s/y=0.6, h=0.065/y=0.82, h=0.065/
s/(enemy_rect.w\/2)) > 1)/(enemy_rect.w\/2)) > (1+enemy_rect.w))/
s/(enemy_rect.w\/2)) < 0)/(enemy_rect.w\/2)) < (0-enemy_rect.w))/
s/(enemy_rect.h\/2)) > 1)/(enemy_rect.h\/2)) > (1+enemy_rect.h))/
s/(enemy_rect.h\/2)) < 0)/(enemy_rect.h\/2)) < (0-enemy_rect.h))/
s/h=0.085 /h=0.09 /
s/y=0.1, h=0.075/y=0.1, h=0.07/
s/w = 0.057/w = 0.057142857462168/
s/h = 0.068/h = 0.068571425974369/
s/w = 0.09, h = 0.1 /w = 0.091428570449352, h = 0.10285714268684 /
s/w = 0.08, h = 0.1 /w = 0.079999998211861, h = 0.11428571492434 /
/^            val kind = if math.random(1,2) == 1/d
s/val spawn_side = .*/val kind = if math.random(1,2) == 1 => :enemy1 => :enemy2 ; val sz = ENEMY.size@kind ; val spawn_side = math.random(1, 4)/
s/1 => (0, math.random(), 1, math.random())/1 => (0-sz.w, math.random(), 1+sz.w, math.random())/
s/2 => (1, math.random(), 0, math.random())/2 => (1+sz.w, math.random(), 0-sz.w, math.random())/
s/3 => (math.random(), 0, math.random(), 1)/3 => (math.random(), 0-sz.h, math.random(), 1+sz.h)/
s/4 => (math.random(), 1, math.random(), 0)/4 => (math.random(), 1+sz.h, math.random(), 0-sz.h)/'
KEYS=100:dn:Arrow.Up,150:up:Arrow.Up,200:dn:Arrow.Left,240:up:Arrow.Left,300:dn:Arrow.Down,360:up:Arrow.Down,420:dn:Arrow.Right,500:up:Arrow.Right,2000:dn:Arrow.Up,2010:up:Arrow.Up,2600:dn:Arrow.Left,2660:up:Arrow.Left,3500:dn:Arrow.Up,3510:up:Arrow.Up
# the texts of the original have no smooth edges
SED_NEW='s/, smooth=true//'

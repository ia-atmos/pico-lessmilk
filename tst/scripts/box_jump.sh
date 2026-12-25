ROCKS=0.7
FRAMES=7600
STEP=20
# jumps at random, and dies; then clears each level, with jumps far from the edges
# changes the original as the port, after lessmilk.com: a key that is held jumps
# again at the ground (and one pressed in the air does not), and the player lands
# exactly at the ground; the text of the final screen; and the hint not stretched
SED_REF='s/val cube = \[ w = 0.033, h = 0.1/val cube = [ w = 0.033333335071802, h = 0.10000000149012/
s/y=0.3, h=0.175/y=0.4, h=0.175/
s/y=0.6, h=0.125/y=0.6624, h=0.125/
s/y=0.5, h=0.125/y=0.5374, h=0.125/
/pico.output.draw.text("press space/s/w = 0.3, //
s/"and died #" ++ death_count ++ "'"'"'times"/"and died " ++ death_count ++ " times"/
s/"media\/player.png" \]/"media\/cube.png" ]/
s/pico.layer.image('"'!'"', nil, "player", cube.source )/pico.layer.image('"'!'"', nil, "player", "media\/player.png")/
s/x = x0, y = y0, w = 0.015, h = 0.05/x = x0, y = y0, w = 0.013333333656192, h = 0.039999999105930/
s/if player.y >= (floor_y+0.01) {/if (vel_y >= 0) \&\& (player.y >= floor_y) {/
s/^    par {$/    var held = false\n&/
/^            if player.y < floor_y => set vel_y = /d
s/^            set player.y = player.y + (vel_y \* dt)$/&\n            if player.y < floor_y => set vel_y = vel_y + (gravity * dt)/
s/^        loop{$/&/
/^            await (:key.dn \[key=:Space\] || :mouse.button.dn)$/,/^        }$/{
/await (:key.dn/s/.*/            await until held \&\& (player.y >= floor_y)\n            set vel_y = jump_impulse\n            pico.output.sound "media\/jump.wav"\n            await until (player.y < floor_y)\n        }\n    } with {\n        loop {\n            await :key.dn [key=:Space]\n            set held = true\n            await :key.up [key=:Space]\n            set held = false/
/par:any/,/^            }$/d
}'
SED_NEW='s/, smooth=true//'
KEYS=60:dn:Space,67:up:Space,81:dn:Space,87:up:Space,90:dn:Space,99:up:Space,119:dn:Space,127:up:Space,145:dn:Space,156:up:Space,163:dn:Space,170:up:Space,189:dn:Space,194:up:Space,199:dn:Space,204:up:Space,216:dn:Space,225:up:Space,243:dn:Space,254:up:Space,269:dn:Space,276:up:Space,290:dn:Space,295:up:Space,302:dn:Space,310:up:Space,321:dn:Space,330:up:Space,346:dn:Space,356:up:Space,527:dn:Space,531:up:Space,825:dn:Space,829:up:Space,908:dn:Space,912:up:Space,1132:dn:Space,1136:up:Space,1207:dn:Space,1211:up:Space,1282:dn:Space,1286:up:Space,1489:dn:Space,1493:up:Space,1606:dn:Space,1610:up:Space,1816:dn:Space,1820:up:Space,1934:dn:Space,1938:up:Space,2188:dn:Space,2192:up:Space,2532:dn:Space,2536:up:Space,2614:dn:Space,2618:up:Space,2794:dn:Space,2798:up:Space,2900:dn:Space,2904:up:Space,3001:dn:Space,3005:up:Space,3141:dn:Space,3145:up:Space,3230:dn:Space,3234:up:Space,3306:dn:Space,3310:up:Space,3473:dn:Space,3477:up:Space,3548:dn:Space,3552:up:Space,3626:dn:Space,3630:up:Space,3783:dn:Space,3787:up:Space,3858:dn:Space,3862:up:Space,3933:dn:Space,3937:up:Space,4008:dn:Space,4012:up:Space,4163:dn:Space,4167:up:Space,4263:dn:Space,4267:up:Space,4345:dn:Space,4349:up:Space,4438:dn:Space,4442:up:Space,4513:dn:Space,4517:up:Space,4619:dn:Space,4623:up:Space,4813:dn:Space,4817:up:Space,4943:dn:Space,4947:up:Space,5147:dn:Space,5151:up:Space,5227:dn:Space,5231:up:Space,5347:dn:Space,5351:up:Space,5479:dn:Space,5483:up:Space,5554:dn:Space,5558:up:Space,5636:dn:Space,5640:up:Space,5804:dn:Space,5808:up:Space,5915:dn:Space,5919:up:Space,6197:dn:Space,6201:up:Space,6316:dn:Space,6320:up:Space,6483:dn:Space,6487:up:Space,6565:dn:Space,6569:up:Space,6659:dn:Space,6663:up:Space,6995:dn:Space,6999:up:Space

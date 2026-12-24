# starts with two shots, and a bonus comes each second, to reach three
ROCKS=0.7
MS=5            # the time of the bullets is a multiple of 5ms
FRAMES=3000
SEED=9          # the ship takes a bonus, and shoots three before a hit
# up to start; then moves and shoots at random
# changes the original as the port, after lessmilk.com: a hit on the ship does not
# end its shots; an enemy takes only one shot; the ship moves between two fixed
# lines; what falls comes from out of the screen; and the final screen waits before
# it accepts the key; the ship shoots while the key is held; the first enemy, bullet,
# and bonus come at once; and the kicks, the speed of the ship, and the images of
# the bullets are those of lessmilk.com
# the line of the ship, the turn of the bonus, and the heights of the texts are the
# same too
# the sizes are those of the images in both, as `pico.get.image` gives them
SED_REF='s/Player (0.5, 0.86)/Player (0.5, 0.85)/
s/y=0.05, h=0.075/y=0.05, h=0.07/
s/\/ 3500/\/ 3600/
s/w = 0.023, h = 0.016/w = 0.026666667312384, h = 0.016000000759959/
s/w = 0.15, h = 0.095/w = 0.13333334028721, h = 0.096000000834465/
s/w = 0.023, h = 0.065/w = 0.026666667312384, h = 0.064000003039837/
s/wc *= *0.08/wc = 0.079999998211861/
s/hc *= *0.05/hc = 0.048000000417233/
s/wb *= *0.045/wb = 0.053333334624767/
s/hb *= *0.064/hb = 0.064000003039837/
s/we *= *0.069/we = 0.079999998211861/
s/he *= *0.096/he = 0.096000000834465/
s/loop _, e1 in enemies1 {/&\nvar hit = false/
s/if \(pico.vs.rect.rect(e1.pub.rect, shot.pub.rect)\) {/if (!hit) \&\& \1 {\nset hit = true/
/^task Shot/,/^}/s/await :hit/await :shot/
s/\(emit @shot[ \t]*\):hit/\1:shot/
/^task KickAnimation/,/^}/{
s/val p_push, p_pull.*/val p_push, p_pull = (0.85 + ds_kick, 0.85)\n\tvar src, now = (ship.y, 0)/
s/set ship.y = ship.y + .*/set now = now + (us\/1000)\n\t\t\tset ship.y = src + (((p_push - src) * now) \/ time)/
s/set ship.y = p_push/&\n\tset src = p_push\n\tset now = 0/
s/set ship.y = ship.y - .*/set now = now + (us\/1000)\n\t\t\tset ship.y = src + (((p_pull - src) * now) \/ time)/
}
s/y *= 0, w = w\([cbe]\), h = h/y = -(h\1\/2), w = w\1, h = h/
s/evolution = 1, lives/evolution = 2, lives/
/^task Player/,/^}/{
s/val speed = 1$/val speed = 1.17/
s/await :key.dn \[key=:Up\]/await :clock until HELD/
s/(rect_player, 0.04, 200)/(rect_player, 0.01, 0)/
s/(rect_player, 0.04, 100)/(rect_player, 0.04, 200)/
s/(rect_player, 0.01, 0)/(rect_player, 0.01, 100)/
s/await 100ms ;;cooldown/await 200ms/
}
s/loop on 200ms/loop on 250ms/
s/^\t\tloop on 250ms {$/\t\tspawn @enemies1 Enemy()\n&/
s/^\t\tloop on (bullet_timer/\t\tspawn @enemies2 Bullet()\n&/
s/^\t\tloop on 5s/\t\tspawn @bonuses Bonus()\n&/
s/loop on 5s/loop on 1s/
s/^math.randomseed()/&\nvar HELD = false/
s/^await Intro()/spawn {\n\tloop {\n\t\tawait :key.dn [key=:Up]\n\t\tset HELD = true\n\t\tawait :key.up [key=:Up]\n\t\tset HELD = false\n\t}\n}\n&/
/^task Over/,/^}/s/await :key.dn/await 800ms\n\t\t&/'
KEYS=50:dn:Arrow.Up,55:up:Arrow.Up,100:dn:Arrow.Right,147:up:Arrow.Right,167:dn:Arrow.Right,200:up:Arrow.Right,218:dn:Arrow.Left,266:up:Arrow.Left,269:dn:Arrow.Up,295:up:Arrow.Up,315:dn:Arrow.Right,337:up:Arrow.Right,355:dn:Arrow.Up,390:up:Arrow.Up,397:dn:Arrow.Right,447:up:Arrow.Right,454:dn:Arrow.Up,511:up:Arrow.Up,514:dn:Arrow.Left,534:up:Arrow.Left,538:dn:Arrow.Up,597:up:Arrow.Up,600:dn:Arrow.Up,640:up:Arrow.Up,655:dn:Arrow.Up,690:up:Arrow.Up,707:dn:Arrow.Right,773:up:Arrow.Right,787:dn:Arrow.Left,799:up:Arrow.Left,806:dn:Arrow.Up,829:up:Arrow.Up,840:dn:Arrow.Up,899:up:Arrow.Up,911:dn:Arrow.Up,953:up:Arrow.Up,968:dn:Arrow.Up,1012:up:Arrow.Up,1028:dn:Arrow.Right,1095:up:Arrow.Right,1108:dn:Arrow.Left,1172:up:Arrow.Left,1183:dn:Arrow.Right,1237:up:Arrow.Right,1250:dn:Arrow.Left,1305:up:Arrow.Left,1314:dn:Arrow.Up,1342:up:Arrow.Up,1348:dn:Arrow.Left,1388:up:Arrow.Left,1406:dn:Arrow.Left,1438:up:Arrow.Left,1443:dn:Arrow.Up,1510:up:Arrow.Up,1517:dn:Arrow.Left,1545:up:Arrow.Left,1561:dn:Arrow.Up,1626:up:Arrow.Up,1632:dn:Arrow.Left,1680:up:Arrow.Left,1684:dn:Arrow.Up,1739:up:Arrow.Up,1752:dn:Arrow.Up,1794:up:Arrow.Up,1804:dn:Arrow.Left,1833:up:Arrow.Left,1836:dn:Arrow.Left,1852:up:Arrow.Left,1872:dn:Arrow.Left,1942:up:Arrow.Left,1951:dn:Arrow.Up,1979:up:Arrow.Up,1990:dn:Arrow.Right,2044:up:Arrow.Right,2048:dn:Arrow.Up,2078:up:Arrow.Up,2092:dn:Arrow.Right,2159:up:Arrow.Right,2174:dn:Arrow.Up,2213:up:Arrow.Up,2232:dn:Arrow.Up,2283:up:Arrow.Up,2303:dn:Arrow.Left,2352:up:Arrow.Left,2371:dn:Arrow.Up,2408:up:Arrow.Up,2418:dn:Arrow.Up,2455:up:Arrow.Up,2466:dn:Arrow.Up,2511:up:Arrow.Up,2524:dn:Arrow.Left,2584:up:Arrow.Left,2600:dn:Arrow.Up,2611:up:Arrow.Up,2626:dn:Arrow.Right,2639:up:Arrow.Right,2652:dn:Arrow.Up,2684:up:Arrow.Up,2698:dn:Arrow.Up,2755:up:Arrow.Up,2773:dn:Arrow.Left,2820:up:Arrow.Left,2824:dn:Arrow.Left,2857:up:Arrow.Left,2868:dn:Arrow.Up,2897:up:Arrow.Up,2910:dn:Arrow.Right,2943:up:Arrow.Right,2951:dn:Arrow.Up,3009:up:Arrow.Up,3023:dn:Arrow.Up,3052:up:Arrow.Up,3067:dn:Arrow.Left,3126:up:Arrow.Left,3129:dn:Arrow.Right,3158:up:Arrow.Right,3177:dn:Arrow.Right,3228:up:Arrow.Right,3239:dn:Arrow.Right,3269:up:Arrow.Right,3277:dn:Arrow.Up,3328:up:Arrow.Up,3334:dn:Arrow.Left,3382:up:Arrow.Left,3395:dn:Arrow.Up,3448:up:Arrow.Up,3458:dn:Arrow.Up,3519:up:Arrow.Up,3527:dn:Arrow.Left,3558:up:Arrow.Left,3567:dn:Arrow.Up,3594:up:Arrow.Up,3604:dn:Arrow.Left,3616:up:Arrow.Left,3635:dn:Arrow.Right,3665:up:Arrow.Right,3673:dn:Arrow.Up,3704:up:Arrow.Up,3709:dn:Arrow.Up,3756:up:Arrow.Up,3763:dn:Arrow.Up,3791:up:Arrow.Up,3810:dn:Arrow.Up,3849:up:Arrow.Up,3863:dn:Arrow.Up,3891:up:Arrow.Up,3907:dn:Arrow.Up,3919:up:Arrow.Up,3935:dn:Arrow.Right,3957:up:Arrow.Right,3960:dn:Arrow.Up,4030:up:Arrow.Up,4049:dn:Arrow.Up,4094:up:Arrow.Up,4104:dn:Arrow.Left,4161:up:Arrow.Left,4178:dn:Arrow.Up,4222:up:Arrow.Up,4235:dn:Arrow.Right,4300:up:Arrow.Right,4305:dn:Arrow.Up,4322:up:Arrow.Up,4332:dn:Arrow.Left,4344:up:Arrow.Left,4363:dn:Arrow.Right,4430:up:Arrow.Right,4446:dn:Arrow.Left,4456:up:Arrow.Left,4474:dn:Arrow.Left,4494:up:Arrow.Left,4513:dn:Arrow.Up,4538:up:Arrow.Up,4541:dn:Arrow.Up,4554:up:Arrow.Up,4560:dn:Arrow.Up,4578:up:Arrow.Up,4589:dn:Arrow.Up,4650:up:Arrow.Up,4654:dn:Arrow.Up,4678:up:Arrow.Up,4687:dn:Arrow.Left,4731:up:Arrow.Left,4737:dn:Arrow.Right,4762:up:Arrow.Right,4773:dn:Arrow.Right,4835:up:Arrow.Right,4838:dn:Arrow.Up,4888:up:Arrow.Up,4903:dn:Arrow.Left,4961:up:Arrow.Left,4972:dn:Arrow.Right,4999:up:Arrow.Right,5018:dn:Arrow.Up,5031:up:Arrow.Up,5049:dn:Arrow.Up,5108:up:Arrow.Up,5111:dn:Arrow.Left,5170:up:Arrow.Left,5177:dn:Arrow.Left,5194:up:Arrow.Left,5198:dn:Arrow.Left,5238:up:Arrow.Left,5242:dn:Arrow.Left,5284:up:Arrow.Left,5303:dn:Arrow.Up,5333:up:Arrow.Up,5341:dn:Arrow.Up,5355:up:Arrow.Up,5369:dn:Arrow.Up,5420:up:Arrow.Up,5435:dn:Arrow.Up,5468:up:Arrow.Up,5479:dn:Arrow.Right,5510:up:Arrow.Right,5526:dn:Arrow.Left,5544:up:Arrow.Left,5564:dn:Arrow.Left,5619:up:Arrow.Left,5634:dn:Arrow.Left,5680:up:Arrow.Left,5688:dn:Arrow.Left,5721:up:Arrow.Left,5738:dn:Arrow.Up,5788:up:Arrow.Up,5792:dn:Arrow.Up,5805:up:Arrow.Up
SED_NEW='s/, smooth=true//
s/await 5s/await 1s/
s/var evolution = 0/var evolution = 1/'

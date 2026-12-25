ROCKS=0.8
FRAMES=5200
# space to start; then jumps at random, up to the end and a restart
# changes the original as the port, after lessmilk.com: the distances of the rabbits
# and of the enemy, whose sizes are those of the images; the circle over their
# feet; the places and the sizes of the texts; the times of the fades; and the final
# screen waits before it accepts the key
# no key is pressed while the rabbits arrive: the port ignores it, as lessmilk.com
SED_REF='s/h = 0.088, speed/h = 0.088888890296221, speed/
s/w = 0.04, h = 0.093,/w = 0.040000000596046, h = 0.093333333730698,/
s/enter_dist = 0.3,/enter_dist = 0.5,/
s/r = radius + h_bad/r = 0.313/
s/y = 0.5 + (r \* math.sin(a0))/y = 0.19/
s/(1, 0, radius + bad_rect.h)/(1, 0, 0.313)/
s/r = radius + h_rabbit/r = 0.32/
s/radius + rabbit_rect.h/0.32/
s/h0 = 0.045, big = 0.055, small = 0.050/h0 = 0.0511111, big = 0.0562222, small = 0.0511111/
s/y = 0.475/y = 0.4775/
s/y = 0.525/y = 0.5225/
s/HINT_FADE = 300/HINT_FADE = 500/
s/fade_in = \[ alpha = 10 \]/fade_in = [ alpha = 0 ]/
s/, h=25 \], text="start/, h=20 ], text="start/
s/saved_"/saved "/
s/"_rabbits"/" rabbits"/
s/title_rect = \(.*\) y = 0.06/title_rect = \1 y = 0.07/
s/instructions_rect = \(.*\) y = 0.9 /instructions_rect = \1 y = 0.93 /
s/start_label = .*/start_label = [ '"'%'"', x = 0.5, y = 0.07 ]/
/^task End/,/^}/{
s/y = 0.06/y = 0.09/
s/y = 0.125/y = 0.16/
s/await <:key/await 500ms\n        &/
}
/^    pin rabbits = tasks()$/d
s/^    pin bad = spawn Bad()/    pin rabbits = tasks()\n&/'
SED_NEW='s/, smooth=true//'
KEYS=60:dn:Space,65:up:Space,120:dn:Space,134:up:Space,149:dn:Space,158:up:Space,178:dn:Space,206:up:Space,210:dn:Space,217:up:Space,222:dn:Space,253:up:Space,258:dn:Space,268:up:Space,288:dn:Space,296:up:Space,302:dn:Space,347:up:Space,351:dn:Space,359:up:Space,369:dn:Space,409:up:Space,416:dn:Space,447:up:Space,454:dn:Space,495:up:Space,507:dn:Space,518:up:Space,527:dn:Space,538:up:Space,558:dn:Space,599:up:Space,603:dn:Space,639:up:Space,659:dn:Space,713:up:Space,726:dn:Space,768:up:Space,785:dn:Space,809:up:Space,819:dn:Space,868:up:Space,878:dn:Space,919:up:Space,931:dn:Space,957:up:Space,974:dn:Space,1017:up:Space,1022:dn:Space,1059:up:Space,1141:dn:Space,1177:up:Space,1193:dn:Space,1240:up:Space,1245:dn:Space,1271:up:Space,1285:dn:Space,1327:up:Space,1344:dn:Space,1402:up:Space,1407:dn:Space,1442:up:Space,1447:dn:Space,1498:up:Space,1510:dn:Space,1533:up:Space,1548:dn:Space,1554:up:Space,1609:dn:Space,1622:up:Space,1632:dn:Space,1662:up:Space,1680:dn:Space,1695:up:Space,1712:dn:Space,1752:up:Space,1763:dn:Space,1820:up:Space,1836:dn:Space,1886:up:Space,1902:dn:Space,1950:up:Space,1965:dn:Space,1979:up:Space,1984:dn:Space,1998:up:Space,2008:dn:Space,2013:up:Space,2031:dn:Space,2052:up:Space,2151:dn:Space,2200:up:Space,2219:dn:Space,2253:up:Space,2273:dn:Space,2303:up:Space,2318:dn:Space,2329:up:Space,2347:dn:Space,2355:up:Space,2364:dn:Space,2382:up:Space,2399:dn:Space,2411:up:Space,2424:dn:Space,2435:up:Space,2438:dn:Space,2477:up:Space,2483:dn:Space,2527:up:Space,2530:dn:Space,2590:up:Space,2599:dn:Space,2613:up:Space,2624:dn:Space,2667:up:Space,2681:dn:Space,2693:up:Space,2699:dn:Space,2733:up:Space,2751:dn:Space,2775:up:Space,2780:dn:Space,2791:up:Space,2804:dn:Space,2839:up:Space,2847:dn:Space,2865:up:Space,2884:dn:Space,2898:up:Space,2918:dn:Space,2971:up:Space,2990:dn:Space,3036:up:Space,3041:dn:Space,3079:up:Space,3130:dn:Space,3175:up:Space,3185:dn:Space,3241:up:Space,3251:dn:Space,3303:up:Space,3313:dn:Space,3351:up:Space,3369:dn:Space,3420:up:Space,3423:dn:Space,3478:up:Space,3489:dn:Space,3510:up:Space,3519:dn:Space,3552:up:Space,3623:dn:Space,3649:up:Space,3658:dn:Space,3702:up:Space,3705:dn:Space,3751:up:Space,3765:dn:Space,3823:up:Space,3829:dn:Space,3884:up:Space,3893:dn:Space,3909:up:Space,3925:dn:Space,3935:up:Space,3950:dn:Space,3980:up:Space,3985:dn:Space,4000:up:Space,4007:dn:Space,4021:up:Space,4038:dn:Space,4082:up:Space,4100:dn:Space,4114:up:Space,4134:dn:Space,4140:up:Space,4143:dn:Space,4181:up:Space,4188:dn:Space,4248:up:Space,4257:dn:Space,4263:up:Space,4274:dn:Space,4297:up:Space,4316:dn:Space,4369:up:Space,4382:dn:Space,4421:up:Space,4437:dn:Space,4445:up:Space,4459:dn:Space,4506:up:Space,4525:dn:Space,4582:up:Space,4601:dn:Space,4640:up:Space,4647:dn:Space,4707:up:Space,4724:dn:Space,4767:up:Space,4770:dn:Space,4786:up:Space,4793:dn:Space,4837:up:Space,4843:dn:Space,4868:up:Space,4887:dn:Space,4942:up:Space,4948:dn:Space,4968:up:Space,4977:dn:Space,4984:up:Space,4990:dn:Space,5030:up:Space,5033:dn:Space,5066:up:Space,5079:dn:Space,5128:up:Space,5139:dn:Space,5176:up:Space

ROCKS=0.8
FRAMES=4000
# types three sentences and a half, then waits for the bomb, and restarts
# changes the original as the port, after lessmilk.com: the letters centered; where
# the bomb starts; the ground of the city and of the explosion; the sizes of the
# explosion; the shake; the places of the texts; and the times of the final screen
SED_REF='s/BOMB = \[ y = -0.04, w = 0.088, h = 0.144,/BOMB = [ y = -0.08, w = 0.088, h = 0.144,/
s/CITY = \[ y = 0.85/CITY = [ y = 0.842/
s/y = 0.9, w0 = 0.24, h0 = 0.011, w = 0.8, h = 0.38, grow = 700, fade_delay = 1500ms/y = 0.89, w0 = 0.24, h0 = 0.1128, w = 0.8, h = 0.376, grow = 500, fade_delay = 900ms/
s/time = 70/time = 50/
s/score_delay = 1500ms/score_delay = 900ms/
s/restart_delay = 2s/restart_delay = 1900ms/
s/start_x = 0.5 -/start_x = 0.513 -/
s/x = 0.5, y = 0.3 /x = 0.5, y = 0.315 /
s/x = 0.5, y = 0.35 /x = 0.5, y = 0.365 /
s/score_rect = .*/score_rect = [ '"'%'"', x = 0.5, y = 0.22 ]/
s/^        await Motion.linear(char_rect.*/&\n        await(false)/
s/^        await :hit$/&\n    } with {\n        await until (char_rect.y < -0.02)/
s/await until (pico.vs.rect.rect(letra.pub.rect, bomb.pub.rect))/if pico.vs.rect.rect(letra.pub.rect, bomb.pub.rect) {/
s/emit @letra :hit/&\n                        }/
s/^task End (score){/&\n    pico.set.scene [ source = [ '"'!'"', x = 0, y = 0, w = WIN_W, h = WIN_H, anchor = '"'NW'"' ] ]/
s/draw.layer(key, char_rect)/draw.layer(key, [ '"'%'"', x = char_rect.x, y = char_rect.y ])/
/await Motion.linear(y_source/d
/val move, time, y0/a\
await Motion.linear(y_source, [ y = 15 ], 1*time)\
await Motion.linear(y_source, [ y = -15 ], 2*time)\
await Motion.linear(y_source, [ y = 0 ], 1*time)\
await Motion.linear(y_source, [ y = 15 ], 1*time)\
await Motion.linear(y_source, [ y = -15 ], 2*time)\
await Motion.linear(y_source, [ y = 0 ], 1*time)\
await Motion.linear(y_source, [ y = 7.5 ], 1*time)\
await Motion.linear(y_source, [ y = -7.5 ], 2*time)\
await Motion.linear(y_source, [ y = 0 ], 1*time)'
SED_NEW='s/, smooth=true//'
KEYS=100:dn:t,104:up:t,110:dn:y,114:up:y,119:dn:p,123:up:p,131:dn:e,135:up:e,140:dn:t,144:up:t,155:dn:h,159:up:h,170:dn:i,174:up:i,185:dn:s,189:up:s,199:dn:s,203:up:s,210:dn:e,214:up:e,219:dn:n,223:up:n,234:dn:t,238:up:t,242:dn:e,246:up:e,256:dn:n,260:up:n,270:dn:c,274:up:c,278:dn:e,282:up:e,293:dn:t,297:up:t,305:dn:o,309:up:o,316:dn:s,320:up:s,325:dn:t,329:up:t,338:dn:a,342:up:a,346:dn:r,350:up:r,354:dn:t,358:up:t,362:dn:g,366:up:g,378:dn:r,382:up:r,386:dn:e,390:up:e,400:dn:a,404:up:a,411:dn:t,415:up:t,425:dn:n,429:up:n,433:dn:o,437:up:o,449:dn:w,453:up:w,460:dn:k,464:up:k,475:dn:e,479:up:e,490:dn:e,494:up:e,506:dn:p,510:up:p,517:dn:t,521:up:t,530:dn:y,534:up:y,541:dn:p,545:up:p,552:dn:i,556:up:i,567:dn:n,571:up:n,579:dn:g,583:up:g,587:dn:s,591:up:s,601:dn:a,605:up:a,617:dn:v,621:up:v,626:dn:e,630:up:e,636:dn:t,640:up:t,648:dn:h,652:up:h,657:dn:e,661:up:e,670:dn:c,674:up:c,686:dn:i,690:up:i,700:dn:t,704:up:t,716:dn:y,720:up:y,727:dn:f,731:up:f,739:dn:r,743:up:r,751:dn:o,755:up:o,766:dn:m,770:up:m,782:dn:t,786:up:t,796:dn:h,800:up:h,804:dn:e,808:up:e,819:dn:b,823:up:b,830:dn:o,834:up:o,844:dn:m,848:up:m,858:dn:b,862:up:b,868:dn:t,872:up:t,881:dn:h,885:up:h,897:dn:e,901:up:e,910:dn:c,914:up:c,919:dn:i,923:up:i,934:dn:t,938:up:t,950:dn:y,954:up:y,959:dn:i,963:up:i,969:dn:s,973:up:s,985:dn:b,989:up:b,999:dn:e,1003:up:e,1012:dn:i,1016:up:i,1027:dn:n,1031:up:n,1035:dn:g,1039:up:g,3100:dn:t,3104:up:t
MOUSE=2990:dn:250:200,2995:up:250:200

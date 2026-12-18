/image/afterImage/proc/EffectAI(m as mob)
	set waitfor = 0
	appearance = m:appearance
	dir = m:dir
	loc = m:loc
	alpha = 255
	for(var/mob/Player/p in logged_in_players)
		p << src
	animate(src, alpha = 0, time = 5, easing = 1)
	sleep(5)
	del(src)
	return
/image/afterImage/proc/Effect(m as mob)
	set waitfor = 0
	appearance = m:appearance
	dir = m:dir
	loc = m:loc
	alpha = 255
	for(var/mob/Player/p in logged_in_players)
		p << src
	animate(src, alpha = 0, time = 5, easing = 1)
	sleep(5)
	del(src)
	return
/image/dashEffect/proc/Effect(m as mob)
	set waitfor = 0
	appearance = m:appearance
	dir = m:dir
	loc = m:loc
	alpha = 0
	for(var/mob/Player/p in logged_in_players)
		p << src
	animate(src, alpha = 255, time = 1, easing = 1)
	sleep(2)
	animate(src, alpha = 0, time = 3, easing = 1)
	sleep(4)
	del(src)
	return

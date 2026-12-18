/proc/GetPlayerNames()
	var/list/nameList = list()
	for(var/mob/Player/m in logged_in_players)
		nameList += m.myName
	return nameList.Join(",")
/proc/MonitorCPU()
	counter++
	for(var/mob/Player/g in logged_in_players)
		g.AddChatMessage("<font color=yellow>⚙️ CPU Usage: [world.cpu]%</font>")
	sleep(5)
	if(counter < 5)
		spawn(0)
			MonitorCPU()
	else counter = 0
/proc/Admin_Alert(message)
	for(var/mob/Player/M in logged_in_players)
		if(M.admin)
			M.AddChatMessage(message)
/proc/InitializeArenas()
	arenas += list(list("id" = 1, "active" = 0, "players" = list(), "loc1" = locate(320, 152, 4), "loc2" = locate(341, 135, 4), "gobutton" = locate(264, 63, 2), "rdybutton" = locate(268, 63, 2), "arenaopenclose" = locate(266, 63, 2), "matchb" = locate(266, 62, 2)), list("id" = 2, "active" = 0, "players" = list(), "loc1" = locate(320, 189, 4), "loc2" = locate(341, 172, 4), "gobutton" = locate(269, 65, 2), "rdybutton" = locate(273, 65, 2), "arenaopenclose" = locate(271, 65, 2), "matchb" = locate(271, 64, 2)), list("id" = 3, "active" = 0, "players" = list(), "loc1" = locate(281, 188, 4), "loc2" = locate(300, 173, 4), "gobutton" = locate(274, 63, 2), "rdybutton" = locate(278, 63, 2), "arenaopenclose" = locate(276, 63, 2), "matchb" = locate(276, 62, 2)))
	for(var/arena in arenas)
		var/obj/GoButton/g = new()
		g.arena_id = arena["id"]
		g.loc = arena["gobutton"]
		var/obj/rdybutton/r = new()
		r.arena_id = arena["id"]
		r.loc = arena["rdybutton"]
		var/obj/Open_Close/d = new()
		d.arena_id = arena["id"]
		d.loc = arena["arenaopenclose"]
		d.icon_state = "A[d.arena_id]-Open"
		var/obj/match/m = new()
		m.arena_id = arena["id"]
		m.loc = arena["matchb"]
/proc/GetArenaPartner(player)
	var/id
	var/players
	var/mob/self = player
	for(var/arena_data in arenas)
		id = arena_data["id"]
		players = arena_data["players"]
		if(self in players)
			var/mob/Player/partner = null
			for(var/mob/Player/p in players)
				if(p != self)
					partner = p
					break
			if(partner)
				var/percent = max(0, min(round(self.powerlevel / self.maxpowerlevel * 100, 1), 100))
				if(percent == 0)
					percent = 1
				for(var/mob/Player/g in logged_in_players)
					g.AddChatMessage("<font color=#3078A1>Alert: </font color>Arena [id]: <font color=green></b>[player]<font color=white> has left the match with <font color=red>([percent]%)</font color> powerlevel left")
				partner.arena = 0
				partner.safezone = 1
				partner.loc = locate(270, 60, 2)
				var/obj/Open_Close/d = locate() in arena_data["arenaopenclose"]
				if(d)
					d.icon_state = "A[id]-Open"
			return
/proc/GetArenaOut(player)
	var/id
	var/players
	var/mob/Player/self = player
	for(var/arena_data in arenas)
		id = arena_data["id"]
		players = arena_data["players"]
		if(self in players)
			var/mob/Player/partner = null
			for(var/mob/Player/p in players)
				if(p != self)
					partner = p
					break
			if(partner)
				var/percent = max(0, min(round(self.powerlevel / self.maxpowerlevel * 100, 1), 100))
				if(percent == 0)
					percent = 1
				for(var/mob/Player/g in logged_in_players)
					g.AddChatMessage("<font color=#3078A1>Alert: </font color>Arena [id]: <font color=green></b>[self]<font color=white> has win the match with <font color=red>([percent]%)</font color> powerlevel left")
				partner.arena = 0
				partner.safezone = 1
				partner.loc = locate(270, 60, 2)
				partner.arenadeaths++
				self.arenakills++
				self.arena = 0
				self.safezone = 1
				self.loc = locate(270, 60, 2)
				var/obj/Open_Close/d = locate() in arena_data["arenaopenclose"]
				if(d)
					d.icon_state = "A[id]-Open"
			return
/proc/invert_list(l)
	var/theList[0]
	for(var/i = length(l), i > 0, i--)
		theList += l[i]
	return theList
/proc/invert_text(t as text)
	var/new_list[0]
	for(var/i = 1, i <= length(t), i++)
		new_list += copytext(t, i, i + 1)
	new_list = invert_list(new_list)
	return jointext(new_list, "")
/proc/add_commas(t as text)
	var/new_text
	t = invert_text(t)
	var/counter = 0
	for(var/i = 1, i <= length(t), i++)
		new_text += copytext(t, i, i + 1)
		counter++
		if(counter == 3 && i != length(t))
			new_text += ","
			counter = 0
	return invert_text(new_text)
/proc/add_score(name, key, date, level, arenaWins, score)
	var/old_entry
	for(var/v in scoreboard)
		var/old_entry_list = params_2_list(v)
		if(old_entry_list[1] == name && old_entry_list[2] == key)
			old_entry = v
	if(old_entry)
		var/old_entry_list = params_2_list(old_entry)
		var/old_score = text2num(old_entry_list[6])
		var/old_wins = text2num(old_entry_list[5])
		var/old_level = text2num(old_entry_list[4])
		if(old_score == score && old_wins == arenaWins && old_level == level)
			return
		scoreboard -= old_entry
	scoreboard += "[name];[key];[date];[level];[arenaWins];[score]"
	scoreboard = sort_scoreboard()
/proc/sort_scoreboard()
	var/new_scoreboard[0]
	var/names[0]
	var/keys[0]
	var/dates[0]
	var/levels[0]
	var/arenaWins[0]
	var/scores[0]
	for(var/v in scoreboard)
		var/entry = params_2_list(v)
		names += entry[1]
		keys += entry[2]
		dates += entry[3]
		levels += entry[4]
		arenaWins += entry[5]
		scores += text2num(entry[6])
	while(scores.len)
		var/pos = scores.Find(max(scores))
		new_scoreboard += "[names[pos]];[keys[pos]];[dates[pos]];[levels[pos]];[arenaWins[pos]];[scores[pos]]"
		names.Cut(pos, pos + 1)
		keys.Cut(pos, pos + 1)
		dates.Cut(pos, pos + 1)
		levels.Cut(pos, pos + 1)
		arenaWins.Cut(pos, pos + 1)
		scores.Cut(pos, pos + 1)
	return new_scoreboard
/proc/CleanScoreboard()
	var/cleaned[0]
	for(var/v in scoreboard)
		var/e = params_2_list(v)
		if(length(e) == 6)
			cleaned += v
	scoreboard = cleaned
/proc/EscapeRegex(text)
	text = replacetext(text, "\\", "\\\\")
	text = replacetext(text, ".", "\\.")
	text = replacetext(text, "*", "\\*")
	text = replacetext(text, "+", "\\+")
	text = replacetext(text, "?", "\\?")
	text = replacetext(text, "|", "\\|")
	text = replacetext(text, "{", "\\{")
	text = replacetext(text, "}", "\\}")
	text = replacetext(text, "(", "\\(")
	text = replacetext(text, ")", "\\)")
	text = replacetext(text, "\[", "\[")
	text = replacetext(text, "\]", "\\\]")
	text = replacetext(text, "^", "\\^")
	text = replacetext(text, "$", "\\$")
	text = replacetext(text, ":", "\\:")
	return text
/proc/validate_name(client/m as mob, new_name)
	if(!new_name)
		return "Please enter your name!"
	if(length(new_name) > 20)
		return "Your name is too long!"
	if(length(new_name) < 3)
		return "Your name is too short!"
	var/first_letter = copytext(new_name, 1, 2)
	if(!capital_letters.Find(first_letter))
		return "Your name must start with a capital!"
	if(m.key != "Phat T" && new_name == m.key)
		return "Your name cannot be the same as your key!"
	return null
/proc/Check_Saved_Player_Guild(client/m as mob, slot)
	var/guildrank
	var/savefile/player_file = new("SaveFiles/players/[m.ckey]([slot]).sav")
	player_file["guildrank"] >> guildrank
	if(guildrank == "Leader")
		return 1
	return 0
/proc/damage(mob/attacker as mob, defender as mob, damage)
	if(istype(attacker, /mob/Player) && istype(defender, /mob/Player))
		handle_player_vs_player(attacker, defender, damage)
	else if(istype(attacker, /mob/Player) && istype(defender, /mob/Monsters))
		handle_player_vs_monster(attacker, defender, damage)
	else if(istype(attacker, /mob/Monsters) && istype(defender, /mob/Player))
		handle_monster_vs_player(attacker, defender, damage)
	else if(istype(attacker, /mob/Monsters) && istype(defender, /mob/Monsters))
		handle_monster_vs_monster(attacker, defender, damage)
	else if(istype(attacker, /mob/Player) && istype(defender, /mob/Defenders))
		handle_player_vs_defender(attacker, defender, damage)
		return
	attacker.DeadSystem(defender)
/proc/damage_calculations(mob/attacker as mob, mob/defender as mob, damage)
	if(defender.powerlevel <= 0 && !istype(defender, /mob/Monsters/Dummy))
		return
	if(prob(defender.dodge))
		show_damage(defender, "Dodge", "#CCCCCC", "Verdana", 2, 70, rand(-8, 8), 5, 8, 10, null, 1, 1)
		return
	var/dmg = damage
	if(prob(attacker.critical))
		dmg = round(damage * 2)
		show_damage(defender, "[dmg]!", "#FF9900", "Impact", 3, 90, rand(-6, 6), 5, 12, 10, null, 1, 1)
	else
		dmg = round(damage)
		show_damage(defender, "[dmg]", "#FFFFFF", "Verdana", 2, 70, rand(-2, 2), 5, 8, 10, null, 0, 0)
	defender.powerlevel -= dmg
/proc/calculate_damage(power, defense)
	return max(1, round(power * 10 - defense ** 1.2 * 1.5 + 2))
/proc/get_turf(A as mob|obj|turf|area)
	if(!A)
		return null
	if(isturf(A))
		return A
	if(ismovable(A) && A:loc)
		return get_turf(A:loc)
	return locate(A:x, A:y, A:z)
/proc/calculate_experience(mob/player as mob, Target as mob)
	var/exp_gain = round(Target:level * Target:exp)
	if(Target:level + 10 < player.level)
		exp_gain = max(1, exp_gain / 2)
	return exp_gain
/proc/handle_monster_vs_monster(attacker as mob, defender as mob, damage)
	damage_calculations(attacker, defender, damage)
	if(defender:name == "Dummy")
		return
	J_update(defender)
/proc/handle_monster_vs_player(attacker as mob, mob/Player/defender as mob, damage)
	damage_calculations(attacker, defender, damage)
	defender.UpdateHud()
	defender.ResetStates()
/proc/handle_player_vs_defender(mob/attacker as mob, mob/Defenders/defender as mob, damage)
	if(!GuildWars)
		return
	if(defender.hp <= 0)
		return
	if(prob(10))
		show_damage(defender, "Dodge", "#CCCCCC", "Verdana", 2, 70, rand(-8, 8), 5, 8, 10, null, 1, 1)
		return
	var/dmg = damage
	if(prob(attacker.critical))
		dmg = round(damage * 2)
		show_damage(defender, "[dmg]!", "#FF9900", "Impact", 3, 90, rand(-6, 6), 5, 12, 10, null, 1, 1)
	else
		dmg = round(damage)
		show_damage(defender, "[dmg]", "#FFFFFF", "Verdana", 2, 70, rand(-2, 2), 5, 8, 10, null, 0, 0)
	defender.TakeDamage(dmg)
/proc/handle_player_vs_monster(attacker as mob, mob/Monsters/defender as mob, damage)
	damage_calculations(attacker, defender, damage)
	if(defender.name == "Dummy")
		return
	J_update(defender)
	if(defender.target && prob(20))
		defender.target = attacker
/proc/handle_player_vs_player(attacker, defender, damage)
	var/mob/Player/Pl = attacker
	var/mob/Player/def = defender
	if(Pl.level < 20 || def.level < 20)
		Pl.AddGameLog("<font color=gray>PvP will be activated at level 20</font color>")
		return
	damage_calculations(Pl, def, damage)
	def.UpdateHud()
	def.ResetStates()
/proc/WhoOnline()
	var/players = logged_in_players.Copy()
	var/amount = players:len
	var/_savedMSG = ""
	_savedMSG += "----------------------------------------------\n"
	for(var/mob/Player/M in players)
		var/status = M.Afk ? "[M.Afk]" : "{ON}"
		var/details = "[M] {LvL: [M.level]} {Race: [M.race]} "
		details += status
		_savedMSG += details + "\n"
	_savedMSG += "World Time: [Clock()]\n"
	_savedMSG += "Players Online: [amount]\n"
	_savedMSG += "----------------------------------------------"
	return _savedMSG
/proc/RestoreDragonballs(db_type)
	set waitfor = 0
	set background = 1
	var/range_x
	var/range_y
	var/map_z
	var/icon_path
	if(db_type == "Earth")
		range_x = list(2, 349)
		range_y = list(2, 349)
		map_z = 1
		icon_path = 'Dragonballs_Earth.dmi'
	else if(db_type == "Namek")
		range_x = list(201, 349)
		range_y = list(200, 349)
		map_z = 3
		icon_path = 'Dragonballs_Namek.dmi'
	var/db_list = db_type == "Earth" ? earth_dragonballs : namek_dragonballs
	var/max_count = db_type == "Earth" ? 7 : 7
	for(var/i = 1 to max_count)
		if(!db_list[i])
			var/randx = rand(range_x[1], range_x[2])
			var/randy = rand(range_y[1], range_y[2])
			var/obj/Items/Dragonballs/DB = new/obj/Items/Dragonballs(loc = locate(randx, randy, map_z))
			DB.icon = icon_path
			DB.icon_state = "[i]"
			DB.name = "[db_type] Dragonball [i]"
			DB.db_type = db_type
			db_list[i] = 1
/proc/lowercase(text)
	var/result = ""
	for(var/i = 1, i <= length(text), i++)
		var/char = copytext(text, i, i + 1)
		result += lowertext(char)
	return result
/proc/GetDate()
	var/month = "[time2text(world.timeofday, "MM")]"
	if(copytext(month, 1, 2) == "0")
		month = copytext(month, 2)
	var/day = "[time2text(world.timeofday, "DD")]"
	if(copytext(day, 1, 2) == "0")
		day = copytext(day, 2)
	var/year = "[time2text(world.timeofday, "YY")]"
	var/date = "[month]/[day]/[year]"
	return date
/proc/Direction(T as text)
	switch(T)
		if(1)
			return "North"
		if(2)
			return "South"
		if(4)
			return "East"
		if(8)
			return "West"
		if(5)
			return "North-East"
		if(6)
			return "South-East"
		if(9)
			return "North-West"
		if(10)
			return "South-West"
	return "Unknown"
/proc/params_2_list(string)
	var/theMarker
	var/return_list[0]
	for(theMarker = findtext(string, ";"), theMarker, theMarker = findtext(string, ";"))
		return_list += copytext(string, 1, theMarker)
		if(findtext(string, ";") && length(string) > 1)
			string = copytext(string, theMarker + 1)
	return_list += string
	return return_list
/proc/cn(n)
	var/neg
	if(n < 0)
		neg = 1
		n = -n
	. = ""
	if(n > round(n))
		. = copytext("[n - round(n) + 1]", 2)
		n = round(n)
	while(n >= 1000)
		var/m = n % 1000
		. = ",[copytext("[m + 1000]", 2)][.]"
		n = round((n - m) / 1000, 1)
	. = "[n][.]"
	if(neg)
		. = "-[.]"
/proc/Check_Direction(g as mob)
	var/next_tile = get_step(g, g:dir)
	if(!next_tile)
		return 0
	if(next_tile:density)
		return 1
	var/mob/m = locate() in next_tile
	if(m && m.density)
		return 1
	var/obj/o = locate() in next_tile
	if(o && o.density)
		return 1
	return 0
/proc/cn_short(n)
	if(n >= 1000000)
		return "[round(n / 1000000, 0.01)]M"
	else if(n >= 1000)
		return "[round(n / 1000, 0.01)]k"
	else return "[n]"
/proc/Save_Guilds()
	var/savefile/savefile_guilds = new("GuildSaving/Guilds.sav")
	if(!guild_objects || !guild_objects.len)
		return
	savefile_guilds["Guilds"] << guild_objects
/proc/Load_Guilds()
	var/savefile/savefile_guilds = new("GuildSaving/Guilds.sav")
	if(guild_objects && guild_objects.len)
		for(var/obj/Items/Guild_Objects/Guild_Approved/Guild in guild_objects)
			del(Guild)
		guild_objects.Cut()
	savefile_guilds["Guilds"] >> guild_objects
	if(!guild_objects || !guild_objects.len)
		return
/proc/AlreadyExists(name, tag)
	name = lowertext(name)
	tag = lowertext(tag)
	for(var/obj/Items/Guild_Objects/Guild_Approved/G in guild_objects)
		if(lowertext(G.name) == name || lowertext(G.tag) == tag)
			return 1
	return 0
/proc/Guild_Alert(mob/Player/m as mob, message)
	for(var/mob/Player/M in logged_in_players)
		if(M.guildname == m.guildname)
			M.AddChatMessage(message)
/proc/WaitUntilNextHour()
	set waitfor = 0
	set background = 1
	var/cur_time = world.timeofday
	var/time_in_hour = cur_time % 36000
	var/time_until_next_hour = 36000 - time_in_hour
	sleep(time_until_next_hour)
	GuildWar()
/proc/GuildWar()
	set waitfor = 0
	if(GuildWars)
		return
	GuildWars = 1
	for(var/mob/Player/M in logged_in_players)
		M.AddChatMessage("\n\t\t<div style='\n\t\t\tbackground: linear-gradient(90deg, #1a1a1a, #2a1f1f);\n\t\t\tpadding: 6px 10px;\n\t\t\tborder: 1px solid gold;\n\t\t\tborder-radius: 8px;\n\t\t\tcolor: gold;\n\t\t\tfont-weight: bold;\n\t\t\ttext-align: center;\n\t\t\tfont-size: 9px;\n\t\t\tfont-family: Orbitron, sans-serif;\n\t\t\tbox-shadow: 0 0 6px rgba(255, 215, 0, 0.5);\n\t\t\tanimation: pulseGlow 2s infinite;\n\t\t'>\n\t\t\t<span style='font-size: 14px; color: #ff4444;'>⚔️</span>\n\t\t\t<span style='color: #ffffff;'> Guild Wars </span>\n\t\t\t<span style='color: #ff4444;'> Have Begun! </span>\n\t\t\t<span style='font-size: 14px; color: #ff4444;'>⚔️</span>\n\t\t</div>\n\n\t\t<style>\n\t\t@keyframes pulseGlow {\n\t\t\t0% { box-shadow: 0 0 6px rgba(255, 215, 0, 0.5); }\n\t\t\t50% { box-shadow: 0 0 10px rgba(255, 215, 0, 0.9); }\n\t\t\t100% { box-shadow: 0 0 6px rgba(255, 215, 0, 0.5); }\n\t\t}\n\t\t</style>\n\t\t")
	for(var/mob/Defenders/D in global_defenders)
		D.overlays -= /obj/shieldOverlay
		D.Reset()
	for(var/turf/Barriers/S in defender_shields)
		S.Reset()
	sleep(9000)
	for(var/mob/Player/M in logged_in_players)
		M.AddChatMessage("\n\t\t<div style='\n\t\t\tbackground: linear-gradient(90deg, #1a1a1a, #232323);\n\t\t\tpadding: 6px 10px;\n\t\t\tborder: 1px solid silver;\n\t\t\tborder-radius: 8px;\n\t\t\tcolor: #d0d0d0;\n\t\t\tfont-weight: bold;\n\t\t\ttext-align: center;\n\t\t\tfont-size: 9px;\n\t\t\tfont-family: Orbitron, sans-serif;\n\t\t\tbox-shadow: 0 0 6px rgba(192,192,192,0.4);\n\t\t\tanimation: fadePulse 2s infinite;\n\t\t'>\n\t\t\t<span style='font-size: 13px; color: #c0c0c0;'>⚪</span>\n\t\t\t<span style='color: #e0e0e0;'> Guild Wars </span>\n\t\t\t<span style='color: #90ee90;'> Have Ended </span>\n\t\t\t<span style='font-size: 13px; color: #c0c0c0;'>⚪</span>\n\t\t</div>\n\n\t\t<style>\n\t\t@keyframes fadePulse {\n\t\t\t0% { box-shadow: 0 0 6px rgba(192,192,192,0.3); }\n\t\t\t50% { box-shadow: 0 0 10px rgba(192,192,192,0.6); }\n\t\t\t100% { box-shadow: 0 0 6px rgba(192,192,192,0.3); }\n\t\t}\n\t\t</style>\n\t\t")
	GuildWars = 0
	if(length(inguild_base) > 0)
		for(var/mob/Player/pl in inguild_base)
			if(pl)
				inguild_base -= pl
				pl.questzone = 0
				pl.loc = locate(37, 26, 1)
	sleep(36000)
	if(!GuildWars)
		GuildWar()
/proc/ProcessMonsterAggro()
	for(var/mob/Player/P in logged_in_players)
		if(P.dead || P.flying || P.safezone)
			continue
		for(var/mob/Monsters/M in inactive_monsters)
			if(!M || M.is_thrown)
				continue
			if(P.z != M.z || P.planet != M.planet)
				continue
			var/dx = abs(P.x - M.x)
			if(dx > M.aggro_dist)
				continue
			var/dy = abs(P.y - M.y)
			if(dy > M.aggro_dist)
				continue
			M.target = P
			active_monsters |= M
			inactive_monsters -= M
/proc/ProcessActiveMonsters()
	for(var/mob/Monsters/M in active_monsters)
		M.AIBatchProcess()
/proc/manual_get_dir(a as mob|obj|turf|area, b as mob|obj|turf|area)
	var/dx = b:x - a:x
	var/dy = b:y - a:y
	if(dx == 0 && dy > 0)
		return 1
	if(dx == 0 && dy < 0)
		return 2
	if(dy == 0 && dx > 0)
		return 4
	if(dy == 0 && dx < 0)
		return 8
	return get_dir(a, b)
/proc/createAfterimageAI(m as mob)
	set waitfor = 0
	var/image/afterImage/afterimage_img = new()
	afterimage_img.EffectAI(m)
/proc/InitializeBars(mob/Monsters/M as mob)
	if(!("health" in M.bars))
		var/J_Meter/health_bar/health_bar = new()
		health_bar.owner = M
		M.bars["health"] = health_bar
		M.vis_contents += health_bar
/proc/J_showbars(M as mob)
	J_togglebars(M, 1)
/proc/J_hidebars(mob/Monsters/M as mob)
	if(M.powerlevel == M.last_shown_powerlevel)
		return
	M.last_shown_powerlevel = M.powerlevel
	J_togglebars(M, 0)
/proc/J_updatebar(mob/Monsters/M as mob, meter, val1, val2)
	var/J_Meter/I = M.bars[meter]
	if(!I)
		return
	if(val1 > val2)
		val1 = val2
	var/new_state = "[round((I.states - 1) * val1 / val2, 1) + 1]"
	if(I.icon_state != new_state)
		I.icon_state = new_state
/proc/J_update(mob/M as mob)
	J_updatebar(M, "health", M.powerlevel, M.maxpowerlevel)
/proc/Schedule_Respawn(mob/Monsters/n as mob)
	if(!n || !n.spawndelay)
		return
	Deactivate_Monster(n)
	monster_respawn_queue += list(list("n" = n, "time" = world.time + n.spawndelay))
/proc/ProcessRespawnQueue()
	var/n
	for(var/i = monster_respawn_queue.len, i > 0, i--)
		var/entry = monster_respawn_queue[i]
		if(!islist(entry))
			monster_respawn_queue.Cut(i, i + 1)
			continue
		n = entry["n"]
		var/respawn_time = entry["time"]
		if(!n)
			monster_respawn_queue.Cut(i, i + 1)
			continue
		var/remaining = max(0, respawn_time - world.time)
		if(remaining > 0)
			continue
		Reactivate_Monster(n)
		monster_respawn_queue.Cut(i, i + 1)
/proc/Deactivate_Monster(mob/Monsters/n as mob)
	active_monsters -= n
	inactive_monsters -= n
	n.density = 0
	n.target = null
	walk(n, 0)
	n.loc = locate(null)
	if(n.max_forms > 1 || n.form_data && n:form_data:len)
		n.ResetForm()
/proc/Reactivate_Monster(mob/Monsters/n as mob)
	n.density = 1
	n.powerlevel = n.maxpowerlevel
	n.loc = n.home_loc
	n.dir = 2
	n.target = null
	J_update(n)
	active_monsters -= n
	inactive_monsters += n
/proc/check_byond_version(client/C)
	if(C.byond_build < 1660)
		world.log << "<font color=red>User [C.key] has outdated BYOND version (516.[C.byond_build])"
		del(C)
/proc/GeneratePlayerInfoHtml(mob/Player/P as mob)
	var/html
	html = "<html><head><title>[P] ([P.key])'s Info</title></head><body style='margin:0;padding:0;'>"
	html += "<style>"
	html += "body { background: linear-gradient(to bottom, #0a0f1c, #1a2636); color: #e0e0e0; font-family: 'Segoe UI', 'Verdana', sans-serif; margin: 0; min-height: 100vh; overflow: auto; display: flex; flex-direction: column; align-items: center; }"
	html += ".wrapper { display: flex; justify-content: center; align-items: center; width: 100%; max-width: 600px; padding: 20px; box-sizing: border-box; }"
	html += ".card { background: linear-gradient(145deg, #111b2d, #0d131f); border: 1px solid #2a3b4d; box-shadow: 0 6px 20px rgba(0, 255, 255, 0.25), inset 0 0 10px rgba(0, 255, 255, 0.15); border-radius: 12px; padding: 25px; width: 100%; max-width: 360px; min-height: 340px; backdrop-filter: blur(5px); transition: transform 0.3s ease, box-shadow 0.3s ease; }"
	html += ".card:hover { transform: translateY(-8px); box-shadow: 0 10px 30px rgba(0, 255, 255, 0.35); }"
	html += ".card-title { text-align: center; font-size: 12px; color: #00f0ff; font-weight: bold; margin: 0 0 20px; text-shadow: 0 0 10px #00f0ff, 0 0 15px rgba(0, 240, 255, 0.6); text-transform: uppercase; letter-spacing: 1px; }"
	html += ".info { margin-bottom: 10px; padding: 10px; border-radius: 8px; background: rgba(255, 255, 255, 0.03); transition: all 0.2s ease; display: flex; justify-content: space-between; align-items: center; }"
	html += ".info:hover { background: rgba(0, 240, 255, 0.1); transform: translateX(5px); }"
	html += ".label { color: #8fa3bb; font-size: 11px; font-weight: 500; text-transform: uppercase; letter-spacing: 0.5px; }"
	html += ".value { font-size: 13px; font-weight: bold; text-shadow: 0 0 5px rgba(255, 255, 255, 0.3); }"
	html += "@media (max-width: 400px) { .card { padding: 15px; min-height: 280px; } .card-title { font-size: 16px; } .info { padding: 8px; } .label, .value { font-size: 10px; } }"
	html += "</style>"
	html += "<div class='wrapper'><div class='card'>"
	html += "<div class='card-title'>[P] ([P.key])</div>"
	var/info = list("Name (Key):" = list("[P] ([P.key])", "#F1C40F"), "Gender:" = list("[P.Gender]", "#5DADE2"), "Race:" = list("[P.race]", "#E67E22"), "Level:" = list("[P.level]", "#2ECC71"), "Date Joined:" = list("[P.joindate]", "#BDC3C7"), "Arena Wins / Losses:" = list("[P.arenakills] / [P.arenadeaths]", "#9B59B6"))
	for(var/title in info)
		var/value = info[title][1]
		var/color = info[title][2]
		html += "<div class='info'>"
		html += "<span class='label'>[title]</span>"
		html += "<span class='value' style='color:[color]'>[value]</span>"
		html += "</div>"
	html += "</div></div></body></html>"
	return html
/proc/CreatePolicemanQuest()
	var/datum/Quest/police_man = new()
	police_man.id = "PolicemanQuest"
	police_man.name = "<font size=3><b>FIRST RABBIT HUNT"
	police_man.icon = 'Policeman.png'
	police_man.description = "Welcome to your first quest. Capture 10 rabbits around town."
	police_man.questIcon = 'Net.png'
	police_man.objective_text = "Catch 10 Rabbits"
	police_man.completed_text = "Quest Complete"
	police_man.questProb = 80
	var/datum/QuestObjective/KillObjective/kill_objective = new()
	kill_objective.target_count = 10
	kill_objective.target_type = "Rabbit"
	police_man.AddObjective(kill_objective)
	var/datum/Reward/Experience/exp_reward = new()
	exp_reward.amount = 100
	police_man.AddReward(exp_reward)
	var/datum/Reward/Zenni/zenni_reward = new()
	zenni_reward.amount = 3
	police_man.AddReward(zenni_reward)
	return police_man
/proc/CreateSibamanQuest()
	var/datum/Quest/saibaman = new()
	saibaman.id = "SaibamenQuest"
	saibaman.name = "<font size=3><b>THE CLAWS"
	saibaman.icon = 'Yamcha.png'
	saibaman.description = "'Found Claw'"
	saibaman.questIcon = 'Claw.png'
	saibaman.objective_text = "Collect 10 Claws"
	saibaman.completed_text = "Quest Complete."
	saibaman.questProb = 80
	var/datum/QuestObjective/KillObjective/kill_objective = new()
	kill_objective.target_count = 10
	kill_objective.target_type = "Baby Saibaman"
	saibaman.AddObjective(kill_objective)
	var/datum/Reward/Experience/exp_reward = new()
	exp_reward.amount = 160
	saibaman.AddReward(exp_reward)
	var/datum/Reward/Zenni/zenni_reward = new()
	zenni_reward.amount = 5
	saibaman.AddReward(zenni_reward)
	return saibaman
/proc/CreateMutatedSibamanQuest()
	var/datum/Quest/mutatedosaibaman = new()
	mutatedosaibaman.id = "MutatedSaibamenQuest"
	mutatedosaibaman.name = "<font size=3><b>TERROR IN CAVE"
	mutatedosaibaman.icon = 'Miner.png'
	mutatedosaibaman.description = "'Found Mutated Head'"
	mutatedosaibaman.questIcon = 'MutatedHead.png'
	mutatedosaibaman.objective_text = "Collect 1 Mutated Head"
	mutatedosaibaman.completed_text = "Quest Complete."
	mutatedosaibaman.questProb = 100
	var/datum/QuestObjective/KillObjective/kill_objective = new()
	kill_objective.target_count = 1
	kill_objective.target_type = "Mutated Saibaman"
	mutatedosaibaman.AddObjective(kill_objective)
	var/datum/Reward/Experience/exp_reward = new()
	exp_reward.amount = 280
	mutatedosaibaman.AddReward(exp_reward)
	var/datum/Reward/Zenni/zenni_reward = new()
	zenni_reward.amount = 8
	mutatedosaibaman.AddReward(zenni_reward)
	return mutatedosaibaman
/proc/CreatePilafQuest()
	var/datum/Quest/pilafQuest = new()
	pilafQuest.id = "PilafQuest"
	pilafQuest.name = "<font size=3><b>OLD FOE PILAF"
	pilafQuest.icon = 'Krillin.png'
	pilafQuest.description = "'Pilaf Defeted'"
	pilafQuest.questIcon = 'Pilaf.png'
	pilafQuest.objective_text = "Defeat Pilaf"
	pilafQuest.completed_text = "Quest Complete."
	pilafQuest.questProb = 100
	var/datum/QuestObjective/KillObjective/kill_objective = new()
	kill_objective.target_count = 1
	kill_objective.target_type = "Pilaf"
	pilafQuest.AddObjective(kill_objective)
	var/datum/Reward/Experience/exp_reward = new()
	exp_reward.amount = 360
	pilafQuest.AddReward(exp_reward)
	var/datum/Reward/Zenni/zenni_reward = new()
	zenni_reward.amount = 10
	pilafQuest.AddReward(zenni_reward)
	return pilafQuest
/proc/CreateSnowQuest()
	var/datum/Quest/snowQuest = new()
	snowQuest.id = "SnowQuest"
	snowQuest.name = "<font size=3><b>ICE FOR SNOW"
	snowQuest.icon = 'Snow.png'
	snowQuest.description = "'Found : Ice Crystal'"
	snowQuest.questIcon = 'IceCrystal.png'
	snowQuest.objective_text = "Collect 22 Ice Crystals"
	snowQuest.completed_text = "Quest Complete."
	snowQuest.questProb = 85
	var/datum/QuestObjective/KillObjective/kill_objective = new()
	kill_objective.target_count = 22
	kill_objective.target_type = "Snow Saibaman"
	snowQuest.AddObjective(kill_objective)
	var/datum/Reward/Experience/exp_reward = new()
	exp_reward.amount = 1100
	snowQuest.AddReward(exp_reward)
	var/datum/Reward/Zenni/zenni_reward = new()
	zenni_reward.amount = 15
	snowQuest.AddReward(zenni_reward)
	return snowQuest
/proc/CreateMuscleTowerQuest()
	var/datum/Quest/muscleTowerQuest = new()
	muscleTowerQuest.id = "MuscleTowerQuest"
	muscleTowerQuest.name = "<font size=3><b>MUSCLE TOWER"
	muscleTowerQuest.icon = 'VillageChief.png'
	muscleTowerQuest.description = "'Defeated : General White'"
	muscleTowerQuest.questIcon = 'GeneralWhite.png'
	muscleTowerQuest.objective_text = "Defeat General White"
	muscleTowerQuest.completed_text = "Quest Complete."
	muscleTowerQuest.questProb = 100
	var/datum/QuestObjective/KillObjective/kill_objective = new()
	kill_objective.target_count = 1
	kill_objective.target_type = "General White"
	muscleTowerQuest.AddObjective(kill_objective)
	var/datum/Reward/Experience/exp_reward = new()
	exp_reward.amount = 1300
	muscleTowerQuest.AddReward(exp_reward)
	var/datum/Reward/Zenni/zenni_reward = new()
	zenni_reward.amount = 18
	muscleTowerQuest.AddReward(zenni_reward)
	return muscleTowerQuest
/proc/CreateRedRibbonBadgeQuest()
	var/datum/Quest/RedRibbonBadgeQuest = new()
	RedRibbonBadgeQuest.id = "RedRibbonBadgeQuest"
	RedRibbonBadgeQuest.name = "<font size=3><b>RED RIBBON BADGES"
	RedRibbonBadgeQuest.icon = 'Oolong.png'
	RedRibbonBadgeQuest.description = "'Found : Red Ribbon Badge'"
	RedRibbonBadgeQuest.questIcon = 'RedRibbonMedal.png'
	RedRibbonBadgeQuest.objective_text = "Collect 22 Red Ribbon Badges"
	RedRibbonBadgeQuest.completed_text = "Quest Complete."
	RedRibbonBadgeQuest.questProb = 100
	var/datum/QuestObjective/KillObjective/kill_objective = new()
	kill_objective.target_count = 22
	kill_objective.target_type = "Red Ribbon Major"
	RedRibbonBadgeQuest.AddObjective(kill_objective)
	var/datum/Reward/Experience/exp_reward = new()
	exp_reward.amount = 1600
	RedRibbonBadgeQuest.AddReward(exp_reward)
	var/datum/Reward/Zenni/zenni_reward = new()
	zenni_reward.amount = 22
	RedRibbonBadgeQuest.AddReward(zenni_reward)
	return RedRibbonBadgeQuest
/proc/CreateRedRibbonCommanderRedQuest()
	var/datum/Quest/RedRibbonCommanderRedQuest = new()
	RedRibbonCommanderRedQuest.id = "RedRibbonCommanderRedQuest"
	RedRibbonCommanderRedQuest.name = "<font size=3><b>COMMANDER RE"
	RedRibbonCommanderRedQuest.icon = 'Puar.png'
	RedRibbonCommanderRedQuest.description = "'Defeated : Commander Red'"
	RedRibbonCommanderRedQuest.questIcon = 'CommanderRed.png'
	RedRibbonCommanderRedQuest.objective_text = "Defeat Commander Red"
	RedRibbonCommanderRedQuest.completed_text = "Quest Complete."
	RedRibbonCommanderRedQuest.questProb = 100
	var/datum/QuestObjective/KillObjective/kill_objective = new()
	kill_objective.target_count = 1
	kill_objective.target_type = "Commander Red"
	RedRibbonCommanderRedQuest.AddObjective(kill_objective)
	var/datum/Reward/Experience/exp_reward = new()
	exp_reward.amount = 3200
	RedRibbonCommanderRedQuest.AddReward(exp_reward)
	var/datum/Reward/Zenni/zenni_reward = new()
	zenni_reward.amount = 25
	RedRibbonCommanderRedQuest.AddReward(zenni_reward)
	return RedRibbonCommanderRedQuest
/proc/CreateFutureTellerBabaQuest()
	var/datum/Quest/futuretellerbabaQuest = new()
	futuretellerbabaQuest.id = "FutureTellerBabaQuest"
	futuretellerbabaQuest.name = "<font size=3><b>INTO THE FUTURE"
	futuretellerbabaQuest.icon = 'Baba.png'
	futuretellerbabaQuest.description = "'Defeated : Devil Man'"
	futuretellerbabaQuest.questIcon = 'DevilMan.png'
	futuretellerbabaQuest.objective_text = "Defeat Devil Man"
	futuretellerbabaQuest.completed_text = "Quest Complete."
	futuretellerbabaQuest.questProb = 100
	var/datum/QuestObjective/KillObjective/kill_objective = new()
	kill_objective.target_count = 1
	kill_objective.target_type = "Devil Man"
	futuretellerbabaQuest.AddObjective(kill_objective)
	var/datum/Reward/Experience/exp_reward = new()
	exp_reward.amount = 4000
	futuretellerbabaQuest.AddReward(exp_reward)
	var/datum/Reward/Zenni/zenni_reward = new()
	zenni_reward.amount = 28
	futuretellerbabaQuest.AddReward(zenni_reward)
	return futuretellerbabaQuest
/proc/CreateMetalShardQuest()
	var/datum/Quest/createmetalshardquest = new()
	createmetalshardquest.id = "MetalShardQuest"
	createmetalshardquest.name = "<font size=3><b>METAL FRIENDS"
	createmetalshardquest.icon = 'Scientist.png'
	createmetalshardquest.description = "'Found : Metal Shard'"
	createmetalshardquest.questIcon = 'MetalShard.png'
	createmetalshardquest.objective_text = "Collect 22 Metal Shards"
	createmetalshardquest.completed_text = "Quest Complete."
	createmetalshardquest.questProb = 85
	var/datum/QuestObjective/KillObjective/kill_objective = new()
	kill_objective.target_count = 22
	kill_objective.target_type = "Metal Saibaman"
	createmetalshardquest.AddObjective(kill_objective)
	var/datum/Reward/Experience/exp_reward = new()
	exp_reward.amount = 6900
	createmetalshardquest.AddReward(exp_reward)
	var/datum/Reward/Zenni/zenni_reward = new()
	zenni_reward.amount = 33
	createmetalshardquest.AddReward(zenni_reward)
	return createmetalshardquest
/proc/CreateAncientBeastQuest()
	var/datum/Quest/createancientbeastquest = new()
	createancientbeastquest.id = "AncientBeastQuest"
	createancientbeastquest.name = "<font size=3><b>ANCIENT CREATURES"
	createancientbeastquest.icon = 'Scientist.png'
	createancientbeastquest.description = "'Found : Beast Ear'"
	createancientbeastquest.questIcon = 'BeastEar.png'
	createancientbeastquest.objective_text = "Collect 25 Beast Ears"
	createancientbeastquest.completed_text = "Quest Complete."
	createancientbeastquest.questProb = 80
	var/datum/QuestObjective/KillObjective/kill_objective = new()
	kill_objective.target_count = 25
	kill_objective.target_type = "Ancient Beast"
	createancientbeastquest.AddObjective(kill_objective)
	var/datum/Reward/Experience/exp_reward = new()
	exp_reward.amount = 9500
	createancientbeastquest.AddReward(exp_reward)
	var/datum/Reward/Zenni/zenni_reward = new()
	zenni_reward.amount = 38
	createancientbeastquest.AddReward(zenni_reward)
	return createancientbeastquest
/proc/CreateSaiyanGenocideQuest()
	var/datum/Quest/createsaiyangenocidequest = new()
	createsaiyangenocidequest.id = "SaiyanGenocideQuest"
	createsaiyangenocidequest.name = "<font size=3><b>SAIYAN GENOCIDE"
	createsaiyangenocidequest.icon = 'KingKold.png'
	createsaiyangenocidequest.description = "'Found : Saiyan Tail'"
	createsaiyangenocidequest.questIcon = 'SaiyanTail.png'
	createsaiyangenocidequest.objective_text = "Collect 30 Saiyan Tails"
	createsaiyangenocidequest.completed_text = "Quest Complete."
	createsaiyangenocidequest.questProb = 90
	var/datum/QuestObjective/KillObjective/kill_objective = new()
	kill_objective.target_count = 25
	kill_objective.target_type = "Saiyan"
	createsaiyangenocidequest.AddObjective(kill_objective)
	var/datum/Reward/Experience/exp_reward = new()
	exp_reward.amount = 11200
	createsaiyangenocidequest.AddReward(exp_reward)
	var/datum/Reward/Zenni/zenni_reward = new()
	zenni_reward.amount = 44
	createsaiyangenocidequest.AddReward(zenni_reward)
	return createsaiyangenocidequest
/proc/CreateLeaderAssasinationQuest()
	var/datum/Quest/createleaderassasinationquest = new()
	createleaderassasinationquest.id = "LeaderAssasinationQuest"
	createleaderassasinationquest.name = "<font size=2><b>LEADER ASSASINATION"
	createleaderassasinationquest.icon = 'Coolerp.png'
	createleaderassasinationquest.description = "'Defeated : Saiyan Leader'"
	createleaderassasinationquest.questIcon = 'SaiyanLeaderArmor.png'
	createleaderassasinationquest.objective_text = "Defeat Saiyan Leader"
	createleaderassasinationquest.completed_text = "Quest Complete."
	createleaderassasinationquest.questProb = 100
	var/datum/QuestObjective/KillObjective/kill_objective = new()
	kill_objective.target_count = 1
	kill_objective.target_type = "Bardock"
	createleaderassasinationquest.AddObjective(kill_objective)
	var/datum/Reward/Experience/exp_reward = new()
	exp_reward.amount = 14200
	createleaderassasinationquest.AddReward(exp_reward)
	var/datum/Reward/Zenni/zenni_reward = new()
	zenni_reward.amount = 46
	createleaderassasinationquest.AddReward(zenni_reward)
	return createleaderassasinationquest
/proc/CreatePowerShardsQuest()
	var/datum/Quest/createpowershardsquest = new()
	createpowershardsquest.id = "PowerShardsQuest"
	createpowershardsquest.name = "<font size=3><b>EVIL NAMEKIANS"
	createpowershardsquest.icon = 'SpaceMan.png'
	createpowershardsquest.description = "'Found : Power Shard'"
	createpowershardsquest.questIcon = 'PowerShard.png'
	createpowershardsquest.objective_text = "Collect 30 Power Shards"
	createpowershardsquest.completed_text = "Quest Complete."
	createpowershardsquest.questProb = 88
	var/datum/QuestObjective/KillObjective/kill_objective = new()
	kill_objective.target_count = 30
	kill_objective.target_type = "Evil Namek"
	createpowershardsquest.AddObjective(kill_objective)
	var/datum/Reward/Experience/exp_reward = new()
	exp_reward.amount = 16900
	createpowershardsquest.AddReward(exp_reward)
	var/datum/Reward/Zenni/zenni_reward = new()
	zenni_reward.amount = 50
	createpowershardsquest.AddReward(zenni_reward)
	return createpowershardsquest
/proc/CreateFrizeaHenchmenQuest()
	var/datum/Quest/createfrizeahenchmenquest = new()
	createfrizeahenchmenquest.id = "FrizeaHenchmenQuest"
	createfrizeahenchmenquest.name = "<font size=3><b>FRIEZA HENCHMEN"
	createfrizeahenchmenquest.icon = 'Dende.png'
	createfrizeahenchmenquest.description = "'Defeated : Henchman'"
	createfrizeahenchmenquest.questIcon = 'Hencman.png'
	createfrizeahenchmenquest.objective_text = "Defeat 30 Henchmen"
	createfrizeahenchmenquest.completed_text = "Quest Complete."
	createfrizeahenchmenquest.questProb = 100
	var/datum/QuestObjective/KillObjective/kill_objective = new()
	kill_objective.target_count = 30
	kill_objective.target_type = "Henchman"
	createfrizeahenchmenquest.AddObjective(kill_objective)
	var/datum/Reward/Experience/exp_reward = new()
	exp_reward.amount = 29800
	createfrizeahenchmenquest.AddReward(exp_reward)
	var/datum/Reward/Zenni/zenni_reward = new()
	zenni_reward.amount = 55
	createfrizeahenchmenquest.AddReward(zenni_reward)
	return createfrizeahenchmenquest
/proc/CreateGinyuForceQuest()
	var/datum/Quest/createginyuforcequest = new()
	createginyuforcequest.id = "GinyuForceQuest"
	createginyuforcequest.name = "<font size=3><b>GINYU FORCE"
	createginyuforcequest.icon = 'Nail.png'
	createginyuforcequest.description = "'Defeated : Guldo'"
	createginyuforcequest.questIcon = 'Guldo.png'
	createginyuforcequest.objective_text = "Defeat Guldo"
	createginyuforcequest.completed_text = "Quest Complete."
	createginyuforcequest.questProb = 100
	var/datum/QuestObjective/KillObjective/kill_objective = new()
	kill_objective.target_count = 1
	kill_objective.target_type = "Guldo"
	createginyuforcequest.AddObjective(kill_objective)
	var/datum/Reward/Experience/exp_reward = new()
	exp_reward.amount = 37500
	createginyuforcequest.AddReward(exp_reward)
	var/datum/Reward/Zenni/zenni_reward = new()
	zenni_reward.amount = 60
	createginyuforcequest.AddReward(zenni_reward)
	return createginyuforcequest
/proc/CreateFriezaWrathQuest()
	var/datum/Quest/createfriezawrathquest = new()
	createfriezawrathquest.id = "FriezaWrathQuest"
	createfriezawrathquest.name = "<font size=3><b>FRIEZA WRATH"
	createfriezawrathquest.icon = 'Moori.png'
	createfriezawrathquest.description = "'Defeated : Frieza'"
	createfriezawrathquest.questIcon = 'Frieza.png'
	createfriezawrathquest.objective_text = "Defeat Frieza"
	createfriezawrathquest.completed_text = "Quest Complete."
	createfriezawrathquest.questProb = 100
	var/datum/QuestObjective/KillObjective/kill_objective = new()
	kill_objective.target_count = 1
	kill_objective.target_type = "Frizea"
	createfriezawrathquest.AddObjective(kill_objective)
	var/datum/Reward/Experience/exp_reward = new()
	exp_reward.amount = 45800
	createfriezawrathquest.AddReward(exp_reward)
	var/datum/Reward/Zenni/zenni_reward = new()
	zenni_reward.amount = 60
	createfriezawrathquest.AddReward(zenni_reward)
	return createfriezawrathquest
/proc/CreateDeadZoneInvasionQuest()
	var/datum/Quest/createdeadzoneinvasionquest = new()
	createdeadzoneinvasionquest.id = "DeadZoneInvasionQuest"
	createdeadzoneinvasionquest.name = "<font size=3><b>DEAD ZONE INVASION"
	createdeadzoneinvasionquest.icon = 'Piccolo.png'
	createdeadzoneinvasionquest.description = "'Defeated : Garlic Jr.'"
	createdeadzoneinvasionquest.questIcon = 'GarlicJunior.png'
	createdeadzoneinvasionquest.objective_text = "Defeat Garlic Jr."
	createdeadzoneinvasionquest.completed_text = "Quest Complete."
	createdeadzoneinvasionquest.questProb = 100
	var/datum/QuestObjective/KillObjective/kill_objective = new()
	kill_objective.target_count = 1
	kill_objective.target_type = "Garlic Jr."
	createdeadzoneinvasionquest.AddObjective(kill_objective)
	var/datum/Reward/Experience/exp_reward = new()
	exp_reward.amount = 57400
	createdeadzoneinvasionquest.AddReward(exp_reward)
	var/datum/Reward/Zenni/zenni_reward = new()
	zenni_reward.amount = 63
	createdeadzoneinvasionquest.AddReward(zenni_reward)
	return createdeadzoneinvasionquest
/proc/CreateGinyuRecruitsQuest()
	var/datum/Quest/createginyurecruitsquest = new()
	createginyurecruitsquest.id = "GinyuRecruitsQuest"
	createginyurecruitsquest.name = "<font size=3><b>GINYU RECRUITS"
	createginyurecruitsquest.icon = 'SpaceMan.png'
	createginyurecruitsquest.description = "'Defeated : Ginyu Recruit'"
	createginyurecruitsquest.questIcon = 'Recruit.png'
	createginyurecruitsquest.objective_text = "Defeat 35 Ginyu Rrecruits"
	createginyurecruitsquest.completed_text = "Quest Complete."
	createginyurecruitsquest.questProb = 100
	var/datum/QuestObjective/KillObjective/kill_objective = new()
	kill_objective.target_count = 35
	kill_objective.target_type = "Ginyu Recruit"
	createginyurecruitsquest.AddObjective(kill_objective)
	var/datum/Reward/Experience/exp_reward = new()
	exp_reward.amount = 67000
	createginyurecruitsquest.AddReward(exp_reward)
	var/datum/Reward/Zenni/zenni_reward = new()
	zenni_reward.amount = 68
	createginyurecruitsquest.AddReward(zenni_reward)
	return createginyurecruitsquest
/proc/CreateSpaceFearQuest()
	var/datum/Quest/createspacefearquest = new()
	createspacefearquest.id = "SpaceFearQuest"
	createspacefearquest.name = "<font size=3><b>SPACE FEAR"
	createspacefearquest.icon = 'SpaceMan.png'
	createspacefearquest.description = "'Defeated : Changling'"
	createspacefearquest.questIcon = 'Changling.png'
	createspacefearquest.objective_text = "Defeat 35 Changling"
	createspacefearquest.completed_text = "Quest Complete."
	createspacefearquest.questProb = 100
	var/datum/QuestObjective/KillObjective/kill_objective = new()
	kill_objective.target_count = 35
	kill_objective.target_type = "Changling"
	createspacefearquest.AddObjective(kill_objective)
	var/datum/Reward/Experience/exp_reward = new()
	exp_reward.amount = 75000
	createspacefearquest.AddReward(exp_reward)
	var/datum/Reward/Zenni/zenni_reward = new()
	zenni_reward.amount = 72
	createspacefearquest.AddReward(zenni_reward)
	return createspacefearquest
/proc/CreateTyrantCoolerQuest()
	var/datum/Quest/createtyrantcoolerquest = new()
	createtyrantcoolerquest.id = "TyrantCoolerQuest"
	createtyrantcoolerquest.name = "<font size=3><b>TYRANT COOLER"
	createtyrantcoolerquest.icon = 'SpaceMan.png'
	createtyrantcoolerquest.description = "'Defeated : COOLER'"
	createtyrantcoolerquest.questIcon = 'Cooler.png'
	createtyrantcoolerquest.objective_text = "Defeat Cooler"
	createtyrantcoolerquest.completed_text = "Quest Complete."
	createtyrantcoolerquest.questProb = 100
	var/datum/QuestObjective/KillObjective/kill_objective = new()
	kill_objective.target_count = 1
	kill_objective.target_type = "Cooler"
	createtyrantcoolerquest.AddObjective(kill_objective)
	var/datum/Reward/Experience/exp_reward = new()
	exp_reward.amount = 80000
	createtyrantcoolerquest.AddReward(exp_reward)
	var/datum/Reward/Zenni/zenni_reward = new()
	zenni_reward.amount = 74
	createtyrantcoolerquest.AddReward(zenni_reward)
	return createtyrantcoolerquest
/proc/CreateFearFromTheFutureQuest()
	var/datum/Quest/createfearfromthefuturequest = new()
	createfearfromthefuturequest.id = "FearFromTheFutureQuest"
	createfearfromthefuturequest.name = "<font size=3><b>FEAR FROM THE FUTURE"
	createfearfromthefuturequest.icon = 'Trunks.png'
	createfearfromthefuturequest.description = "'Defeated : Android 16'"
	createfearfromthefuturequest.questIcon = 'Android16.png'
	createfearfromthefuturequest.objective_text = "Defeat Android 16"
	createfearfromthefuturequest.completed_text = "Quest Complete."
	createfearfromthefuturequest.questProb = 100
	var/datum/QuestObjective/KillObjective/kill_objective = new()
	kill_objective.target_count = 1
	kill_objective.target_type = "Android 16"
	createfearfromthefuturequest.AddObjective(kill_objective)
	var/datum/Reward/Experience/exp_reward = new()
	exp_reward.amount = 88000
	createfearfromthefuturequest.AddReward(exp_reward)
	var/datum/Reward/Zenni/zenni_reward = new()
	zenni_reward.amount = 79
	createfearfromthefuturequest.AddReward(zenni_reward)
	return createfearfromthefuturequest
/proc/CreateBiologicalWeaponQuest()
	var/datum/Quest/createfearfromthefuturequest = new()
	createfearfromthefuturequest.id = "BiologicalWeaponQuest"
	createfearfromthefuturequest.name = "<font size=3><b>BIOLOGICAL WEAPON"
	createfearfromthefuturequest.icon = 'Tien.png'
	createfearfromthefuturequest.description = "'Defeated : Cell'"
	createfearfromthefuturequest.questIcon = 'Cell.png'
	createfearfromthefuturequest.objective_text = "Defeat Cell"
	createfearfromthefuturequest.completed_text = "Quest Complete."
	createfearfromthefuturequest.questProb = 100
	var/datum/QuestObjective/KillObjective/kill_objective = new()
	kill_objective.target_count = 1
	kill_objective.target_type = "Cell"
	createfearfromthefuturequest.AddObjective(kill_objective)
	var/datum/Reward/Experience/exp_reward = new()
	exp_reward.amount = 96000
	createfearfromthefuturequest.AddReward(exp_reward)
	var/datum/Reward/Zenni/zenni_reward = new()
	zenni_reward.amount = 80
	createfearfromthefuturequest.AddReward(zenni_reward)
	return createfearfromthefuturequest
/proc/CreateColdEvilQuest()
	var/datum/Quest/createcoldevilquest = new()
	createcoldevilquest.id = "ColdEvilQuest"
	createcoldevilquest.name = "<font size=3><b>COLD EVIL"
	createcoldevilquest.icon = 'Eskimo1.png'
	createcoldevilquest.description = "'Defeated : Ice Elemental'"
	createcoldevilquest.questIcon = 'IceElemental.png'
	createcoldevilquest.objective_text = "Defeat 35 Ice Elementals"
	createcoldevilquest.completed_text = "Quest Complete."
	createcoldevilquest.questProb = 45
	var/datum/QuestObjective/KillObjective/kill_objective = new()
	kill_objective.target_count = 35
	kill_objective.target_type = "Ice Elemental"
	createcoldevilquest.AddObjective(kill_objective)
	var/datum/Reward/Experience/exp_reward = new()
	exp_reward.amount = 110000
	createcoldevilquest.AddReward(exp_reward)
	var/datum/Reward/Zenni/zenni_reward = new()
	zenni_reward.amount = 83
	createcoldevilquest.AddReward(zenni_reward)
	return createcoldevilquest
/proc/CreateIceTerrorQuest()
	var/datum/Quest/createiceterrorquest = new()
	createiceterrorquest.id = "IceTerrorQuest"
	createiceterrorquest.name = "<font size=3><b>ICE TERROR"
	createiceterrorquest.icon = 'Eskimo3.png'
	createiceterrorquest.description = "'Defeated : Ice Demon'"
	createiceterrorquest.questIcon = 'IceDemon.png'
	createiceterrorquest.objective_text = "Defeat 40 Ice Demons"
	createiceterrorquest.completed_text = "Quest Complete."
	createiceterrorquest.questProb = 45
	var/datum/QuestObjective/KillObjective/kill_objective = new()
	kill_objective.target_count = 40
	kill_objective.target_type = "Ice Demon"
	createiceterrorquest.AddObjective(kill_objective)
	var/datum/Reward/Experience/exp_reward = new()
	exp_reward.amount = 120000
	createiceterrorquest.AddReward(exp_reward)
	var/datum/Reward/Zenni/zenni_reward = new()
	zenni_reward.amount = 86
	createiceterrorquest.AddReward(zenni_reward)
	return createiceterrorquest
/proc/CreateFrozenOverlordsQuest()
	var/datum/Quest/createfrozenoverlordsquest = new()
	createfrozenoverlordsquest.id = "FrozenOverlordsQuest"
	createfrozenoverlordsquest.name = "<font size=3><b>FROZEN OVERLORDS"
	createfrozenoverlordsquest.icon = 'Eskimo2.png'
	createfrozenoverlordsquest.description = "'Defeated : Frozen Elemental'"
	createfrozenoverlordsquest.questIcon = 'FrozenElemental.png'
	createfrozenoverlordsquest.objective_text = "Defeat Frozen Elemental"
	createfrozenoverlordsquest.completed_text = "Quest Complete."
	createfrozenoverlordsquest.questProb = 100
	var/datum/QuestObjective/KillObjective/kill_objective = new()
	kill_objective.target_count = 1
	kill_objective.target_type = "Frozen Elemental"
	createfrozenoverlordsquest.AddObjective(kill_objective)
	var/datum/Reward/Experience/exp_reward = new()
	exp_reward.amount = 135000
	createfrozenoverlordsquest.AddReward(exp_reward)
	var/datum/Reward/Zenni/zenni_reward = new()
	zenni_reward.amount = 90
	createfrozenoverlordsquest.AddReward(zenni_reward)
	return createfrozenoverlordsquest
/proc/CreateGreatWizzardQuest()
	var/datum/Quest/creategreatwizzardquest = new()
	creategreatwizzardquest.id = "GreatWizzardQuest"
	creategreatwizzardquest.name = "<font size=3><b>GREAT WIZZARD"
	creategreatwizzardquest.icon = 'Vegeta.png'
	creategreatwizzardquest.description = "'Defeated : Babidi'"
	creategreatwizzardquest.questIcon = 'Babidi.png'
	creategreatwizzardquest.objective_text = "Defeat Babidi"
	creategreatwizzardquest.completed_text = "Quest Complete."
	creategreatwizzardquest.questProb = 100
	var/datum/QuestObjective/KillObjective/kill_objective = new()
	kill_objective.target_count = 1
	kill_objective.target_type = "Babidi"
	creategreatwizzardquest.AddObjective(kill_objective)
	var/datum/Reward/Experience/exp_reward = new()
	exp_reward.amount = 155000
	creategreatwizzardquest.AddReward(exp_reward)
	var/datum/Reward/Zenni/zenni_reward = new()
	zenni_reward.amount = 95
	creategreatwizzardquest.AddReward(zenni_reward)
	return creategreatwizzardquest
/proc/CreateMajinFollowersQuest()
	var/datum/Quest/createmajinfollowersquest = new()
	createmajinfollowersquest.id = "MajinFollowersQuest"
	createmajinfollowersquest.name = "<font size=3><b>MAJIN FALLOWERS"
	createmajinfollowersquest.icon = 'Kaioshin.png'
	createmajinfollowersquest.description = "'Defeated : Majin'"
	createmajinfollowersquest.questIcon = 'Majin.png'
	createmajinfollowersquest.objective_text = "Defeat 40 Majin"
	createmajinfollowersquest.completed_text = "Quest Complete."
	createmajinfollowersquest.questProb = 100
	var/datum/QuestObjective/KillObjective/kill_objective = new()
	kill_objective.target_count = 40
	kill_objective.target_type = "Majin"
	createmajinfollowersquest.AddObjective(kill_objective)
	var/datum/Reward/Experience/exp_reward = new()
	exp_reward.amount = 200000
	createmajinfollowersquest.AddReward(exp_reward)
	var/datum/Reward/Zenni/zenni_reward = new()
	zenni_reward.amount = 100
	createmajinfollowersquest.AddReward(zenni_reward)
	return createmajinfollowersquest
/proc/CreatePowerCoreQuest()
	var/datum/Quest/createpowercorequest = new()
	createpowercorequest.id = "MajinFollowersQuest"
	createpowercorequest.name = "<font size=3><b>POWER CORES"
	createpowercorequest.icon = 'Scientist.png'
	createpowercorequest.description = "'Collected : Power Core'"
	createpowercorequest.questIcon = 'PowerCore.png'
	createpowercorequest.objective_text = "Collect 45 Power Cores"
	createpowercorequest.completed_text = "Quest Complete."
	createpowercorequest.questProb = 55
	var/datum/QuestObjective/KillObjective/kill_objective = new()
	kill_objective.target_count = 45
	kill_objective.target_type = "M2 Patroller"
	createpowercorequest.AddObjective(kill_objective)
	var/datum/Reward/Experience/exp_reward = new()
	exp_reward.amount = 250000
	createpowercorequest.AddReward(exp_reward)
	var/datum/Reward/Zenni/zenni_reward = new()
	zenni_reward.amount = 105
	createpowercorequest.AddReward(zenni_reward)
	return createpowercorequest
/proc/CreateLostDishQuest()
	var/datum/Quest/createlostdishquest = new()
	createlostdishquest.id = "LostDishQuest"
	createlostdishquest.name = "<font size=3><b>LOST DISH"
	createlostdishquest.icon = 'Scientist.png'
	createlostdishquest.description = "'Collected : Lost Antenna'"
	createlostdishquest.questIcon = 'Dish.png'
	createlostdishquest.objective_text = "Find Lost Antenna"
	createlostdishquest.completed_text = "Quest Complete."
	createlostdishquest.questProb = 15
	var/datum/QuestObjective/KillObjective/kill_objective = new()
	kill_objective.target_count = 1
	kill_objective.target_type = "M2 Guard"
	createlostdishquest.AddObjective(kill_objective)
	var/datum/Reward/Experience/exp_reward = new()
	exp_reward.amount = 280000
	createlostdishquest.AddReward(exp_reward)
	var/datum/Reward/Zenni/zenni_reward = new()
	zenni_reward.amount = 110
	createlostdishquest.AddReward(zenni_reward)
	return createlostdishquest
/proc/CreateCyberneticSaibamenQuest()
	var/datum/Quest/createcyberneticsaibamenquest = new()
	createcyberneticsaibamenquest.id = "CyberneticSaibamenQuest"
	createcyberneticsaibamenquest.name = "<font size=3><b>CYBERNETIC SAIBAMEN"
	createcyberneticsaibamenquest.icon = 'Scientist.png'
	createcyberneticsaibamenquest.description = "'Found : Metal Scrap'"
	createcyberneticsaibamenquest.questIcon = 'MetalicScrap.png'
	createcyberneticsaibamenquest.objective_text = "Collect 45 Metal Scraps"
	createcyberneticsaibamenquest.completed_text = "Quest Complete."
	createcyberneticsaibamenquest.questProb = 55
	var/datum/QuestObjective/KillObjective/kill_objective = new()
	kill_objective.target_count = 45
	kill_objective.target_type = "Cybernetic Saibaman"
	createcyberneticsaibamenquest.AddObjective(kill_objective)
	var/datum/Reward/Experience/exp_reward = new()
	exp_reward.amount = 300000
	createcyberneticsaibamenquest.AddReward(exp_reward)
	var/datum/Reward/Zenni/zenni_reward = new()
	zenni_reward.amount = 113
	createcyberneticsaibamenquest.AddReward(zenni_reward)
	return createcyberneticsaibamenquest
/proc/CreateFactoryRepairQuest()
	var/datum/Quest/createfactoryrepairquest = new()
	createfactoryrepairquest.id = "FactoryRepairQuest"
	createfactoryrepairquest.name = "<font size=3><b>FACTORY REPAIR"
	createfactoryrepairquest.icon = 'Scientist.png'
	createfactoryrepairquest.description = "'Found : Factory Part'"
	createfactoryrepairquest.questIcon = 'FactoryPart.png'
	createfactoryrepairquest.objective_text = "Collect 50 Factory Parts"
	createfactoryrepairquest.completed_text = "Quest Complete."
	createfactoryrepairquest.questProb = 66
	var/datum/QuestObjective/KillObjective/kill_objective = new()
	kill_objective.target_count = 50
	kill_objective.target_type = "M2 Warrior"
	createfactoryrepairquest.AddObjective(kill_objective)
	var/datum/Reward/Experience/exp_reward = new()
	exp_reward.amount = 340000
	createfactoryrepairquest.AddReward(exp_reward)
	var/datum/Reward/Zenni/zenni_reward = new()
	zenni_reward.amount = 115
	createfactoryrepairquest.AddReward(zenni_reward)
	return createfactoryrepairquest
/proc/CreateFlowerOfHopeQuest()
	var/datum/Quest/createflowerofhopequest = new()
	createflowerofhopequest.id = "FlowerOfHopeQuest"
	createflowerofhopequest.name = "<font size=3><b>FLOWER OF HOPE"
	createflowerofhopequest.icon = 'Scientist.png'
	createflowerofhopequest.description = "'Found : Plant Sample'"
	createflowerofhopequest.questIcon = 'Plant.png'
	createflowerofhopequest.objective_text = "Collect 45 Plant Samples"
	createflowerofhopequest.completed_text = "Quest Complete."
	createflowerofhopequest.questProb = 35
	var/datum/QuestObjective/KillObjective/kill_objective = new()
	kill_objective.target_count = 45
	kill_objective.target_type = "Factory Patroller"
	createflowerofhopequest.AddObjective(kill_objective)
	var/datum/Reward/Experience/exp_reward = new()
	exp_reward.amount = 390000
	createflowerofhopequest.AddReward(exp_reward)
	var/datum/Reward/Zenni/zenni_reward = new()
	zenni_reward.amount = 120
	createflowerofhopequest.AddReward(zenni_reward)
	return createflowerofhopequest
/proc/CreateMetalFriendQuest()
	var/datum/Quest/createmetalfriendquest = new()
	createmetalfriendquest.id = "MetalFriendQuest"
	createmetalfriendquest.name = "<font size=3><b>METAL FRIEND"
	createmetalfriendquest.icon = 'Scientist.png'
	createmetalfriendquest.description = "'Found : Metalisizer Ray'"
	createmetalfriendquest.questIcon = 'Metalisizer.png'
	createmetalfriendquest.objective_text = "Find Metalisizer Ray"
	createmetalfriendquest.completed_text = "Quest Complete."
	createmetalfriendquest.questProb = 45
	var/datum/QuestObjective/KillObjective/kill_objective = new()
	kill_objective.target_count = 1
	kill_objective.target_type = "Factory Elite"
	createmetalfriendquest.AddObjective(kill_objective)
	var/datum/Reward/Experience/exp_reward = new()
	exp_reward.amount = 445000
	createmetalfriendquest.AddReward(exp_reward)
	var/datum/Reward/Zenni/zenni_reward = new()
	zenni_reward.amount = 130
	createmetalfriendquest.AddReward(zenni_reward)
	return createmetalfriendquest
/proc/CreateMetalicRulerQuest()
	var/datum/Quest/createmetalicrulerquest = new()
	createmetalicrulerquest.id = "MetalFriendQuest"
	createmetalicrulerquest.name = "<font size=3><b>METALIC RULER"
	createmetalicrulerquest.icon = 'Scientist.png'
	createmetalicrulerquest.description = "'Defeated : General Rilldo'"
	createmetalicrulerquest.questIcon = 'GeneralRilldo.png'
	createmetalicrulerquest.objective_text = "Defeat General Rilldo"
	createmetalicrulerquest.completed_text = "Quest Complete."
	createmetalicrulerquest.questProb = 100
	var/datum/QuestObjective/KillObjective/kill_objective = new()
	kill_objective.target_count = 1
	kill_objective.target_type = "General Rilldo"
	createmetalicrulerquest.AddObjective(kill_objective)
	var/datum/Reward/Experience/exp_reward = new()
	exp_reward.amount = 510000
	createmetalicrulerquest.AddReward(exp_reward)
	var/datum/Reward/Zenni/zenni_reward = new()
	zenni_reward.amount = 130
	createmetalicrulerquest.AddReward(zenni_reward)
	return createmetalicrulerquest
/proc/CreateMysteriousSporesQuest()
	var/datum/Quest/createmysterioussporesquest = new()
	createmysterioussporesquest.id = "MysteriousSporesQuest"
	createmysterioussporesquest.name = "<font size=3><b>MYSTERIOUS SPORES"
	createmysterioussporesquest.icon = 'Scientist.png'
	createmysterioussporesquest.description = "'Collected : Mysterious Spore'"
	createmysterioussporesquest.questIcon = 'BebiSpores.png'
	createmysterioussporesquest.objective_text = "Collect 40 Mysterious Spores"
	createmysterioussporesquest.completed_text = "Quest Complete."
	createmysterioussporesquest.questProb = 40
	var/datum/QuestObjective/KillObjective/kill_objective = new()
	kill_objective.target_count = 40
	kill_objective.target_type = "Bebi Earthling"
	createmysterioussporesquest.AddObjective(kill_objective)
	var/datum/Reward/Experience/exp_reward = new()
	exp_reward.amount = 560000
	createmysterioussporesquest.AddReward(exp_reward)
	var/datum/Reward/Zenni/zenni_reward = new()
	zenni_reward.amount = 140
	createmysterioussporesquest.AddReward(zenni_reward)
	return createmysterioussporesquest
/proc/CreateStolenFoodQuest()
	var/datum/Quest/createstolenfoodquest = new()
	createstolenfoodquest.id = "StolenFoodQuest"
	createstolenfoodquest.name = "<font size=3><b>STOLEN FOOD"
	createstolenfoodquest.icon = 'Scientist.png'
	createstolenfoodquest.description = "'Collected : Stolen Food'"
	createstolenfoodquest.questIcon = 'FoodRation.png'
	createstolenfoodquest.objective_text = "Collect 50 Stolen Food"
	createstolenfoodquest.completed_text = "Quest Complete."
	createstolenfoodquest.questProb = 60
	var/datum/QuestObjective/KillObjective/kill_objective = new()
	kill_objective.target_count = 50
	kill_objective.target_type = "Bebi Earthling"
	createstolenfoodquest.AddObjective(kill_objective)
	var/datum/Reward/Experience/exp_reward = new()
	exp_reward.amount = 600000
	createstolenfoodquest.AddReward(exp_reward)
	var/datum/Reward/Zenni/zenni_reward = new()
	zenni_reward.amount = 150
	createstolenfoodquest.AddReward(zenni_reward)
	return createstolenfoodquest
/proc/CreateScaleArmorQuest()
	var/datum/Quest/createscalearmorquest = new()
	createscalearmorquest.id = "ScaleArmorQuest"
	createscalearmorquest.name = "<font size=3><b>SCALE ARMOR"
	createscalearmorquest.icon = 'Scientist.png'
	createscalearmorquest.description = "'Collected : Saibaman Scale'"
	createscalearmorquest.questIcon = 'EliteSaibamanScale.png'
	createscalearmorquest.objective_text = "Collect 50 Saibamen Scales"
	createscalearmorquest.completed_text = "Quest Complete."
	createscalearmorquest.questProb = 40
	var/datum/QuestObjective/KillObjective/kill_objective = new()
	kill_objective.target_count = 50
	kill_objective.target_type = "Elite Saibaman"
	createscalearmorquest.AddObjective(kill_objective)
	var/datum/Reward/Experience/exp_reward = new()
	exp_reward.amount = 620000
	createscalearmorquest.AddReward(exp_reward)
	var/datum/Reward/Zenni/zenni_reward = new()
	zenni_reward.amount = 160
	createscalearmorquest.AddReward(zenni_reward)
	return createscalearmorquest
/proc/CreateVolcanicEmberQuest()
	var/datum/Quest/createvolcanicemberquest = new()
	createvolcanicemberquest.id = "VolcanicEmberQuest"
	createvolcanicemberquest.name = "<font size=3><b>VOLCANIC EMBER"
	createvolcanicemberquest.icon = 'Ember.png'
	createvolcanicemberquest.description = "'Collected : Ember'"
	createvolcanicemberquest.questIcon = 'EliteSaibamanScale.png'
	createvolcanicemberquest.objective_text = "Collect 65 Ember"
	createvolcanicemberquest.completed_text = "Quest Complete."
	createvolcanicemberquest.questProb = 40
	var/datum/QuestObjective/KillObjective/kill_objective = new()
	kill_objective.target_count = 65
	kill_objective.target_type = "Fire Elemental"
	createvolcanicemberquest.AddObjective(kill_objective)
	var/datum/Reward/Experience/exp_reward = new()
	exp_reward.amount = 700000
	createvolcanicemberquest.AddReward(exp_reward)
	var/datum/Reward/Zenni/zenni_reward = new()
	zenni_reward.amount = 170
	createvolcanicemberquest.AddReward(zenni_reward)
	return createvolcanicemberquest
/proc/CreateDemonicCoreQuest()
	var/datum/Quest/createdemoniccorequest = new()
	createdemoniccorequest.id = "DemonicCoreQuest"
	createdemoniccorequest.name = "<font size=3><b>DEMONIC CORE"
	createdemoniccorequest.icon = 'DemonCore.png'
	createdemoniccorequest.description = "'Collected : Demon Core'"
	createdemoniccorequest.questIcon = 'EliteSaibamanScale.png'
	createdemoniccorequest.objective_text = "Collect 70 Demon Core"
	createdemoniccorequest.completed_text = "Quest Complete."
	createdemoniccorequest.questProb = 45
	var/datum/QuestObjective/KillObjective/kill_objective = new()
	kill_objective.target_count = 70
	kill_objective.target_type = "Fire Demon"
	createdemoniccorequest.AddObjective(kill_objective)
	var/datum/Reward/Experience/exp_reward = new()
	exp_reward.amount = 750000
	createdemoniccorequest.AddReward(exp_reward)
	var/datum/Reward/Zenni/zenni_reward = new()
	zenni_reward.amount = 180
	createdemoniccorequest.AddReward(zenni_reward)
	return createdemoniccorequest
/proc/get_direction_to_coords(player as mob, target as turf)
	if(!target || player:z != target:z)
		return "another level"
	var/dx = target:x - player:x
	var/dy = target:y - player:y
	if(dx > 0 && dy > 0)
		return "northeast"
	if(dx < 0 && dy > 0)
		return "northwest"
	if(dx > 0 && dy < 0)
		return "southeast"
	if(dx < 0 && dy < 0)
		return "southwest"
	if(dx > 0)
		return "east"
	if(dx < 0)
		return "west"
	if(dy > 0)
		return "north"
	if(dy < 0)
		return "south"
	return "here"
/proc/CheckQuestProgressForKill(mob/Player/p as mob, mob/monster as mob)
	for(var/quest_id in p.quests)
		var/datum/Quest/Q = p.quests[quest_id]
		if(Q.quest_state == "InProgress")
			var/datum/QuestObjective/KillObjective/objective = locate() in Q.objectives
			if(objective && objective.target_type == monster.myName)
				if(objective.current_count >= objective.target_count)
					return
				if(objective.target_type == "Rabbit")
					return
				var/ginyu_order = list(list("Guldo", 'Guldo.png'), list("Recoome", 'Recoome.png'), list("Burter", 'Burter.png'), list("Jeice", 'Jeice.png'), list("Captain Ginyu", 'CaptainGinyu.png'))
				for(var/i = 1 to ginyu_order:len)
					var/entry = ginyu_order[i]
					var/name = entry[1]
					if(objective.target_type == name)
						if(i < ginyu_order:len)
							var/next_entry = ginyu_order[i + 1]
							objective.target_type = next_entry[1]
							Q.questIcon = next_entry[2]
							Q.description = "<font color=yellow>'Defeated : [next_entry[1]]'</font color>"
							Q.objective_text = "Defeat [next_entry[1]]"
							var/visible = winget(p, "questBookChild", "is-visible")
							if(visible == "true")
								p.UpdateQuestBrowser()
							return
						break
				var/android_order = list(list("Android 16", 'Android16.png'), list("Android 17", 'Android17.png'), list("Android 18", 'Android18.png'), list("Android 19", 'Android19.png'))
				for(var/i = 1 to android_order:len)
					var/entry = android_order[i]
					var/name = entry[1]
					if(objective.target_type == name)
						if(i < android_order:len)
							var/next_entry = android_order[i + 1]
							objective.target_type = next_entry[1]
							Q.questIcon = next_entry[2]
							Q.description = "<font color=yellow>'Defeated : [next_entry[1]]'</font color>"
							Q.objective_text = "Defeat [next_entry[1]]"
							var/visible = winget(p, "questBookChild", "is-visible")
							if(visible == "true")
								p.UpdateQuestBrowser()
							return
						break
				var/ice_chain = list(list("Ice Elemental", 'IceElemental.png'), list("Ice Demon", 'IceDemon.png'))
				for(var/i = 1 to ice_chain:len)
					var/entry = ice_chain[i]
					var/name = entry[1]
					if(objective.target_type == name)
						if(i < ice_chain:len)
							var/next_entry = ice_chain[i + 1]
							objective.target_type = next_entry[1]
							Q.questIcon = next_entry[2]
							Q.description = "<font color=cyan>'Defeated : [next_entry[1]]'</font color>"
							Q.objective_text = "Defeat [next_entry[1]]"
							var/visible = winget(p, "questBookChild", "is-visible")
							if(visible == "true")
								p.UpdateQuestBrowser()
							return
						break
				if(prob(Q.questProb))
					objective.current_count++
					var/clean_text = html_encode(Q.description)
					clean_text = StripHTML(clean_text)
					show_damage(p, "[clean_text]", "#b84c2e", "Verdana", 2, 256, -95, 60, 15, 5, p.client, 1, 0)
					p.AddGameLog("You [Q.description]!", "green")
					Q.CheckProgress(p)
					var/visible = winget(p, "questBookChild", "is-visible")
					if(visible == "true")
						p.UpdateQuestBrowserProgress(Q.id, objective.current_count, objective.target_count)
/proc/StripHTML(text)
	if(!text)
		return ""
	text = replacetext(text, regex("<\[^>\]*>", "g"), "")
	return text
/proc/CheckForOpenQuest(mob/Player/p as mob, quest_id)
	var/datum/Quest/Q = p.quests[quest_id]
	if(Q && Q.quest_state == "InProgress")
		return 1
	return 0
/proc/CheckIfQuestComplete(mob/Player/p as mob, quest_id)
	var/datum/Quest/Q = p.quests[quest_id]
	if(Q && Q.quest_state == "Complete")
		return 1
	return 0
/proc/TravelEffect(player, target_x, target_y, target_z, name)
	set waitfor = 0
	var/mob/Player/m = player
	m.Frozen = 1
	m.loc = locate(107, 243, 2)
	winshow(m, "MainWindow.shopChild", 0)
	sleep(200)
	if(m)
		m.Frozen = 0
		m.inspace = 0
		m.loc = locate(target_x, target_y, target_z)
		m.planet = name
		m.AddGameLog("You arrived on planet [name].")
/proc/TravelLogout(player)
	set waitfor = 0
	var/mob/Player/m = player
	m.Frozen = 1
	m.loc = locate(107, 243, 2)
	sleep(200)
	if(m)
		m.Frozen = 0
		m.inspace = 0
		m.loc = locate(90, 231, 1)
		m.planet = "Earth"
		m.AddGameLog("You logged out while in space. You were brought back to Earth.")
/proc/ApplyOverlayEffect(mob/target as mob, icon, duration)
	if(!target || target.ringed)
		return
	target.overlays += icon
	target.ringed = 1
	AddTimer(target, icon, duration)
/proc/AddTimer(mob/target as mob, icon, duration)
	if(!target)
		return
	sleep(duration)
	if(target && target.ringed)
		target.overlays -= icon
		target.ringed = 0
/proc/HasPrerequisitesKi(mob/Player/m as mob, slot_index)
	var/A = m.learnedTechniques["KiBlast"]
	var/B = m.learnedTechniques["EnergyDan"]
	var/C = m.learnedTechniques["CrusherBall"]
	var/D = m.learnedTechniques["Kamehameha"]
	var/D1 = m.learnedTechniques["BusterCannon"]
	var/D2 = m.learnedTechniques["BigBang"]
	var/E = m.learnedTechniques["KiSwiftness"]
	var/F = m.learnedTechniques["KiForce"]
	var/G = m.learnedTechniques["KiFocus"]
	if(!A)
		if(slot_index < 17)
			return 0
	if(!B)
		if(slot_index < 14 || slot_index == 15)
			return 0
	if(!C)
		if(slot_index < 11 || slot_index == 12)
			return 0
	if(!D)
		if(slot_index < 8 || slot_index == 9)
			return 0
	if(!E && !D1 && !D2)
		if(slot_index < 5 || slot_index == 6)
			return 0
	if(!E && D1 && !D2 && !G)
		if(slot_index < 5)
			return 0
	if(!E && !D1 && D2 && !F)
		if(slot_index < 4 || slot_index == 6)
			return 0
	if(E && !D1 && !D2)
		if(slot_index == 1 || slot_index == 3 || slot_index == 4 || slot_index == 6)
			return 0
	if(E && D1 && !D2 && !G)
		if(slot_index == 1 || slot_index == 3 || slot_index == 4)
			return 0
	if(E && !D1 && D2 && !F)
		if(slot_index == 1 || slot_index == 3 || slot_index == 6)
			return 0
	if(E && D1 && D2 && !F && !G)
		if(slot_index == 1 || slot_index == 3)
			return 0
	if(F && !D1 && !E)
		if(slot_index == 2 || slot_index == 3 || slot_index == 6)
			return 0
	if(F && D1 && !E && !G)
		if(slot_index == 2 || slot_index == 3)
			return 0
	if(F && !D1 && E)
		if(slot_index == 3 || slot_index == 6)
			return 0
	if(F && G && E)
		return 1
	if(D1 && G && !E && !F)
		if(slot_index == 1 || slot_index == 2)
			return 0
	if(!D2 && !E && G)
		if(slot_index == 4 || slot_index == 1 || slot_index == 2)
			return 0
	if(!F && E && G)
		if(slot_index == 1)
			return 0
	if(F && E && !G)
		if(slot_index == 3)
			return 0
	if(D && D1 && D2 && !F && !G && !E)
		if(slot_index == 1 || slot_index == 2 || slot_index == 3)
			return 0
	if(F && G && !E)
		if(slot_index == 2)
			return 0
	if(G && E && !D2)
		if(slot_index == 4)
			return 0
	return 1
/proc/return_beam(obj/beams/B as obj)
	if(!B)
		return
	if(istype(B, /obj/beams/Trails))
		var/obj/beams/Trails/trailsBeams = B
		trailsBeams.trails = list()
	walk(B, 0)
	B.can_move = 0
	B.in_use = 0
	B.dir = null
	B.loc = null
	B.owner = null
	B.already_hit = null
	B.length = initial(B.length)
	B.power = initial(B.power)
	B.splash_radius = initial(B.splash_radius)
	B.statspower = initial(B.statspower)
	B.didexplosion = initial(B.didexplosion)
	reusable_beams += B
/proc/get_trail_segment()
	for(var/obj/beams/TrailSegment/O in reusable_trails)
		if(!O.in_use)
			O.in_use = 1
			reusable_trails -= O
			return O
	var/obj/beams/TrailSegment/O = new()
	O.in_use = 1
	return O
/proc/return_trail_segment(obj/beams/O as obj)
	if(!O)
		return
	O.in_use = 0
	O.loc = null
	O.icon_state = null
	reusable_trails += O
/proc/HandleCollision(A, obj/beams/beam as obj)
	if(!beam || !A || !beam.owner)
		return
	if(!islist(beam.already_hit))
		beam.already_hit = list()
	if(HandleReflection(A, beam))
		return
	if(HandleBeamVsBeam(A, beam))
		return
	if(!beam.didexplosion && isnum(beam.splash_radius) && beam.splash_radius >= 0)
		HandleSplash(A, beam)
	if(ismob(A) && !beam:already_hit:Find(A))
		HandleDirectHit(A, beam)
	if(!beam.dontDelete)
		del(beam)
/proc/HandleReflection(A as mob|obj|turf|area, obj/beams/beam as obj)
	if(!ismob(A) || beam:already_hit:Find(A))
		return 0
	var/mob/P = A
	if(P.HanaGaeshi)
		beam.length = 8
		beam.dir = turn(beam.dir, 180)
		walk(beam, beam.dir, 1)
		return 1
	if(prob(P.deflect))
		show_damage(P, "Deflect", "#88CCFF", "Verdana", 3, 85, rand(-6, 6), -24, 10, 4, null, 1, 1)
		var/new_directions = (beam.dir in list(1, 2)) ? list(8, 4) : list(1, 2)
		beam.length = 8
		beam.dir = pick(new_directions)
		walk(beam, beam.dir, 1)
		return 1
	return 0
/proc/HandleBeamVsBeam(A as mob|obj|turf|area, obj/beams/beam as obj)
	if(!istype(A, /obj/beams))
		return 0
	var/obj/beams/OtherBeam = A
	if(prob(10))
		var/new_directions_beam = (beam.dir in list(1, 2)) ? list(8, 4) : list(1, 2)
		var/new_directions_other = (OtherBeam.dir in list(1, 2)) ? list(8, 4) : list(1, 2)
		beam.dir = pick(new_directions_beam)
		OtherBeam.dir = pick(new_directions_other)
		walk(beam, beam.dir, 1)
		walk(OtherBeam, OtherBeam.dir, 1)
		return 1
	var/probability = beam.power / (beam.power + OtherBeam.power) * 100
	if(prob(probability))
		del(OtherBeam)
	else del(beam)
	return 1
/proc/HandleSplash(A as mob|obj|turf|area, obj/beams/beam as obj)
	if(!A || !beam)
		return
	var/radius = beam.splash_radius
	for(var/mob/M in range(radius, A))
		if(M != A && !beam:already_hit:Find(M))
			ApplyExplosionDamage(M, beam)
	var/affected_turfs = block(A:x - radius, A:y - radius, A:z, A:x + radius, A:y + radius, A:z)
	if(length(affected_turfs))
		CreateExplosion(affected_turfs)
	beam.didexplosion = 1
/proc/HandleDirectHit(A as mob|obj|turf|area, obj/beams/beam as obj)
	var/mob/defender = A
	beam.already_hit += defender
	var/damage = calculate_damage(beam.statspower + beam.power, defender.defense)
	damage(beam.owner, defender, damage)
	if(!beam.dontDelete)
		del(beam)
/proc/ApplyExplosionDamage(target as mob|obj|turf|area, obj/beams/beam as obj)
	if(!ismob(target))
		return
	var/mob/defender = target
	var/damage = calculate_damage(beam.statspower + beam.power, defender.defense) / 2
	damage(beam.owner, defender, damage)
	beam.already_hit += defender
/proc/CreateExplosion(turfs as turf)
	if(!length(turfs))
		return
	var/obj/Battle/Explosions/Fire/explosion = new()
	explosion.vis_locs = turfs
/proc/Learn_Technique(mob/Player/m as mob, obj/Technique/T as obj, name)
	if(!(name in m.learnedTechniques))
		m.learnedTechniques[name] = T
		m.AddGameLog("You have learned <font color=yellow>'[T.name]'!", "green")
		updateChecks(T, T.updateLevel, m)
/proc/updateChecks(Tech, updateLevel, mob/Player/m as mob)
	if(Tech == m.learnedTechniques["KiManipulation"])
		var/obj/Technique/A = m.learnedTechniques["KiBlast"]
		var/obj/Technique/B = m.learnedTechniques["EnergyDan"]
		if(A && B)
			if(updateLevel <= 2)
				A.cooldown = A.fullcooldown - updateLevel
			else B.cooldown = B.fullcooldown - (updateLevel - 2)
	if(Tech == m.learnedTechniques["KiFire"])
		var/obj/Technique/A = m.learnedTechniques["KiBlast"]
		var/obj/Technique/B = m.learnedTechniques["EnergyDan"]
		if(A && B)
			if(updateLevel <= 2)
				A.Length = 4 * (updateLevel + 1)
			else B.Length = 2 * (updateLevel - 1)
	if(Tech == m.learnedTechniques["KiCapacity"])
		m.maxki += 50 * updateLevel
	if(Tech == m.learnedTechniques["KiStrike"])
		var/obj/Technique/A = m.learnedTechniques["CrusherBall"]
		if(A)
			if(updateLevel <= 3)
				A.cooldown = A.fullcooldown - updateLevel
			else A.Length = 4 * (updateLevel - 1)
	if(Tech == m.learnedTechniques["KiSwiftness"])
		var/obj/Technique/A = m.learnedTechniques["Kamehameha"]
		if(A)
			A.cooldown = A.fullcooldown - updateLevel
	if(Tech == m.learnedTechniques["KiFocus"])
		var/obj/Technique/A = m.learnedTechniques["BusterCannon"]
		if(A)
			A.cooldown = A.fullcooldown - updateLevel
	if(Tech == m.learnedTechniques["KiForce"])
		var/obj/Technique/A = m.learnedTechniques["BigBang"]
		if(A)
			A.cooldown = A.fullcooldown - updateLevel
	if(Tech == m.learnedTechniques["Dash"])
		var/obj/Technique/A = m.learnedTechniques["Dash"]
		if(A && updateLevel > 1)
			A.cooldown = max(A.fullcooldown - updateLevel, 0)
	if(Tech == m.learnedTechniques["RapidStrike"])
		var/obj/Technique/A = m.learnedTechniques["FocusedPunch"]
		if(A)
			A.cooldown = max(A.fullcooldown - updateLevel, 0)
	if(Tech == m.learnedTechniques["WindStrike"])
		var/obj/Technique/A = m.learnedTechniques["FocusedPunch"]
		if(A)
			A.Length = 12 * (updateLevel - 1)
	if(Tech == m.learnedTechniques["Zanzoken"])
		var/obj/Technique/A = m.learnedTechniques["Zanzoken"]
		if(A && updateLevel > 1)
			A.cooldown = max(A.fullcooldown - updateLevel, 0)
	if(Tech == m.learnedTechniques["FocusedStrike"])
		var/obj/Technique/A = m.learnedTechniques["KiPunch"]
		if(A)
			if(updateLevel <= 3)
				A.Length = 16 * (updateLevel + 1)
			else A.cooldown = A.fullcooldown - (updateLevel - 2)
	if(Tech == m.learnedTechniques["PowerStrike"])
		var/obj/Technique/A = m.learnedTechniques["DragonFist"]
		if(A)
			if(updateLevel <= 3)
				A.Length = 16 * (updateLevel + 1)
			else A.cooldown = A.fullcooldown - (updateLevel - 2)
	if(Tech == m.learnedTechniques["SolarQuickness"])
		var/obj/Technique/A = m.learnedTechniques["SolarFlare"]
		if(A)
			A.cooldown = max(A.fullcooldown - updateLevel, 0)
	if(Tech == m.learnedTechniques["ThrowStrike"])
		var/obj/Technique/A = m.learnedTechniques["Throw"]
		if(A)
			A.cooldown = max(A.fullcooldown - updateLevel, 0)
	if(Tech == m.learnedTechniques["Evasion"])
		var/obj/Technique/A = m.learnedTechniques["ConfuseWave"]
		if(A)
			A.cooldown = max(A.fullcooldown - updateLevel, 0)
	if(Tech == m.learnedTechniques["Quickness"])
		var/obj/Technique/A = m.learnedTechniques["EnergyRings"]
		if(A)
			A.cooldown = max(A.fullcooldown - updateLevel, 0)
	if(Tech == m.learnedTechniques["Fortitute"])
		var/obj/Technique/A = m.learnedTechniques["EnergyBarrier"]
		if(A)
			A.cooldown = max(A.fullcooldown - updateLevel, 0)
/proc/Perform_TenXKamehameha_Attack(mob/Player/m as mob, obj/Technique/T as obj)
	set waitfor = 0
	flick("Shoot 2", m)
	var/obj/beams/tenxkameha = get_beam(/obj/beams/Trails/TenXKamehameha)
	tenxkameha.owner = m
	tenxkameha.dir = m.dir
	tenxkameha.speed = 8
	tenxkameha.length = 10
	tenxkameha.statspower = m.kipower
	tenxkameha.power = round(T.updateLevel * 120)
	tenxkameha.loc = get_step(m, m.dir)
	walk(tenxkameha, tenxkameha.dir, 1)
	sleep(T.attackSpeed)
	if(m)
		m.attacking = 0
/proc/Perform_BeamCannon_Attack(mob/Player/m as mob, obj/Technique/T as obj)
	set waitfor = 0
	flick("Shoot 2", m)
	var/obj/beams/beamcannon = get_beam(/obj/beams/Trails/BeamCannon)
	beamcannon.owner = m
	beamcannon.dir = m.dir
	beamcannon.speed = 8
	beamcannon.length = 10
	beamcannon.statspower = m.kipower
	beamcannon.power = round(T.updateLevel * 85)
	beamcannon.loc = get_step(m, m.dir)
	walk(beamcannon, beamcannon.dir, 1)
	sleep(T.attackSpeed)
	if(m)
		m.attacking = 0
/proc/Perform_BigBang_Attack(mob/Player/m as mob, obj/Technique/T as obj)
	set waitfor = 0
	flick("Shoot 2", m)
	var/obj/beams/BigBang = get_beam(/obj/beams/Trails/Big_Bang)
	BigBang.owner = m
	BigBang.dir = m.dir
	BigBang.length = T.Length
	BigBang.statspower = m.kipower
	BigBang.power = round(T.updateLevel * 66)
	BigBang.speed = 10
	BigBang.loc = get_step(m, m.dir)
	walk(BigBang, BigBang.dir, 1)
	sleep(T.attackSpeed)
	if(m)
		m.attacking = 0
/proc/Perform_BusterCannon_Attack(mob/Player/m as mob, obj/Technique/T as obj)
	set waitfor = 0
	flick("Shoot 1", m)
	var/obj/beams/bustercannon = get_beam(/obj/beams/Buster_Cannon)
	bustercannon.owner = m
	bustercannon.dir = m.dir
	bustercannon.length = 8
	bustercannon.statspower = m.kipower
	bustercannon.power = round(T.updateLevel * 55)
	bustercannon.speed = 8
	bustercannon.loc = get_step(m, m.dir)
	walk(bustercannon, bustercannon.dir, 1)
	sleep(T.attackSpeed)
	if(m)
		m.attacking = 0
/proc/Perform_ConfuseWave_Attack(mob/Player/m as mob, obj/Technique/T as obj)
	set waitfor = 0
	var/obj/Technique/A = m.learnedTechniques["ConfuseWave"]
	var/obj/beams/confuse_wave = get_beam(/obj/beams/Confuse_Wave)
	confuse_wave.owner = m
	confuse_wave.dir = m.dir
	confuse_wave.speed = 6
	confuse_wave.power = round(T.updateLevel * 1.5 * A.updateLevel)
	confuse_wave.length = 7
	confuse_wave.loc = m.loc
	walk(confuse_wave, confuse_wave.dir, 0.5)
	sleep(T.attackSpeed)
	if(m)
		m.attacking = 0
/proc/Perform_CrusherBall_Attack(mob/Player/m as mob, obj/Technique/T as obj)
	set waitfor = 0
	flick("Shoot 1", m)
	var/obj/beams/crusherball = get_beam(/obj/beams/CrusherBall)
	crusherball.owner = m
	crusherball.dir = m.dir
	crusherball.speed = 8
	crusherball.length = T.Length
	crusherball.statspower = m.kipower
	crusherball.power = round(T.updateLevel * 6.5)
	crusherball.loc = get_step(m, m.dir)
	walk(crusherball, crusherball.dir, 1)
	sleep(T.attackSpeed)
	if(m)
		m.attacking = 0
/proc/createDashEffect(mob/Player/m as mob)
	set waitfor = 0
	m.dash_effect_counter++
	if(m.dash_effect_counter < 3)
		return
	m.dash_effect_counter = 0
	var/image/dashEffect/dashEffect = new()
	dashEffect.Effect(m)
/proc/CanUseDash(mob/Player/m as mob, obj/Technique/T as obj)
	if(!T)
		m.AddGameLog("You haven't learned Dash yet.", "red")
		return 0
	var/remaining_cd = T.remaining_cooldown
	if(remaining_cd > 0)
		show_damage(m, "[round(remaining_cd, 1)]s", "#CCCCFF", "Verdana", 3, 60, 0, -20, 15, 4, m.client, 0, 0)
		return 0
	if(m.Afk || m.dead || m.attacking || m.flying || m.Frozen || m.dazed || m.ringed || m.resting || m.transforming)
		m.AddGameLog("<font color=gray>You cannot use this action right now")
		return 0
	return 1
/proc/Perform_Dragon_Fist_Attack(mob/Player/m as mob, obj/Technique/T as obj)
	set waitfor = 0
	flick("Shoot 2", m)
	var/obj/beams/dragonfist = get_beam(/obj/beams/Trails/Dragon_Fist)
	dragonfist.owner = m
	dragonfist.dir = m.dir
	dragonfist.speed = 8
	dragonfist.statspower = m.strength
	dragonfist.length = T.Length
	dragonfist.power = round(T.updateLevel * 55)
	dragonfist.loc = get_step(m, m.dir)
	walk(dragonfist, dragonfist.dir, 1)
	sleep(T.attackSpeed)
	if(m)
		m.attacking = 0
/proc/Perform_Energy_Ball_Attack(mob/Player/m as mob, obj/Technique/T as obj)
	set waitfor = 0
	flick("Shoot 1", m)
	var/obj/beams/Energy_Ball/energyball = new()
	energyball.owner = m
	energyball.dir = m.dir
	energyball.speed = 8
	energyball.length = T.Length
	energyball.power = round(T.updateLevel * 1.5)
	energyball.loc = get_step(m, m.dir)
	walk(energyball, energyball.dir, 1)
	sleep(T.attackSpeed)
	if(m)
		m.attacking = 0
/proc/Perform_EnergyDan_Attack(mob/Player/m as mob, obj/Technique/T as obj)
	set waitfor = 0
	flick("Shoot 1", m)
	var/obj/beams/energyDan = get_beam(/obj/beams/EnergyDan)
	energyDan.owner = m
	energyDan.dir = m.dir
	energyDan.speed = 8
	energyDan.length = T.Length
	energyDan.statspower = m.kipower
	energyDan.power = round(T.updateLevel * 3)
	energyDan.loc = get_step(m, m.dir)
	walk(energyDan, energyDan.dir, 1)
	sleep(T.attackSpeed)
	if(m)
		m.attacking = 0
/proc/Perform_Energy_Rings_Attack(mob/Player/m as mob, obj/Technique/T as obj)
	set waitfor = 0
	flick("Shoot 1", m)
	var/obj/beams/energyrings = get_beam(/obj/beams/Energy_Rings)
	energyrings.owner = m
	energyrings.dir = m.dir
	energyrings.speed = 8
	energyrings.length = T.Length
	energyrings.power = round(T.updateLevel * 1.5)
	energyrings.loc = get_step(m, m.dir)
	walk(energyrings, energyrings.dir, 1)
	sleep(T.attackSpeed)
	if(m)
		m.attacking = 0
/proc/CanUseFly(mob/Player/m as mob, obj/Technique/T as obj)
	if(!T)
		m.AddGameLog("You haven't learned Fly yet.", "red")
		return 0
	var/remaining_cd = T.remaining_cooldown
	if(remaining_cd > 0)
		show_damage(m, "[round(remaining_cd, 1)]s", "#CCCCFF", "Verdana", 3, 60, 0, -20, 15, 4, m.client, 0, 0)
		return 0
	if(m.arena || m.Afk || m.attacking || m.dashing || m.Frozen || m.dazed || m.ringed || m.resting || m.transforming || m.meditating || m.resting || m.poweruping || m.Kaioken || m.questzone)
		m.AddGameLog("<font color=gray>You cannot use this action right now")
		return 0
	if(m.dead == "KaiPlanet" || m.dead == "GregoryPlanet")
		m.AddGameLog("<font color=gray>You cannot fly in your weakened spiritual state.")
		return 0
	if(!m.dead && m.powerlevel < m.maxpowerlevel / 2 && !m.flying)
		m.AddGameLog("<font color=gray>You are too weakened to fly.")
		return 0
	return 1
/proc/SetFlyingState(atom/movable/m as mob, flying)
	if(flying)
		m.layer = 10
		m.speed = 8
		m.density = 0
		m.icon_state = "Fly"
		m.update_glide()
	else
		m.layer = 4
		m.speed = 4
		m.density = 1
		m.icon_state = ""
		m.update_glide()
/proc/Handle_Aura(mob/Player/m as mob)
	var/aura_color = aura_colors[m.race]
	if(aura_color)
		if(m.flying)
			if(!m.transformedlvl)
				m.Add_Aura(aura_color)
			else if(m.auraon)
				m.Remove_Aura("Transform2")
			m.Add_Aura("Transform")
		else if(!m.transformedlvl)
			m.Remove_Aura(aura_color)
		else if(m.auraon)
			m.Add_Aura("Transform2")
		m.Remove_Aura("Transform")
/proc/Perform_Golden_Dragon_Fist_Attack(mob/Player/m as mob, obj/Technique/T as obj)
	set waitfor = 0
	flick("Shoot 2", m)
	var/obj/beams/goldendragonfist = get_beam(/obj/beams/Trails/Golden_Dragon_Fist)
	goldendragonfist.owner = m
	goldendragonfist.dir = m.dir
	goldendragonfist.speed = 8
	goldendragonfist.statspower = m.strength
	goldendragonfist.length = 8
	goldendragonfist.power = round(T.updateLevel * 120)
	goldendragonfist.loc = get_step(m, m.dir)
	walk(goldendragonfist, goldendragonfist.dir, 1)
	sleep(T.attackSpeed)
	if(m)
		m.attacking = 0
/proc/Illusion_Wander(image/M as mob)
	set waitfor = 0
	if(!M)
		return
	while(M)
		var/dir = pick(1, 2, 4, 8)
		M.Move(get_step(M.loc, dir), dir)
		sleep(1)
/proc/Create_Player_Illusions(mob/Player/m as mob)
	if(!m)
		return
	var/obj/Technique/T = m.learnedTechniques["Illusion"]
	for(var/i = 1 to T.updateLevel)
		var/mob/afterimage = new()
		Illusion_Create(afterimage, m)
/proc/Illusion_Create(atom/movable/afterimage as mob, m as mob)
	set waitfor = 0
	if(!m || !afterimage)
		return
	afterimage.name = "[m:name] After"
	afterimage.appearance = m:appearance
	afterimage.loc = m:loc
	afterimage.dir = m:dir
	afterimage.density = 1
	afterimage.speed = 1
	Illusion_Wander(afterimage)
	sleep(70)
	if(afterimage)
		var/loc = afterimage.loc
		del(afterimage)
		if(loc)
			Smoke_Create(loc)
/proc/Smoke_Create(loc)
	set waitfor = 0
	var/smoke = image(icon = 'Smoke.dmi', loc = loc)
	for(var/mob/Player/c in logged_in_players)
		c << smoke
	sleep(3)
	del(smoke)
/proc/Perform_Kamehameha_Attack(mob/Player/m as mob, obj/Technique/T as obj)
	set waitfor = 0
	flick("Shoot 2", m)
	var/obj/beams/kamehameha = get_beam(/obj/beams/Trails/Kamehameha)
	kamehameha.owner = m
	kamehameha.dir = m.dir
	kamehameha.speed = 8
	kamehameha.length = 10
	kamehameha.statspower = m.kipower
	kamehameha.power = round(T.updateLevel * 60)
	kamehameha.loc = get_step(m, m.dir)
	walk(kamehameha, kamehameha.dir, 1)
	sleep(T.attackSpeed)
	if(m)
		m.attacking = 0
/proc/Perform_KiBlast_Attack(mob/Player/m as mob, obj/Technique/T as obj)
	set waitfor = 0
	flick("Shoot 1", m)
	var/obj/beams/ki_blast = get_beam(/obj/beams/KiBlast)
	ki_blast.owner = m
	ki_blast.dir = m.dir
	ki_blast.speed = 8
	ki_blast.power = round(T.updateLevel * 1.5)
	ki_blast.statspower = m.kipower
	ki_blast.length = T.Length
	ki_blast.loc = get_step(m, m.dir)
	walk(ki_blast, ki_blast.dir, 1)
	sleep(T.attackSpeed)
	if(m)
		m.attacking = 0
/proc/Perform_KiSword_Attack(mob/Player/m as mob, obj/Technique/T as obj)
	set waitfor = 0
	flick("Shoot 2", m)
	var/obj/beams/kisword = get_beam(/obj/beams/Trails/KiSword)
	kisword.owner = m
	kisword.dir = m.dir
	kisword.speed = 8
	kisword.length = 10
	kisword.power = round(T.updateLevel * 77)
	kisword.loc = get_step(m, m.dir)
	walk(kisword, kisword.dir, 1)
	sleep(T.attackSpeed)
	if(m)
		m.attacking = 0
/proc/Stop_Meditate(mob/Player/m as mob, reason)
	set waitfor = 0
	sleep(5)
	if(!m)
		return
	var/obj/Technique/T = m.learnedTechniques["Meditate"]
	m.AddEnterCooldown(5)
	T.Add_Cooldown(m)
	Remove_Meditate_Arrow(m)
	m.icon_state = ""
	m.meditating = 0
	m.incorrect_attempts = 0
	m.input_locked = 1
	m.AddGameLog("[reason]", "red")
/proc/Display_Random_Meditate_Arrow(mob/Player/m as mob)
	set waitfor = 0
	Remove_Meditate_Arrow(m)
	sleep(rand(25, 55))
	if(!m || !m.meditating)
		return
	var/directions = list("North", "South", "East", "West")
	var/random_direction = pick(directions)
	if(!m.meditate_hud && m.meditating)
		m.meditate_hud = new/obj/HUD/Meditate_Arrow()
		m.client.screen += m.meditate_hud
	switch(random_direction)
		if("North")
			m.meditate_hud.icon_state = "Meditate North"
			m.meditate_hud.screen_loc = "CENTER+0:0,11"
		if("South")
			m.meditate_hud.icon_state = "Meditate South"
			m.meditate_hud.screen_loc = "CENTER+0:0,9"
		if("East")
			m.meditate_hud.icon_state = "Meditate East"
			m.meditate_hud.screen_loc = "CENTER+1:0,10"
		if("West")
			m.meditate_hud.icon_state = "Meditate West"
			m.meditate_hud.screen_loc = "CENTER-1:0,10"
	m.correct_direction = random_direction
	m.input_locked = 0
	m.AddGameLog("Showing meditation arrow: [random_direction]", "yellow")
/proc/Remove_Meditate_Arrow(mob/Player/m as mob)
	if(m.meditate_hud)
		m.client.screen -= m.meditate_hud
		m.meditate_hud = null
/proc/Handle_Meditate_Direction_Input(mob/Player/m as mob, direction)
	if(m.meditating && !m.input_locked)
		if(m.correct_direction == direction)
			m.input_locked = 1
			m.AddGameLog("Correct! You pressed [direction].", "green")
			var/choose_stat = pick("energy", "ki")
			if(choose_stat == "energy" && m.maxenergy)
				var/energy_increase = round(rand(1, 5))
				m.maxenergy += energy_increase
				show_damage(m, "+ [energy_increase] Max Energy", "#FFC300", "Calibri", 2.5, 55, 0, -32, 4, 8, m.client)
			else if(choose_stat == "ki" && m.maxki)
				var/ki_increase = round(rand(1, 5))
				m.maxki += ki_increase
				show_damage(m, "+ [ki_increase] Max Ki", "#00FFFF", "Calibri", 2.5, 55, 0, -32, 4, 8, m.client)
			m.UpdateHud()
			Display_Random_Meditate_Arrow(m)
		else
			m.AddGameLog("You pressed [direction], but the correct direction was [m.correct_direction]!", "red")
			m.input_locked = 1
			if(m.incorrect_attempts < m.max_incorrect_attempts)
				m.incorrect_attempts += 1
				m.AddGameLog("Incorrect attempts: [m.incorrect_attempts] of [m.max_incorrect_attempts].", "yellow")
				Display_Random_Meditate_Arrow(m)
			else Stop_Meditate(m, "You stopped meditating after too many incorrect attempts!")
		return
/proc/CanUseMeditate(mob/Player/m as mob)
	var/obj/Technique/T = m.learnedTechniques["Meditate"]
	if(!T)
		m.AddGameLog("You haven't learned Meditate yet.", "red")
		return 0
	var/remaining_cd = T.remaining_cooldown
	if(remaining_cd > 0)
		show_damage(m, "[round(remaining_cd, 1)]s", "#CCCCFF", "Verdana", 3, 60, 0, -20, 15, 4, m.client, 0, 0)
		return 0
	if(m.arena || m.transforming || m.Afk || m.dead || m.attacking || m.dashing || m.Frozen || m.dazed || m.ringed || m.flying || m.transforming || m.resting || m.meditating)
		m.AddGameLog("<font color=gray>You cannot use this technique in your current state")
		return 0
	return 1
/proc/Stop_Power_Up(mob/Player/m as mob, reason)
	set waitfor = 0
	if(!m)
		return
	var/obj/Technique/T = m.learnedTechniques["PowerUp"]
	m.AddEnterCooldown(5)
	T.Add_Cooldown(m)
	Remove_Powerup_Arrow(m)
	m.Remove_Aura("PowerUp")
	m.poweruping = 0
	m.incorrect_attempts = 0
	m.input_locked = 1
	m.AddGameLog("[reason]", "red")
/proc/Display_Random_Arrow(mob/Player/m as mob)
	set waitfor = 0
	Remove_Powerup_Arrow(m)
	sleep(rand(10, 20))
	if(!m)
		return
	if(!m.poweruping)
		return
	var/directions = list("North", "South", "East", "West")
	var/random_direction = pick(directions)
	if(!m.powerup_hud && m.poweruping)
		m.powerup_hud = new/obj/HUD/Powerup_Arrow()
		m.client.screen += m.powerup_hud
	switch(random_direction)
		if("North")
			m.powerup_hud.icon_state = "Powerup North"
			m.powerup_hud.screen_loc = "CENTER+0:0,11"
		if("South")
			m.powerup_hud.icon_state = "Powerup South"
			m.powerup_hud.screen_loc = "CENTER+0:0,9"
		if("East")
			m.powerup_hud.icon_state = "Powerup East"
			m.powerup_hud.screen_loc = "CENTER+1:0,10"
		if("West")
			m.powerup_hud.icon_state = "Powerup West"
			m.powerup_hud.screen_loc = "CENTER-1:0,10"
	m.correct_direction = random_direction
	m.input_locked = 0
/proc/Remove_Powerup_Arrow(mob/Player/m as mob)
	if(m.powerup_hud)
		m.client.screen -= m.powerup_hud
		m.powerup_hud = null
/proc/Handle_Direction_Input(mob/Player/m as mob, direction)
	if(m.poweruping && !m.input_locked)
		if(m.correct_direction == direction)
			m.input_locked = 1
			var/increase = round(m.maxpowerlevel / rand(10, 15), 1)
			m.powerlevel += increase
			if(m.powerlevel >= m.maxpowerlevel)
				m.powerlevel = m.maxpowerlevel
				m.UpdateHud()
				Stop_Power_Up(m, "You have fully powered up!")
			else
				show_damage(m, "+ [increase]", "#FF66CC", "Calibri", 3, 55, rand(6, 8), -12, 10, 12, m.client, 1, 1)
				m.UpdateHud()
				Display_Random_Arrow(m)
		else
			m.AddGameLog("You pressed [direction], but the correct direction was [m.correct_direction]![m.incorrect_attempts] of [m.max_incorrect_attempts]", "red")
			m.input_locked = 1
			if(m.incorrect_attempts < m.max_incorrect_attempts)
				m.incorrect_attempts += 1
				Display_Random_Arrow(m)
			else Stop_Power_Up(m, "You stopped powering up after too many incorrect attempts!")
		return
/proc/CanUsePowerUp(mob/Player/m as mob)
	var/obj/Technique/T = m.learnedTechniques["PowerUp"]
	if(!T)
		m.AddGameLog("You haven't learned PowerUp yet.", "red")
		return 0
	var/remaining_cd = T.remaining_cooldown
	if(remaining_cd > 0)
		show_damage(m, "[round(remaining_cd, 1)]s", "#CCCCFF", "Verdana", 3, 60, 0, -20, 15, 4, m.client, 0, 0)
		return 0
	if(m.arena || m.transforming || m.Afk || m.dead || m.attacking || m.dashing || m.Frozen || m.dazed || m.ringed || m.flying || m.transforming || m.resting || m.meditating)
		m.AddGameLog("<font color=gray>You cannot use this technique in your current state")
		return 0
	if(m.powerlevel >= m.maxpowerlevel)
		m.powerlevel = m.maxpowerlevel
		m.AddGameLog("You are already fully powered up!", "red")
		return 0
	if(m.poweruping)
		m.AddGameLog("You stopped powering up!", "red")
		Stop_Power_Up(m, "You stopped powering up.")
		return 0
	return 1
/proc/Stop_Rest(mob/Player/m as mob, reason)
	set waitfor = 0
	if(!m)
		return
	var/obj/Technique/T = m.learnedTechniques["Rest"]
	m.AddEnterCooldown(5)
	T.Add_Cooldown(m)
	Remove_Rest_Arrow(m)
	m.icon_state = ""
	m.resting = 0
	m.incorrect_attempts = 0
	m.input_locked = 1
	m.AddGameLog("[reason]", "red")
/proc/Display_Random_Rest_Arrow(mob/Player/m as mob)
	set waitfor = 0
	Remove_Rest_Arrow(m)
	sleep(rand(10, 20))
	if(!m || !m.resting)
		return
	var/directions = list("North", "South", "East", "West")
	var/random_direction = pick(directions)
	if(!m.rest_hud && m.resting)
		m.rest_hud = new/obj/HUD/Rest_Arrow()
		m.client.screen += m.rest_hud
	switch(random_direction)
		if("North")
			m.rest_hud.icon_state = "Rest North"
			m.rest_hud.screen_loc = "CENTER+0:0,11"
		if("South")
			m.rest_hud.icon_state = "Rest South"
			m.rest_hud.screen_loc = "CENTER+0:0,9"
		if("East")
			m.rest_hud.icon_state = "Rest East"
			m.rest_hud.screen_loc = "CENTER+1:0,10"
		if("West")
			m.rest_hud.icon_state = "Rest West"
			m.rest_hud.screen_loc = "CENTER-1:0,10"
	m.correct_direction = random_direction
	m.input_locked = 0
/proc/Remove_Rest_Arrow(mob/Player/m as mob)
	if(m.rest_hud)
		m.client.screen -= m.rest_hud
		m.rest_hud = null
/proc/Handle_Rest_Direction_Input(mob/Player/m as mob, direction)
	if(m.resting && !m.input_locked)
		if(m.correct_direction == direction)
			m.input_locked = 1
			var/increased_stamina = 0
			var/increased_ki = 0
			if(m.stamina < m.maxstamina)
				var/stamina_increase = round(m.maxstamina / rand(10, 15), 1)
				m.stamina += stamina_increase
				if(m.stamina > m.maxstamina)
					m.stamina = m.maxstamina
				increased_stamina = stamina_increase
			if(m.ki < m.maxki)
				var/ki_increase = round(m.maxki / rand(10, 15), 1)
				m.ki += ki_increase
				if(m.ki > m.maxki)
					m.ki = m.maxki
				increased_ki = ki_increase
			if(increased_stamina > 0)
				show_damage(m, "+ [increased_stamina]", "#FFC300", "Calibri", 3, 55, rand(-2, 2), -48, 10, 12, m.client, 1, 1)
			if(increased_ki > 0)
				show_damage(m, "+ [increased_ki]", "#00FFFF", "Calibri", 3, 55, rand(-2, -2), -32, 10, 12, m.client, 1, 1)
			m.UpdateHud()
			if(m.stamina >= m.maxstamina && m.ki >= m.maxki)
				Stop_Rest(m, "You have fully rested!")
			else Display_Random_Rest_Arrow(m)
		else
			m.AddGameLog("You pressed [direction], but the correct direction was [m.correct_direction]! [m.incorrect_attempts] of [m.max_incorrect_attempts]", "red")
			m.input_locked = 1
			if(m.incorrect_attempts < m.max_incorrect_attempts)
				m.incorrect_attempts += 1
				Display_Random_Rest_Arrow(m)
			else Stop_Rest(m, "You stopped resting after too many incorrect attempts!")
		return
/proc/CanUseRest(mob/Player/m as mob)
	var/obj/Technique/T = m.learnedTechniques["Rest"]
	if(!T)
		m.AddGameLog("You haven't learned Rest yet.", "red")
		return 0
	var/remaining_cd = T.remaining_cooldown
	if(remaining_cd > 0)
		show_damage(m, "[round(remaining_cd, 1)]s", "#CCCCFF", "Verdana", 3, 60, 0, -20, 15, 4, m.client, 0, 0)
		return 0
	if(m.transforming || m.Afk || m.dead || m.attacking || m.dashing || m.Frozen || m.dazed || m.ringed || m.flying || m.transforming || m.meditating || m.poweruping)
		m.AddGameLog("<font color=gray>You cannot use this technique in your current state")
		return 0
	if(m.ki == m.maxki && m.stamina == m.maxstamina)
		m.AddGameLog("<font color=gray>You don't need to rest")
		return 0
	return 1
/proc/get_threat_level(mob/m as mob, mob/D as mob)
	if(D.level > m.level)
		return list("Dangerous", "red")
	else if(D.level == m.level)
		return list("Medium", "#CC9933")
	else return list("None", "#6699FF")
/proc/Perform_ShockWave_Attack(mob/Player/m as mob, obj/Technique/T as obj)
	set waitfor = 0
	var/directions = list(1, 2, 4, 8)
	for(var/dir in directions)
		var/obj/beams/shock_wave = get_beam(/obj/beams/Shock_Wave)
		shock_wave.owner = m
		shock_wave.dir = dir
		shock_wave.speed = 6
		shock_wave.power = round(T.updateLevel * 99)
		shock_wave.length = 7
		shock_wave.loc = m.loc
		walk(shock_wave, dir, 0.5)
	sleep(T.attackSpeed)
	if(m)
		m.attacking = 0
/proc/Apply_Solar_Flare(mob/Player/m as mob)
	if(!m)
		return
	var/obj/Technique/T = m.learnedTechniques["SolarFlare"]
	var/blinded_players = list()
	for(var/mob/Player/M in oview(m))
		if(!M || M == m)
			continue
		M.sight = 1
		view(m) << "[m] blinds [M]"
		blinded_players += M
	sleep(15 + T.updateLevel * 2)
	if(m)
		Reset_Blindness(blinded_players)
		m.AddEnterCooldown(5)
		T.Add_Cooldown(m)
/proc/Reset_Blindness(blinded_players)
	for(var/mob/Player/M in blinded_players)
		if(M && M.sight == 1)
			M.sight = 0
/proc/CanUseSolarFlare(mob/Player/m as mob)
	var/obj/Technique/T = m.learnedTechniques["SolarFlare"]
	if(!T)
		m.AddGameLog("You haven't learned Solar Flare yet.", "red")
		return 0
	var/remaining_cd = T.remaining_cooldown
	if(remaining_cd > 0)
		show_damage(m, "[round(remaining_cd, 1)]s", "#CCCCFF", "Verdana", 3, 60, 0, -20, 15, 4, m.client, 0, 0)
		return 0
	if(m.Afk || m.dead || m.attacking || m.dashing || m.Frozen || m.dazed || m.ringed || m.flying || m.transforming || m.resting)
		m.AddGameLog("<font color=gray>You cannot use this technique in your current state")
		return 0
	return 1
/proc/Check_Density(next_tile as turf)
	set waitfor = 0
	for(var/atom/movable/A in next_tile)
		if(A.density)
			return 1
	return 0
/proc/Perform_Wolf_Fang_Fist_Attack(mob/Player/m as mob, obj/Technique/T as obj)
	set waitfor = 0
	flick("Shoot 1", m)
	var/obj/beams/wolffangfist = get_beam(/obj/beams/Wolf_Fang_Fist)
	wolffangfist.owner = m
	wolffangfist.dir = m.dir
	wolffangfist.speed = 8
	wolffangfist.power = round(T.updateLevel * 25)
	wolffangfist.statspower = m.strength
	wolffangfist.length = T.Length
	wolffangfist.loc = get_step(m, m.dir)
	walk(wolffangfist, wolffangfist.dir, 1)
	sleep(T.attackSpeed)
	if(m)
		m.attacking = 0
/proc/canUseZanzoken(mob/Player/m as mob, target_loc as turf, obj/Technique/T as obj)
	if(!T)
		return 0
	if(T.remaining_cooldown > 0)
		show_damage(m, "[round(T.remaining_cooldown, 1)] s", "#FFFFFF", "Calibri", 2, 55, 0, -32, 4, 8, m.client)
		return 0
	if(m.questzone || target_loc:name == "Water" || target_loc:density || get_dist(target_loc, m) > 5 || !m.zanzoken_active)
		return 0
	return 1
/proc/createAfterimage(m as mob)
	set waitfor = 0
	var/image/afterImage/afterimage_img = new()
	afterimage_img.Effect(m)
/proc/J_togglebars(mob/Monsters/M as mob, show=1)
	set waitfor = 0
	for(var/J_Meter/meter in M.bars)
		if(meter)
			if(show && !(meter in M.vis_contents))
				M.vis_contents += meter
			else if(!show && (meter in M.vis_contents))
				M.vis_contents -= meter
/proc/get_beam(type=/obj/beams)
	for(var/obj/beams/B in reusable_beams)
		if(istype(B, type) && !B.in_use)
			B.in_use = 1
			B.can_move = 1
			reusable_beams -= B
			return B
	var/obj/beams/B = new type
	B.in_use = 1
	return B
/proc/show_slot_browser(mob/Player/m as mob, error_msg="", result_message="", phase=0)
	var/html
	var/coins = m.coins
	var/lucky = m.lucky_number
	var/input_display = phase == 0 ? "flex" : "none"
	var/result_display = phase == 1 ? "flex" : "none"
	var/result_class = ""
	if(phase == 1)
		if(findtext(result_message, "JACKPOT"))
			result_class = "jackpot"
		else result_class = "lose"
	html = "\n\t\t<html>\n\t\t<head>\n\t\t<meta charset='UTF-8'>\n\t\t<style>\n\t\t\tbody {\n\t\t\t\tmargin: 0;\n\t\t\t\tpadding: 0;\n\t\t\t\tbackground: linear-gradient(160deg, #0a0f1c, #1a1f2e);\n\t\t\t\tfont-family: 'Orbitron', sans-serif;\n\t\t\t\tcolor: #e0e0e0;\n\t\t\t\tdisplay: flex;\n\t\t\t\tjustify-content: center;\n\t\t\t\talign-items: center;\n\t\t\t\theight: 100vh;\n\t\t\t}\n\n\t\t\t.container {\n\t\t\t\tbackground-color: #101525;\n\t\t\t\tpadding: 30px;\n\t\t\t\tborder-radius: 20px;\n\t\t\t\tbox-shadow: 0 0 25px #00ffc355;\n\t\t\t\twidth: 380px;\n\t\t\t\ttext-align: center;\n\t\t\t\tborder: 1px solid #00ffc322;\n\t\t\t}\n\n\t\t\t@keyframes pulse {\n\t\t\t\t0% { transform: scale(1); text-shadow: 0 0 8px #00ffe1; }\n\t\t\t\t50% { transform: scale(1.1); text-shadow: 0 0 16px #00ffe1aa; }\n\t\t\t\t100% { transform: scale(1); text-shadow: 0 0 8px #00ffe1; }\n\t\t\t}\n\n\t\t\t@keyframes bgflash {\n\t\t\t\t0%, 100% { background-color: #0a0f1c; }\n\t\t\t\t50% { background-color: #1b2740; }\n\t\t\t}\n\n\t\t\t#result.jackpot {\n\t\t\t\tcolor: #00ffb2;\n\t\t\t\tfont-weight: bold;\n\t\t\t\tfont-size: 22px;\n\t\t\t\tanimation: pulse 1.5s infinite ease-in-out, bgflash 2s infinite;\n\t\t\t}\n\n\t\t\t#result.lose {\n\t\t\t\tcolor: #ff4d6d;\n\t\t\t\tfont-weight: bold;\n\t\t\t\tfont-size: 18px;\n\t\t\t\tanimation: pulse 1.5s infinite ease-in-out;\n\t\t\t}\n\n\t\t\th2 {\n\t\t\t\tcolor: #00ffc3;\n\t\t\t\ttext-shadow: 0 0 10px #00ffc3aa, 0 0 20px #00ffc3;\n\t\t\t\tanimation: pulse 2s infinite alternate;\n\t\t\t}\n\n\t\t\t.slot-title::before, .slot-title::after {\n\t\t\t\tcontent: '🎰';\n\t\t\t\tmargin: 0 10px;\n\t\t\t\tfont-size: 24px;\n\t\t\t}\n\n\t\t\t.details {\n\t\t\t\tfont-size: 14px;\n\t\t\t\tmargin-bottom: 20px;\n\t\t\t\tcolor: #b0c4e3;\n\t\t\t\tline-height: 1.8;\n\t\t\t}\n\n\t\t\t.details b.label {\n\t\t\t\tcolor: #aaa;\n\t\t\t\tfont-weight: bold;\n\t\t\t}\n\n\t\t\t.details b.value {\n\t\t\t\tfont-weight: bold;\n\t\t\t\ttext-shadow: 0 0 4px;\n\t\t\t}\n\n\t\t\t.coins {\n\t\t\t\tcolor: #00d0ff;\n\t\t\t\ttext-shadow: 0 0 6px #00d0ff99;\n\t\t\t}\n\n\t\t\t.lucky {\n\t\t\t\tcolor: #f960ff;\n\t\t\t\ttext-shadow: 0 0 6px #f960ff88;\n\t\t\t}\n\n\t\t\t.min {\n\t\t\t\tcolor: #4aff9a;\n\t\t\t\ttext-shadow: 0 0 6px #4aff9a88;\n\t\t\t}\n\n\t\t\t.max {\n\t\t\t\tcolor: #ffcc00;\n\t\t\t\ttext-shadow: 0 0 6px #ffcc0099;\n\t\t\t}\n\n\t\t\tinput {\n\t\t\t\twidth: 100%;\n\t\t\t\tpadding: 10px;\n\t\t\t\tbackground: #1d2435;\n\t\t\t\tcolor: #e5f7ff;\n\t\t\t\tborder: 1px solid #00ffc3;\n\t\t\t\tborder-radius: 6px;\n\t\t\t\tfont-family: monospace;\n\t\t\t\tfont-size: 14px;\n\t\t\t\tbox-shadow: 0 0 6px #00ffc355 inset;\n\t\t\t\toutline: none;\n\t\t\t\tmargin-bottom: 12px;\n\t\t\t\ttext-align: center;\n\t\t\t}\n\n\t\t\tbutton {\n\t\t\t\twidth: 100%;\n\t\t\t\tpadding: 10px;\n\t\t\t\tbackground-color: #00ffc310;\n\t\t\t\tcolor: #00ffc3;\n\t\t\t\tfont-weight: bold;\n\t\t\t\tborder: 1px solid #00ffc3;\n\t\t\t\tborder-radius: 6px;\n\t\t\t\tcursor: pointer;\n\t\t\t\tbox-shadow: 0 0 6px #00ffc388;\n\t\t\t\ttext-transform: uppercase;\n\t\t\t\tletter-spacing: 0.5px;\n\t\t\t\tfont-size: 14px;\n\t\t\t\ttransition: all 0.2s ease;\n\t\t\t}\n\n\t\t\tbutton:hover {\n\t\t\t\tbackground-color: #00ffc322;\n\t\t\t\tcolor: #ffffff;\n\t\t\t}\n\n\t\t\t#error {\n\t\t\t\tcolor: #ff6666;\n\t\t\t\tfont-size: 12px;\n\t\t\t\tfont-style: italic;\n\t\t\t\tmargin-top: 6px;\n\t\t\t\tfont-weight: bold;\n\t\t\t}\n\n\t\t\t#result {\n\t\t\t\tfont-size: 16px;\n\t\t\t\tmargin: 16px 0;\n\t\t\t\tfont-weight: bold;\n\t\t\t\ttext-shadow: 0 0 6px #FFD70077;\n\t\t\t}\n\t\t</style>\n\n\t\t</head>\n\t\t<body>\n\t\t<div class='container'>\n\t\t\t<h2 class='slot-title'>Slot Machine</h2>\n\n\t\t\t<div id='step_input' style='display: [input_display]; flex-direction: column; align-items: center;'>\n\t\t\t\t<div class='details'>\n\t\t\t\t\t<p>Your Coins: <b><span class='coins'>[coins]</span></b></p>\n\t\t\t\t\t<p>Lucky Number: <b><span class='lucky'>[lucky]</span></b></p>\n\t\t\t\t\t<p>Min: <b><span class='min'>10</span> - <span class='max'>300</span></b></p>\n\n\n\t\t\t\t</div>\n\t\t\t\t<input type='text' id='coin_input' placeholder='Enter coin amount...' onkeydown=\"if(event.key === 'Enter') play();\">\n\n\t\t\t\t<div id='error'>[error_msg]</div>\n\t\t\t\t<button onclick='play()'>Play</button>\n\t\t\t</div>\n\n\t\t\t<div id='step_result' style='display: [result_display]; flex-direction: column; align-items: center;'>\n\t\t\t\t<div id='result' class='[result_class]'>[result_message]</div>\n\t\t\t\t<button onclick='playAgain()'>Play Again</button>\n\t\t\t</div>\n\t\t</div>\n\n\t\t<script>\n\t\t\twindow.onload = function () {\n\t\t\t\tlet resultBox = document.getElementById('result');\n\t\t\t\tif (!resultBox) return;\n\n\t\t\t\tlet text = resultBox.innerText;\n\t\t\t\tif (text.includes(\"JACKPOT\")) {\n\t\t\t\t\tresultBox.style.color = '#ffe600';\n\t\t\t\t\tresultBox.style.fontWeight = 'bold';\n\t\t\t\t\tresultBox.style.fontSize = '20px';\n\t\t\t\t\tresultBox.style.animation = 'pulse 1.5s infinite ease-in-out, bgflash 2s infinite';\n\t\t\t\t} else if (text.length > 0) {\n\t\t\t\t\tresultBox.style.color = '#ff5555';\n\t\t\t\t\tresultBox.style.fontWeight = 'bold';\n\t\t\t\t\tresultBox.style.fontSize = '18px';\n\t\t\t\t\tresultBox.style.animation = 'pulse 1.5s infinite ease-in-out';\n\t\t\t\t}\n\t\t\t};\n\n\t\t\tfunction play() {\n\t\t\t\tlet val = document.getElementById('coin_input').value;\n\t\t\t\tlet num = parseInt(val);\n\t\t\t\tlet err = document.getElementById('error');\n\t\t\t\tif (!val || isNaN(num)) {\n\t\t\t\t\terr.innerText = '⚠️ Enter a valid number!';\n\t\t\t\t\treturn;\n\t\t\t\t}\n\t\t\t\twindow.location = `byond://winset?id=;command=PlayGame \"${num}\"`;\n\n\t\t\t}\n\t\t\tfunction playAgain() {\n\t\t\t\twindow.location = `byond://winset?id=;command=PlayAgain`;\n\t\t\t}\n\t\t</script>\n\t\t</body>\n\t\t</html>\n\t"
	m << browse(html, "window=slotmachine;size=420x400;pos=default;titlebar=1;can_resize=false;statusbar=0;can_minimize=0")
/proc/Clock(format="g:i A", offset=0, timestamp=world.realtime)
	var/ss
	if(isnum(offset))
		offset = round(offset) * 36000
	else
		var/p = findtext(offset, ":")
		if(p)
			var/hrs = round(text2num(copytext(offset, 1, p))) * 36000
			var/mins = round(text2num(copytext(offset, p + 1))) * 600
			offset = hrs + mins
		else offset = round(text2num(offset)) * 36000
	timestamp += offset
	var/hh_12 = round((text2num(time2text(timestamp, "hh")) + 11) % 12 + 1)
	var/hh_24 = text2num(time2text(timestamp, "hh"))
	var/dd = time2text(timestamp, "DD")
	var/mm = time2text(timestamp, "MM")
	ss = time2text(world.timeofday, "ss")
	var/ampm = hh_24 < 12 ? "AM" : "PM"
	var/result = ""
	for(var/i = 1, i <= length(format), i++)
		var/ch = text2ascii(format, i)
		switch(ch)
			if(111)
				if(i > 1 && text2ascii(format, i - 1) == 68)
					var/ordinal = dd == "1" || dd == "21" || dd == "31" ? "st" : dd == "2" || dd == "22" ? "nd" : dd == "3" || dd == "23" ? "rd" : "th"
					result += ordinal
				else result += copytext(format, i, i + 1)
			if(65, 97)
				result += ch == 65 ? ampm : lowercase(ampm)
			if(115)
				result += ss
			if(105)
				result += time2text(timestamp, "mm")
			if(103)
				result += num2text(hh_12)
			if(71)
				result += num2text(hh_24)
			if(104)
				result += (hh_12 < 10 ? "0" : "") + num2text(hh_12)
			if(72)
				result += (hh_24 < 10 ? "0" : "") + num2text(hh_24)
			if(100)
				result += text2num(dd) < 10 ? copytext(dd, 2) : dd
			if(68)
				result += dd
			if(116)
				result += time2text(timestamp, "DDD")
			if(109)
				result += mm
			if(77)
				result += (text2num(mm) < 10 ? "0" : "") + mm
			if(117)
				result += time2text(timestamp, "MMM")
			if(89)
				result += time2text(timestamp, "YYYY")
			if(121)
				result += time2text(timestamp, "YY")
			else
				result += copytext(format, i, i + 1)
	return result
/proc/show_damage(target as mob|obj|turf|area, damage, color="#FFFFFF", font="Calibri", size=3, width=90, pixel_offset_x=0, pixel_offset_y=-32, duration=15, growth=30, player_only=null, pop=0, shake=0)
	set waitfor = 0
	if(!target || !damage)
		return
	var/display_loc = istype(target, /atom/movable) && target:loc ? target:loc : locate(target:x, target:y, target:z)
	var/extra_offset_y = 0
	if(target in active_damage_texts)
		extra_offset_y = active_damage_texts[target] * 10
		active_damage_texts[target] += 1
	else active_damage_texts[target] = 1
	var/pix_x = pixel_offset_x + rand(-3, 3)
	var/pix_y = pixel_offset_y + extra_offset_y
	var/pix_y_end = pix_y + growth * duration
	var/final_alpha = 100
	var/shadow_final_alpha = 50
	var/image/damage/dmg = new()
	dmg.loc = display_loc
	dmg.icon = null
	dmg.pixel_x = pix_x
	dmg.pixel_y = pix_y
	dmg.maptext_width = width
	dmg.maptext = "<center><b><font color=[color] face=[font] size=[size]>[damage]"
	dmg.alpha = 255
	var/shadow_offsets = list(list(-1, 0), list(1, 0), list(0, -1), list(0, 1))
	var/shadows = list()
	var/shadow_data = list()
	for(var/offset in shadow_offsets)
		var/image/damage/sh = new()
		if(!sh)
			continue
		sh.loc = display_loc
		sh.icon = null
		sh.pixel_x = pix_x + offset[1]
		sh.pixel_y = pix_y + offset[2]
		sh.maptext_width = width
		sh.maptext = "<center><b><font color=#000000 face=[font] size=[size]>[damage]"
		sh.alpha = 255
		shadows += sh
		shadow_data[sh] = list(sh.pixel_x, sh.pixel_y)
	if(player_only)
		for(var/image/sh in shadows)
			player_only << sh
		player_only << dmg
	else
		for(var/mob/Player/p in logged_in_players)
			for(var/image/sh in shadows)
				p << sh
			p << dmg
	if(pop)
		animate(dmg, transform = matrix() * 1.3, time = 2)
		animate(dmg, transform = matrix() * 0.9, time = 2)
		animate(dmg, transform = matrix(), time = 2)
		for(var/image/sh in shadows)
			animate(sh, transform = matrix() * 1.3, time = 2)
			animate(sh, transform = matrix() * 0.9, time = 2)
			animate(sh, transform = matrix(), time = 2)
	animate(dmg, pixel_y = pix_y_end, alpha = final_alpha, time = duration)
	for(var/image/sh in shadows)
		if(!sh || !shadow_data[sh])
			continue
		var/start_y = shadow_data[sh][2]
		animate(sh, pixel_y = start_y + (pix_y_end - pix_y), alpha = shadow_final_alpha, time = duration)
	if(shake)
		spawn(0)
			for(var/i = 0 to 12)
				if(!dmg)
					return
				var/shake_offset = rand(-4, 4)
				dmg.pixel_x += shake_offset
				for(var/image/sh in shadows)
					if(!sh || !shadow_data[sh])
						continue
					sh.pixel_x += shake_offset
				sleep(1)
			if(!dmg)
				return
			dmg.pixel_x = pix_x
			for(var/image/sh in shadows)
				if(!sh || !shadow_data[sh])
					continue
				sh.pixel_x = shadow_data[sh][1]
	sleep(duration)
	del(dmg)
	for(var/image/sh in shadows)
		del(sh)
	if(target in active_damage_texts)
		active_damage_texts[target] -= 1
		if(active_damage_texts[target] <= 0)
			active_damage_texts.Remove(target)

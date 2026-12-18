/world/New()
	..()
	earth_dragonballs = list(0, 0, 0, 0, 0, 0, 0)
	namek_dragonballs = list(0, 0, 0, 0, 0, 0, 0)
	RestoreDragonballs("Earth")
	RestoreDragonballs("Namek")
	if(fexists("ServerSaving/Reports.sav"))
		var/savefile/F = new("ServerSaving/Reports.sav")
		F["reports"] >> reports
	if(fexists("ServerSaving/MuteList.sav"))
		var/savefile/F = new("ServerSaving/MuteList.sav")
		F["MuteList"] >> MuteList
	if(fexists("ServerSaving/MuteListKey.sav"))
		var/savefile/F = new("ServerSaving/MuteListKey.sav")
		F["MuteListKey"] >> MuteListKey
	if(fexists("ServerSaving/JailList.sav"))
		var/savefile/F = new("ServerSaving/JailList.sav")
		F["JailList"] >> JailList
	if(fexists("ServerSaving/ScoreboardArena.sav"))
		var/savefile/F = new("ServerSaving/ScoreboardArena.sav")
		F["scoreboard"] >> scoreboard
	Load_Guilds()
	InitializeArenas()
	world.Export("http://dragonballzunion.eu/update_status.php?status=online&players=[length(logged_in_players)]&name=DBZ Union&names=[url_encode(GetPlayerNames())]")
/world/Del()
	..()
	var/savefile/r = new("ServerSaving/Reports.sav")
	r["reports"] << reports
	var/savefile/F = new("ServerSaving/MuteList.sav")
	F["MuteList"] << MuteList
	var/savefile/g = new("ServerSaving/MuteListKey.sav")
	g["MuteListKey"] << MuteListKey
	var/savefile/j = new("ServerSaving/JailList.sav")
	j["JailList"] << JailList
	var/savefile/M = new("ServerSaving/ScoreboardArena.sav")
	M["scoreboard"] << scoreboard
	Save_Guilds()
/world/Topic(T, Addr, Master, Keys)
	if(T == "player")
		return "Players online: [logged_in_players.len]"
	if(T == "who")
		var/whoMsg = WhoOnline()
		return whoMsg
	if(T == "admin")
		var/has_admin = 0
		for(var/mob/Player/M in logged_in_players)
			if(M.admin)
				M.AddChatMessage("Someone needs admin assist on discord!")
				has_admin = 1
		if(!has_admin)
			return "**There are no admins online!**"
		return null
	..()
/world/New()
	..()
	WaitUntilNextHour()
/world/Tick()
	..()
	if(world.time - last_enter_cooldown_update >= enter_cooldown_interval)
		for(var/mob/Player/m in players_with_enter_cooldowns.Copy())
			if(!m.UpdateEnterCooldown())
				players_with_enter_cooldowns -= m
		last_enter_cooldown_update = world.time
/world/Tick()
	..()
	if(world.time - last_monster_aggro_check >= MONSTER_AGGRO_RATE)
		last_monster_aggro_check = world.time
		ProcessMonsterAggro()
	if(world.time - last_ai_tick >= AI_TICK_RATE)
		last_ai_tick = world.time
		ProcessActiveMonsters()
	if(world.time - last_respawn_check >= 50)
		last_respawn_check = world.time
		ProcessRespawnQueue()
/world/Tick()
	..()
	if(world.time - last_cooldown_update >= update_interval)
		for(var/mob/Player/m in players_with_cooldowns)
			if(!m.UpdateAllCooldowns())
				players_with_cooldowns -= m
		last_cooldown_update = world.time

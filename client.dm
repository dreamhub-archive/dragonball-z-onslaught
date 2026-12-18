/client/Topic(href, href_list)
	..()
	var/m = mob
	if(href_list["command"] == "BrowseGuide")
		m:CenterWindow("Browser", 550, 550)
		m << browse('Guide.html', "window=Browser")
/client/verb/GuildAction(cmd as text)
	set hidden = 1
	set instant = 1
	var/mob/Player/Guild/m = usr
	var/mob/Player/GuildAdmin/c = usr
	switch(cmd)
		if("GuildMembers")
			m.Guild_Members()
		if("LeaveGuild")
			m.Leave_Guild()
		if("GuildRecruit")
			c.Guild_Recruit()
		if("GuildDecruit")
			c.Guild_Decruit()
		if("RankMember")
			c.Rank_Member()
/client/verb/keyup(key as text)
	set hidden = 1
	set instant = 1
	ReleaseKey(lowertext(key))
/client/verb/ItemVerb(target as obj, action as text)
	set hidden = 1
	set instant = 1
	var/calling_proc = "VERB_[action]"
	if(target && hascall(target, calling_proc))
		call(target, calling_proc)()
/client/verb/CasinoVerb(ref_string as text)
	set hidden = 1
	set instant = 1
	var/item = locate(ref_string)
	if(!item)
		return
	if(istype(item, /obj/Casino_Items))
		item:DblClick()
/client/verb/GuildVerb(ref_string as text, ref_shop as text)
	set hidden = 1
	set instant = 1
	var/item = locate(ref_string)
	if(item && istype(item, /obj/Items/Guild_Objects/Guild_Unapproved))
		var/obj/Items/Guild_Objects/Guild_Unapproved/cl = item
		cl.GuildBuy(ref_shop)
/client/verb/ShopVerb(ref_string as text, ref_shop as text)
	set hidden = 1
	set instant = 1
	var/item = locate(ref_string)
	if(item && istype(item, /obj/Clothing))
		var/obj/Clothing/cl = item
		cl.VERB_Buy(ref_shop)
/client/verb/SpaceShipVerb(ref_string as text)
	set hidden = 1
	set instant = 1
	var/item = locate(ref_string)
	if(item && istype(item, /obj/Planets))
		var/obj/Planets/cl = item
		cl.VERB_Travel()
/client/Command(cmd as null)
	var/mob/Player/P = usr
	if(!istype(P, /mob/Player))
		return
	if(cmd && copytext(cmd, 1, 6) == ".key_")
		var/key = copytext(cmd, 6)
		var/all_commands = P.GetAllCommandsWithKeys()
		for(var/command in all_commands)
			var/assigned_key = all_commands[command]
			if(lowertext(assigned_key) == lowertext(key))
				var/proc_name = replacetext(command, " ", "_")
				if(hascall(P, proc_name))
					if(command in list("North", "South", "East", "West"))
						call(P, proc_name)(key)
					else call(P, proc_name)()
				return
	if(hascall(src, cmd))
		return ..()
	world.log << "<span style='color:red'>This command does not exist!</span>"
/client/proc/PushKey(dir, key)
	set instant = 1
	var/mob/Player/m = mob
	key = lowertext(key)
	if(!keys_state[key] || keys_state[key]["state"] == 0)
		keys_state[key] = list("dir" = dir, "state" = 1, "time" = world.time)
		last_key_press_time = world.time
		m.current_dir = dir
		if(!m.movement_loop_active)
			m.last_movement_time = world.time
			m.StartMovementLoop()
/client/proc/ReleaseKey(key)
	set instant = 1
	var/mob/Player/m = mob
	if(!key)
		return
	key = lowertext(key)
	if(!(key in keys_state) || !islist(keys_state[key]))
		return
	if(keys_state[key]["state"] == 1)
		keys_state[key]["state"] = 0
		if(keys_state[key]["time"] == last_key_press_time)
			m.current_dir = null
			last_key_press_time = 0
			var/best_time = -1
			for(var/k in keys_state)
				var/info = keys_state[k]
				if(islist(info) && info["state"] == 1 && info["time"] > best_time)
					best_time = info["time"]
					m.current_dir = info["dir"]
					last_key_press_time = best_time
			if(!m.current_dir)
				m.movement_loop_active = 0
/client/New()
	winset(src, "MainWindow", "is-maximized=false")
	winshow(src, "MainWindow.map", 1)
	winshow(src, "MainWindow.creationChild", 1)
	winshow(src, "childPlayerCreation", 0)
	winshow(src, "MainWindow.afkButton", 0)
	winshow(src, "MainWindow.questBookChild", 0)
	winshow(src, "MainWindow.npcWindowChild", 0)
	winshow(src, "MainWindow.bagChild", 0)
	winshow(src, "MainWindow.shopChild", 0)
	winshow(src, "MainWindow.reportButton", 0)
	winshow(src, "MainWindow.kingyammachild", 0)
	winshow(src, "MainWindow.chatChild", 0)
	winshow(src, "guildWindow", 0)
	winshow(src, "dropzenni", 0)
	winshow(src, "pmoptions", 0)
	winshow(src, "createWindow", 0)
	winshow(src, "arenaWindow", 0)
	winshow(src, "playerInfo", 0)
	winshow(src, "guildCreation", 0)
	winshow(src, "characterSheet", 0)
	winshow(src, "techTree", 0)
	winshow(src, "techupdate", 0)
	winshow(src, "macrosWindow", 0)
	winshow(src, "MainWindow.hudChild", 0)
	winshow(src, "MainWindow.otherhudWindowChild", 0)
	winshow(src, "Browser", 0)
	winshow(src, "compass", 0)
	winshow(src, "MainWindow.terminalChild", 0)
	check_byond_version(src)
	if(address)
		if(ClientIP[address] && ClientIP[address] > 0)
			ClientIP[address]++
			if(ClientIP[address] > max_ip_allowed)
				world.log << "<font color=red>You are already logged into this game on another key"
				del(src)
				return
				return
		else ClientIP[address] = 1
	if(copytext(key, 1, 7) == "Guest-")
		world.log << "<font color=red>Guest logins are currently restricted, please log in under a valid key"
	..()
/client/Del()
	if(address && ClientIP[address])
		ClientIP[address]--
		if(ClientIP[address] <= 0)
			ClientIP -= address
	..()
/client/Topic(href, href_list)
	..()
	if(usr != mob)
		return
	var/mob/Player/m = mob
	if(href_list["action"] == "set_active_quest" && href_list["quest_id"])
		if(href_list["quest_id"] == "none")
			m.active_quest_id = null
			for(var/quest_id in m.quests)
				var/datum/Quest/Q = m.quests[quest_id]
				if(Q && Q.quest_state != "Complete")
					m.active_quest_id = quest_id
					break
			winset(m, "MainWindow.map", "focus=true")
		else m.active_quest_id = href_list["quest_id"]
		m.UpdateQuestBrowser()
		return
/client/Topic(href, href_list)
	..()
	if(usr != mob)
		return
	var/mob/Player/P = usr
	var/cmd = href_list["command"]
	if(cmd == "CloseNPC")
		P.CloseNPCwindow()
		return
	if(cmd == "KingKaiVisit")
		P.CloseNPCwindow()
		P.KingKaiVisit()
		return
	if(cmd == "GrandKaiVisit")
		P.CloseNPCwindow()
		P.GrandKaiVisit()
		return
/client/Topic(href, href_list)
	..()
	if(usr != mob)
		return
	var/mob/Player/P = usr
	if(href_list["action"] == "SaveBagTab")
		if(href_list["tab"])
			P.lastBagTab = href_list["tab"]
		return
/client/Topic(href, href_list)
	..()
	var/mob/Player/P = usr
	if(usr != mob)
		return
	var/cmd = href_list["command"]
	if(cmd == "NavButtonPress")
		var/nav_id = href_list["nav_id"]
		if(nav_id in list("kiMenu", "meleeMenu", "defMenu"))
			P.active_tree = nav_id
			P.ShowTechTreeWindowHUD()
		return
/client/Topic(href, href_list)
	..()
	var/mob/Player/P = usr
	if(usr != mob)
		return
	var/cmd = href_list["command"]
	if(cmd == "NavButtonPress")
		var/nav_id = href_list["nav_id"]
		if(nav_id in list("kiMenu", "meleeMenu", "defMenu"))
			P.active_tree = nav_id
			P.ShowTechTreeWindowHUD()
	else if(cmd == "SkillSlotPress")
		var/slot_index = text2num(href_list["slot_index"])
		P.SkillSlotPress(slot_index)
	else if(cmd == "UpdateTech")
		var/type = href_list["type"]
		var/cost = text2num(href_list["cost"])
		var/obj/Technique/T = P.learnedTechniques[type]
		if(T)
			if(P.techniquePoints < cost)
				return
			if(T.updateLevel < 5)
				T.updateLevel++
				P.techniquePoints -= cost
				updateChecks(T, T.updateLevel, P)
				P.ShowTechUpdateWindowHUD(T.name, T.icon, T.icon_state, T.learncost, T.updateTxT, T.updateLevel, type)
		else
			var/technique_type = text2path("/obj/Technique/[type]")
			var/obj/Technique/tch = new technique_type
			if(P.techniquePoints < cost)
				return
			tch.updateLevel = 1
			P.techniquePoints -= cost
			Learn_Technique(P, tch, type)
			P.ShowTechUpdateWindowHUD(tch.name, tch.icon, tch.icon_state, tch.learncost, tch.updateTxT, tch.updateLevel, type)
	else if(cmd == "CloseTechUpdate")
		P.HideTechUpdateWindowHUD()
/client/North()
	var/m = mob
	winset(src, "MainWindow.map", "focus=true")
	if(m:is_thrown || m:dazed)
		return
	if(m:dashing)
		walk(m, 1)
		return
	if(m:poweruping)
		Handle_Direction_Input(m, "North")
	else if(m:resting)
		Handle_Rest_Direction_Input(m, "North")
	else if(m:confused)
		step(m, 2)
	else ..()
/client/South()
	var/m = mob
	winset(src, "MainWindow.map", "focus=true")
	if(m:is_thrown || m:dazed)
		return
	if(m:dashing)
		walk(m, 2)
		return
	if(m:poweruping)
		Handle_Direction_Input(m, "South")
	else if(m:resting)
		Handle_Rest_Direction_Input(m, "South")
	else if(m:confused)
		step(m, 1)
	else ..()
/client/West()
	var/m = mob
	winset(src, "MainWindow.map", "focus=true")
	if(m:is_thrown || m:dazed)
		return
	if(m:dashing)
		walk(m, 8)
		return
	if(m:poweruping)
		Handle_Direction_Input(m, "West")
	else if(m:resting)
		Handle_Rest_Direction_Input(m, "West")
	else if(m:confused)
		step(m, 4)
	else ..()
/client/East()
	var/m = mob
	winset(src, "MainWindow.map", "focus=true")
	if(m:is_thrown || m:dazed)
		return
	if(m:dashing)
		walk(m, 4)
		return
	if(m:poweruping)
		Handle_Direction_Input(m, "East")
	else if(m:resting)
		Handle_Rest_Direction_Input(m, "East")
	else if(m:confused)
		step(m, 8)
	else ..()
/client/Topic(href, href_list)
	..()
	var/P = usr
	if(usr != mob)
		return
	if(href_list["action"] == "dropzenni")
		var/amount = text2num(href_list["amount"])
		amount = round(amount)
		if(!amount || amount < 10)
			return
		if(P:zenni < amount)
			return
		var/obj/zenni_Bag/zenni_Pouch/G = new(P:loc)
		G.amount = amount
		G.icon_state = amount > 9999 ? "Zenni3" : amount > 1499 ? "Zenni2" : "Zenni1"
		P:zenni -= amount
		winshow(P, "dropzenni", 0)
		view(P) << "[P] drops [cn(amount)] zenni"
		return
/client/Topic(href, href_list)
	..()
	var/mob/Player/P = usr
	if(usr != mob)
		return
	switch(href_list["action"])
		if("togglePM")
			P.PM = !P.PM
			P.RefreshPMOptions()
			return
		if("block")
			var/key = href_list["target"]
			if(key && !(key in P.BlockList))
				P.BlockList += key
				P.RefreshPMOptions()
			return
		if("unblock")
			var/key = href_list["target"]
			if(key in P.BlockList)
				P.BlockList -= key
				P.RefreshPMOptions()
			return

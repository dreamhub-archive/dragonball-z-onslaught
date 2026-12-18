/mob/proc/Check_Admin(rank)
	switch(rank)
		if("Owner")
			verbs += typesof(/mob/Game_Helper/verb)
			verbs += typesof(/mob/Owner/verb)
			winset(src, "menu.Admin", "is-disabled=false")
		if("Game Helper")
			verbs += typesof(/mob/Game_Helper/verb)
			verbs -= typesof(/mob/Owner/verb)
			winset(src, "menu.Admin", "is-disabled=false")
		if("Non-Admin")
			verbs -= typesof(/mob/Game_Helper/verb)
			verbs -= typesof(/mob/Owner/verb)
			winset(src, "menu.Admin", "is-disabled=true")
/mob/proc/Convert_Emoticons_To_Icons(msg)
	for(var/shortcut in emojis)
		var/emoji = emojis[shortcut]["char"]
		var/pattern = EscapeRegex(shortcut)
		var/regex/R = new("(?<!\\w)" + pattern + "(?!\\w)", "g")
		msg = R.Replace(msg, emoji)
	return msg
/mob/proc/Crystals()
	if(prob(5))
		AddCrystal(/obj/Items/Crystals/KiCrystal, "Ki Crystal")
	if(prob(5))
		AddCrystal(/obj/Items/Crystals/StaminaCrystal, "Stamina Crystal")
	if(prob(3))
		AddCrystal(/obj/Items/Crystals/ZenniCrystal, "Zenni Crystal")
	if(prob(1))
		AddCrystal(/obj/Items/Crystals/ExpCrystal, "Exp Crystal")
	if(prob(1))
		AddCrystal(/obj/Items/Crystals/SenzuBean, "Senzu Bean")
/mob/proc/AddCrystal(type, name)
	var/mob/Player/m = src
	m.AddGameLog("<font color=yellow>You find: [name]")
	for(var/obj/Items/I in m.contents)
		if(istype(I, type))
			I.Amount++
			m.UpdateItemAmount(I)
			return
	var/NewCrystal = new type
	NewCrystal:Amount = 1
	m.contents += NewCrystal
	m.UpdateItem(NewCrystal)
/mob/proc/DeadSystem(mob/Target as mob)
	if(Target.powerlevel > 0 || Target.dead)
		return
	if(istype(Target, /mob/Player))
		handle_player_death(Target)
	else if(istype(Target, /mob/Monsters))
		var/mob/Monsters/defender = Target
		if(defender.myName == "Dummy")
			return
		if(defender.current_form < defender.max_forms)
			defender.current_form++
			defender.TransformStage(defender.current_form)
			return
		if(istype(src, /mob/Player))
			var/mob/attacker = src
			CheckQuestProgressForKill(attacker, defender)
			attacker.Crystals()
		handle_monster_death(defender)
		Schedule_Respawn(defender)
/mob/proc/handle_player_death(mob/Player/Target as mob)
	Target.loc = locate(9, 5, 2)
	Target.dead = 1
	Target.powerlevel = 0
	Target.ki = 0
	Target.stamina = 0
	Target.questzone = 0
	Target.safezone = 0
	Target.Frozen = 0
	Target.zenni = 0
	Target.overlays += /obj/overlay/halo
	winshow(Target, "npcWindowChild", 0)
	if(inguild_base.Find(src))
		inguild_base -= src
	var/moneysteal = round(Target.zenni / 2)
	var/expgain = round(Target.maxexp / 2)
	if(istype(src, /mob/Player))
		if(Target.arena)
			GetArenaOut(src)
			return
		if(Target != src)
			var/mob/Player/m = src
			m.zenni += moneysteal
			m.exp += expgain
			m.AddGameLog("<font color='white'>Battle Info:<br><tt>- - - - - - - - <br><font color='#FF5555'><b>[Target.myName]</b><br><font color='#DDA0DD'>Exp + [cn_short(expgain)]<br><font color='#FFFF88'>Zenni + [cn_short(moneysteal)]<br><font color='white'><tt>- - - - - - - - ")
			show_damage(m, "Exp + [cn_short(expgain)]", "#DDA0DD", "Calibri", 3, 160, -70, 30, 15, 5, m.client, 1, 0)
			show_damage(m, "Zenni + [cn_short(moneysteal)]", "#FFFF88", "Calibri", 3, 160, -70, 0, 15, 5, m.client, 1, 0)
			Target.zenni = 0
			m.UpdateHud()
			m.Level_Up()
			for(var/mob/Player/g in logged_in_players)
				g.AddChatMessage("<font color=green>[Target.myName]</font color><font color=white> was </font color> <font color=red>killed</font color><font color=white> by </font color><font color=red>[myName]</font color>")
		else
			for(var/mob/Player/g in logged_in_players)
				g.AddChatMessage("<font color=green>[Target.myName]</font color><font color=white> has</font color> <font color=red>killed</font color> <font color=purple>himself</font color>")
	else
		for(var/mob/Player/g in logged_in_players)
			g.AddChatMessage("<font color=green>[Target.myName]</font color> <font color=white>was </font color><font color=red>killed<font color=white> by <font color=red>[myName]</font color>")
/mob/proc/handle_monster_death(Target as mob)
	if(istype(src, /mob/Player))
		var/mob/Player/m = src
		var/exp_gain = calculate_experience(m, Target)
		for(var/obj/Items/Guild_Objects/Guild_Approved/G in guild_objects)
			if(G.name == m.guildname && G.guild_owned)
				exp_gain *= 1.1
				break
		m.exp += exp_gain
		m.zenni += Target:zenni
		show_damage(m, "Exp + [cn_short(exp_gain)]", "#DDA0DD", "Calibri", 3, 160, -70, 30, 15, 5, m.client, 1, 0)
		show_damage(m, "Zenni + [cn_short(Target:zenni)]", "#FFFF88", "Calibri", 3, 160, -70, 0, 15, 5, m.client, 1, 0)
		m.SagaKills(Target, exp_gain)
		m.AddGameLog("<font color='white'>Battle Info:<br><tt>- - - - - - - - <br><font color='#FF5555'><b>[Target:myName]</b><br><font color='#DDA0DD'>Exp + [cn_short(exp_gain)]<br><font color='#FFFF88'>Zenni + [cn_short(Target:zenni)]<br><font color='white'><tt>- - - - - - - - ")
		m.UpdateHud()
		m.Level_Up()
/mob/proc/RefreshGuildPanel()
	set hidden = 1
	var/html
	var/mob/Player/m = src
	if(!m.guildname || m.guildname == "N/A")
		return
	var/obj/Items/Guild_Objects/Guild_Approved/G = null
	for(var/obj/Items/Guild_Objects/Guild_Approved/GuildObj in guild_objects)
		if(GuildObj.name == m.guildname)
			G = GuildObj
			break
	if(!G)
		m.AddGameLog("<font color=red>Your guild does not exist.")
		return
	var/isOnline = (m in logged_in_players) ? "green" : "red"
	html = "\n            <html>\n            <head>\n                <meta charset='UTF-8'>\n                <style>\n                    body {\n                        margin: 0;\n                        padding: 0;\n                        background: linear-gradient(to bottom, #0c0f17, #121b29);\n                        color: #e5e5e5;\n                        font-family: 'Segoe UI', 'Verdana', sans-serif;\n                        font-size: 12px;\n                    }\n                    .header-container {\n                        background: linear-gradient(to right, #1c8899, #06505c);\n                        color: #c2be4e;\n                        text-align: center;\n                        padding: 8px 0;\n                        font-size: 18px;\n                        font-weight: bold;\n                        letter-spacing: 1px;\n                        border-bottom: 2px solid #2a3b4d;\n                        box-shadow: 0 0 10px #00f0ffaa;\n                    }\n                    .status-bar {\n                        display: flex;\n                        justify-content: space-around;\n                        background: #1b2230;\n                        margin: 10px auto;\n                        padding: 8px;\n                        border-radius: 8px;\n                        width: 90%;\n                        font-size: 11px;\n                        box-shadow: inset 0 0 6px #00000066;\n                    }\n                    .status-bar span {\n                        color: #00f0ff;\n                        font-weight: bold;\n                        text-shadow: 0 0 3px #00f0ffaa;\n                    }\n                    .status-dot {\n                        display: inline-block;\n                        width: 8px;\n                        height: 8px;\n                        border-radius: 50%;\n                        margin-right: 5px;\n                        vertical-align: middle;\n                    }\n                    .section-title {\n                        margin: 15px 0 10px;\n                        font-size: 13px;\n                        color: #ffcc00;\n                        text-align: center;\n                        font-weight: bold;\n                        text-shadow: 0 0 4px #ffcc0088;\n                    }\n                    .button-grid {\n                        display: grid;\n                        grid-template-columns: repeat(auto-fill, minmax(120px, 1fr));\n                        gap: 8px;\n                        padding: 10px 20px;\n                    }\n                    .guild-btn {\n                        background: linear-gradient(145deg, #0d6efd, #0b5ed7);\n                        border: 1px solid #00f0ff;\n                        border-radius: 6px;\n                        color: white;\n                        padding: 6px 10px;\n                        font-size: 10px;\n                        font-weight: bold;\n                        text-align: center;\n                        text-transform: uppercase;\n                        cursor: pointer;\n                        box-shadow: 0 0 5px #00f0ff66;\n                        transition: all 0.2s ease;\n                    }\n                    .guild-btn:hover {\n                        background: linear-gradient(145deg, #1ea6ff, #178cd1);\n                        transform: scale(1.05);\n                        box-shadow: 0 0 7px #1ea6ff66;\n                    }\n                    .guild-btn:active {\n                        background: #0a53be;\n                        transform: scale(0.95);\n                        box-shadow: 0 0 3px #0a53beaa inset;\n                    }\n                    .chat-box {\n                        width: 90%;\n                        margin: 10px auto;\n                        border: 2px solid #00f0ff55;\n                        border-radius: 8px;\n                        background: #111720;\n                        padding: 8px;\n                        display: flex;\n                        flex-direction: column;\n                        gap: 5px;\n                        max-height: 200px;\n                    }\n                    .chat-messages {\n                        max-height: 150px;\n                        overflow-y: auto;\n                        padding-right: 5px;\n                        font-family: monospace;\n                        font-size: 11px;\n                        color: #e0e0e0;\n                        scrollbar-width: thin;\n                        scrollbar-color: #00f0ff22 transparent;\n                    }\n                    .chat-messages::-webkit-scrollbar-thumb {\n                        background-color: #00f0ff88;\n                        border-radius: 6px;\n                    }\n                    .chat-messages::-webkit-scrollbar-track {\n                        background: transparent;\n                    }\n                    #guildchat_input {\n                        width: 100%;\n                        padding: 5px 8px;\n                        background: #1a1f2b;\n                        color: #e0e0e0;\n                        border: 1px solid #00f0ff;\n                        border-radius: 6px;\n                        font-size: 11px;\n                        font-family: monospace;\n                    }\n                </style>\n            </head>\n            <body onload=\"document.getElementById('guildchat_input').focus(); scrollChatToBottom();\">\n                <div class='header-container'>[G.title]</div>\n                <div class='status-bar'>\n                    <div><span class='status-dot' style='background-color: [isOnline];'></span>Member: <span>[m.name]</span></div>\n                    <div>Rank: <span>[m.guildrank]</span></div>\n                    <div>Members: <span>[length(G.members) + length(G.coleaders) + 1]/[max_guild_members]</span></div>\n                </div>\n                <div class='section-title'>Guild Chat</div>\n                <div class='chat-box'>\n                    <div id='chat_display' class='chat-messages'>\n            "
	for(var/msg in G.guild_chat)
		html += "[msg]<br>"
	html += "\n                    </div>\n                    <input type='text' id='guildchat_input' onkeydown='if(event.key === \"Enter\") sendGuildChat();' placeholder='Type your message...' />\n                </div>\n                <script>\n                    function sendGuildChat() {\n                        var input = document.getElementById('guildchat_input');\n                        var msg = input.value;\n                        if(msg.trim().length > 0) {\n\n                            window.location.href = `byond://winset?id=;command=GuildChat \"${msg.replace(/\"/msg, \"'\")}\"`;\n                            input.value = \"\";\n                        }\n                    }\n                    function updateGuildChat(v) {\n\t\t\t\t\t\tdocument.getElementById('chat_display').innerHTML = v;\n\t\t\t\t\t\tscrollChatToBottom();\n\t\t\t\t\t}\n\n                    function scrollChatToBottom() {\n                        var chatBox = document.getElementById('chat_display');\n                        chatBox.scrollTop = chatBox.scrollHeight;\n                    }\n                </script>\n            "
	if(m.guildrank in list("Member", "Co-Leader", "Leader"))
		html += "\n                <div class='section-title'>Guild Actions</div>\n                <div class='button-grid'>\n                    <a href='byond://winset?id=;command=GuildAction GuildMembers' class='guild-btn'>Guild Members</a>\n                    <a href='byond://winset?id=;command=GuildAction LeaveGuild' class='guild-btn'>Leave Guild</a>\n                </div>\n                "
	if(m.guildrank in list("Co-Leader", "Leader"))
		html += "\n                <div class='section-title'>Guild Management</div>\n                <div class='button-grid'>\n                    <a href='byond://winset?id=;command=GuildAction GuildRecruit' class='guild-btn'>Recruit</a>\n                    <a href='byond://winset?id=;command=GuildAction GuildDecruit' class='guild-btn'>Decruit</a>\n                    <a href='byond://winset?id=;command=GuildAction RankMember' class='guild-btn'>Rank Member</a>\n                </div>\n                "
	html += "</body></html>"
	m << browse(html, "window=guildBrowser")
/mob/proc/Indicator_LvLup()
	set waitfor = 0
	underlays += /obj/Indicators/Levelup
	sleep(13)
	if(src)
		underlays -= /obj/Indicators/Levelup
/mob/proc/Confuse()
	set waitfor = 0
	if(!src)
		return
	if(!confused)
		confuse_visual = new/obj/ConfuseEffect()
		vis_contents += confuse_visual
		confused = 1
		sleep(8)
		if(src && confuse_visual)
			vis_contents -= confuse_visual
			del(confuse_visual)
			confused = 0
/mob/proc/Daze()
	set waitfor = 0
	if(!src)
		return
	if(!dazed)
		daze_visual = new/obj/DazeEffect()
		vis_contents += daze_visual
		dazed = 1
		sleep(8)
		if(src && daze_visual)
			vis_contents -= daze_visual
			dazed = 0
			del(daze_visual)
/mob/proc/ThrownState(direction, distance, throw_speed)
	set waitfor = 0
	is_thrown = 1
	var/steps = 0
	var/old_speed = speed
	speed = 7
	walk(src, direction, 0, 0)
	dir = direction
	while(steps < distance)
		var/next_tile = get_step(src, direction)
		if(!next_tile)
			break
		if(next_tile:density || Check_Density(next_tile))
			Daze()
			break
		steps++
		step(src, direction)
		sleep(throw_speed)
	walk(src, 0)
	is_thrown = 0
	speed = old_speed
/mob/Game_Helper/verb/View_Reports()
	set category = "Admin"
	var/html
	html = "\n\t\t\t\t<html>\n\t\t\t\t<head>\n\t\t\t\t\t<meta charset='UTF-8'>\n\t\t\t\t\t<style>\n\t\t\t\t\t\t@import url('https://fonts.googleapis.com/css2?family=Orbitron:wght@500;700&display=swap');\n\n\t\t\t\t\t\tbody {\n\t\t\t\t\t\t\tbackground: linear-gradient(to bottom, #0c0f17, #121b29);\n\t\t\t\t\t\t\tcolor: #e0e0e0;\n\t\t\t\t\t\t\tfont-family: 'Orbitron', sans-serif;\n\t\t\t\t\t\t\tmargin: 0;\n\t\t\t\t\t\t\tpadding: 16px;\n\t\t\t\t\t\t\tfont-size: 15px;\n\t\t\t\t\t\t}\n\t\t\t\t\t\th1 {\n\t\t\t\t\t\t\tfont-size: 16px;\n\t\t\t\t\t\t\tcolor: #00eaff;\n\t\t\t\t\t\t\ttext-align: center;\n\t\t\t\t\t\t\ttext-shadow: 0 0 4px #00eaff88;\n\t\t\t\t\t\t\tmargin-bottom: 8px;\n\t\t\t\t\t\t}\n\t\t\t\t\t\t.report-entry {\n\t\t\t\t\t\t\tbackground-color: #111720;\n\t\t\t\t\t\t\tborder: 1px solid #00eaff33;\n\t\t\t\t\t\t\tborder-left: 3px solid #00eaff;\n\t\t\t\t\t\t\tborder-radius: 8px;\n\t\t\t\t\t\t\tpadding: 10px;\n\t\t\t\t\t\t\tmargin-bottom: 12px;\n\t\t\t\t\t\t\tbox-shadow: 0 0 6px #00eaff22;\n\t\t\t\t\t\t\ttransition: transform 0.15s ease;\n\t\t\t\t\t\t\tfont-size: 11px;\n\t\t\t\t\t\t}\n\t\t\t\t\t\t.report-entry:hover {\n\t\t\t\t\t\t\ttransform: scale(1.01);\n\t\t\t\t\t\t}\n\t\t\t\t\t\t.report-entry b {\n\t\t\t\t\t\t\tcolor: #ffa000;\n\t\t\t\t\t\t}\n\t\t\t\t\t\t.report-entry u {\n\t\t\t\t\t\t\tcolor: #ffffff;\n\t\t\t\t\t\t}\n\t\t\t\t\t\t.empty {\n\t\t\t\t\t\t\ttext-align: center;\n\t\t\t\t\t\t\tfont-size: 14px;\n\t\t\t\t\t\t\tcolor: #aaa;\n\t\t\t\t\t\t\tpadding: 12px;\n\t\t\t\t\t\t}\n\t\t\t\t\t\t.timestamp {\n\t\t\t\t\t\t\ttext-align: center;\n\t\t\t\t\t\t\tmargin-top: 15px;\n\t\t\t\t\t\t\tcolor: #888;\n\t\t\t\t\t\t\tfont-size: 13px;\n\t\t\t\t\t\t}\n\t\t\t\t\t\thr {\n\t\t\t\t\t\t\tborder: none;\n\t\t\t\t\t\t\tborder-top: 1px solid #00eaff22;\n\t\t\t\t\t\t\tmargin: 16px 0;\n\t\t\t\t\t\t}\n\t\t\t\t\t</style>\n\t\t\t\t</head>\n\t\t\t\t<body>\n\t\t\t\t<h1>📑 Reports Overvi ew</h1>\n\t\t\t\t<hr>\n\t\t\t\t"
	if(length(reports))
		for(var/r in reports)
			html += "<div class='report-entry'>📝 [r]</div>"
	else html += "<div class='empty'>✅ No active reports. Peaceful times. 🕊️</div>"
	html += "<div class='timestamp'>🕒 Current Time: <b>[Clock()]</b></div>"
	html += "</body></html>"
	usr << browse(html, "window=who,size=600x600")
/mob/Game_Helper/verb/Reboot()
	set category = "Admin"
	switch(input("Are you sure you want to reboot the server?", "Reboot Server", text) in list("Yes", "No"))
		if("Yes")
			var/announcementtxt = ""
			announcementtxt += "<b><font color=#FFCC15>-----------------------------------------------------------------</font><br>"
			announcementtxt += "<font color=green><b>Announce by [usr] [admin ? "[usr.admin_tag] " : ""]:</b><br>"
			announcementtxt += "<font color=#FFFC17>The server will be rebooted in 10 seconds. Make sure to save!<br>"
			announcementtxt += "<b><font color=#FFCC15>-----------------------------------------------------------------</font>"
			for(var/mob/Player/g in logged_in_players)
				g.AddChatMessage(announcementtxt)
			sleep(100)
			world.Reboot()
		if("No")
			usr << "Ok!"
/mob/Game_Helper/verb/Announce(msg as message)
	set desc = "What would you like to Announce to the world?"
	set category = "Admin"
	if(!msg)
		return
	var/announcementtxt = ""
	announcementtxt += "<b><font color=white>----------------------------------------------</font><br>"
	announcementtxt += "<font color=green><b>Announce by [usr] [admin ? "[usr.admin_tag] " : ""]:</b><br>"
	announcementtxt += "<font color=white><b><font size=1>[msg]</font><br>"
	announcementtxt += "<b><font color=white>----------------------------------------------</font><br>"
	for(var/mob/Player/g in logged_in_players)
		g.AddChatMessage(announcementtxt)
/mob/Game_Helper/verb/Warn_Player()
	set category = "Admin"
	var/warning
	var/players = list()
	for(var/mob/Player/M in logged_in_players)
		players += M
	var/mob/Player/M = input("Who would you like to warn?\n- Note: They will be the only person seeing the warning", "Warn Player") as null|anything in players
	if(!M)
		return
	warning = input("Input your warning to [M]\n- Note: They will be the only person seeing the warning", "Warn Player") as text|null
	if(!warning)
		return
	M.AddChatMessage("<font color=red><small>Warning: </font color>[html_encode(warning)] ; from [usr]")
/mob/Game_Helper/verb/Watch()
	set category = "Admin"
	var/mob/Player/m = usr
	var/players = list()
	if(!usr.watching)
		usr.watching = 1
		for(var/mob/Player/M in logged_in_players)
			players += M
		var/M = input("Who would you like to watch", "Watch player") as null|anything in players
		if(M)
			client.eye = M
			m.AddGameLog("You're watching [M]!")
			client.perspective = 255
	else
		usr.watching = 0
		client.eye = usr
		m.AddGameLog("You're done watching!")
/mob/Game_Helper/verb/Mute()
	set category = "Admin"
	var/mob/Player/m = usr
	var/onlinePlayers = list()
	for(var/mob/Player/M in logged_in_players)
		if(M.client)
			onlinePlayers += M
	var/mob/Player/M = input("Who would you like to Mute?", "Mute Player") as null|anything in onlinePlayers
	if(!M)
		return
	if(M.muted)
		m.AddGameLog("<font color=white>[M] is already muted for [M.mutetime] minutes")
		return
	else
		var/reason = input("Why do you want to mute [M] ([M.key])?", "Mute [M] ([M.key])") as text|null
		if(!reason)
			reason = "no reason"
		var/time = input("How many minutes would you like to mute [M] ([M.key]) for?\n- You cannot mute over 500 minutes\n- You cannot mute lower than 1\n- Enter 0 to exit [M]'s punishment", "Time (In Minutes)") as num|null
		if(!time)
			return
		if(time >= 500)
			time = 500
		if(time <= 0)
			return
		time = round(time)
		M.muted = 1
		M.mutereason = "[reason]; Muted by [usr.key]; Original Time: [time] Minutes"
		M.mutetime = time
		M.Mute_Timer()
		if(!MuteList)
			MuteList = list()
		MuteList += M.client.address
		MuteListKey += M.key
		for(var/mob/Player/g in logged_in_players)
			g.AddChatMessage("[alert] [M] ([M.key]) has been muted by [usr] for [time] minutes for [reason]")
/mob/Game_Helper/verb/ViewMutes()
	set category = "Admin"
	var/html = "<font size=3><b>Mutes: </b></font size>\n\t\t\t\t<hr>\n\t\t\t\t<font color=black>\n\t\t\t\t<font size=2>"
	if(length(MuteList))
		for(var/r in MuteList)
			html += "[r] - list<br><br>"
	else html += "<br><b>No MutesList</b>"
	if(length(MuteListKey))
		for(var/r in MuteListKey)
			html += "[r] - key<br><br>"
	else html += "<br><b>No MuteListKey</b>"
	html += "<br>---------------------------<br><br><b><u>Current Time</u>:  [Clock()]</b>"
	usr << browse(html, "window=who,size=550x600")
/mob/Game_Helper/verb/UnMute()
	set category = "Admin"
	var/mob/Player/m = usr
	var/onlinePlayers = list()
	for(var/mob/Player/M in logged_in_players)
		if(M.client && M.muted)
			onlinePlayers += M
	var/mob/M = input("Who would you like to Unmute?", "Unmute Player") as null|anything in onlinePlayers
	if(!M)
		return
	if(M.muted || M.mutetime)
		MuteList -= M.client.address
		MuteListKey -= M.key
		M.muted = 0
		M.mutetime = 0
		M.mutereason = null
		for(var/mob/Player/g in logged_in_players)
			g.AddChatMessage("[alert] [M] ([M.key]) has been un-muted by [usr]")
	else
		m.AddGameLog("<font color=red>They don't appear to be muted")
		return
/mob/Game_Helper/verb/Jail()
	set category = "Admin"
	var/mob/Player/m = usr
	var/onlinePlayers = list()
	for(var/mob/Player/M in logged_in_players)
		if(M.client)
			onlinePlayers += M
	var/mob/Player/M = input("Who would you like to Jail?", "Mute Player") as null|anything in onlinePlayers
	if(!M)
		return
	if(M.jailed)
		m.AddGameLog("<font color=white>[M] is already jailed for [M.jailtime] minutes")
		return
	else
		var/reason = input("Why do you want to jail [M] ([M.key])?", "Jail [M] ([M.key])") as text|null
		if(!reason)
			reason = "no reason"
		var/time = input("How many minutes would you like to jail [M] ([M.key]) for?\n- You cannot jail over 500 minutes\n- You cannot mute lower than 1\n- Enter 0 to exit [M]'s punishment", "Time (In Minutes)") as num|null
		if(!time)
			return
		if(time >= 500)
			time = 500
		if(time <= 0)
			return
		time = round(time)
		M.jailed = 1
		M.questzone = 0
		M.planet = "Earth"
		M.dead = 0
		M.safezone = 1
		M.jailreason = "[reason]; Muted by [usr.key]; Original Time: [time] Minutes"
		M.jailtime = time
		M.Jail_Timer()
		switch(rand(1, 3))
			if(1)
				M.loc = locate(244, 79, 5)
			if(2)
				M.loc = locate(252, 79, 5)
			if(3)
				M.loc = locate(260, 79, 5)
		if(!JailList)
			JailList = list()
		JailList += M.client.address
		for(var/mob/Player/g in logged_in_players)
			g.AddChatMessage("[alert] [M] ([M.key]) has been jailed by [usr] for [time] minutes for [reason]")
/mob/Game_Helper/verb/UnJail()
	set category = "Admin"
	var/mob/Player/m = usr
	var/onlinePlayers = list()
	for(var/mob/Player/M in logged_in_players)
		if(M.jailed)
			onlinePlayers += M
	var/mob/Player/M = input("Who would you like to Unjail?", "Unjail Player") as null|anything in onlinePlayers
	if(!M)
		return
	if(M.jailed || M.jailtime)
		JailList -= M.client.address
		M.jailed = 0
		M.jailtime = 0
		M.safezone = 0
		M.planet = "Earth"
		M.jailreason = null
		M.loc = locate(187, 210, 1)
		for(var/mob/Player/g in logged_in_players)
			g.AddChatMessage("[alert] [M] ([M.key]) has been un-jailed by [m.myName]")
	else
		m.AddGameLog("<font color=red>They don't appear to be jailed")
		return
/mob/Owner/verb/Teleport()
	set category = "Admin"
	switch(input("What type of Teleport would you like to preform?", "Teleport") in list("Manual Teleport", "Player Teleport", "Cancel"))
		if("Cancel")
			return
		if("Manual Teleport")
			var/x = input("Input X coordinates", "X Coordinates") as num|null
			if(!x)
				return
			var/y = input("Input Y coordinates", "Y Coordinates") as num|null
			if(!y)
				return
			var/z = input("Input Z coordinates", "Z Coordinates") as num|null
			if(!z)
				return
			usr.x = x
			usr.y = y
			usr.z = z
		if("Player Teleport")
			var/people = list()
			for(var/mob/Player/M in logged_in_players)
				people += M
			var/mob/Player/M = input("Who would you like to teleport to?", "Teleport") as null|anything in people
			if(!M)
				return
			usr.x = M.x
			usr.y = M.y
			usr.z = M.z
			M.AddGameLog("[usr] appears infront of you")
/mob/Owner/verb/TeleportToDragonball()
	set category = "Admin"
	var/number
	var/target_db
	var/mob/Player/m = usr
	var/db_type = input("Which Dragonballs do you want to teleport to?", "Dragonball Type") in list("Earth", "Namek")
	number = input("Enter the Dragonball number (1-7):", "Dragonball Number") as num
	if(number < 1 || number > 7)
		m.AddGameLog("Invalid Dragonball number. Please enter a number between 1 and 7.")
		return
	for(var/obj/Items/Dragonballs/DB in world)
		if(DB.db_type == db_type && DB.icon_state == "[number]")
			target_db = DB
			break
	if(target_db)
		m.loc = target_db:loc
		m.AddGameLog("You have been teleported to [db_type] Dragonball [number].")
	else m.AddGameLog("The specified Dragonball could not be found in the world.")
/mob/Owner/verb/CheckIP()
	set category = "Admin"
	var/mob/Player/m = usr
	var/onlinePlayers = list()
	for(var/mob/Player/M in logged_in_players)
		if(M.client)
			onlinePlayers += M
	var/mob/mob2Check = input("Player", "Player") as null|anything in onlinePlayers
	if(!mob2Check)
		return
	m.AddGameLog("<B>Key:</B> [mob2Check.key]")
	m.AddGameLog("<B>IP:</B> [mob2Check.client.address]")
	m.AddGameLog("<B>CID:</B> [mob2Check.client.computer_id]")
/mob/Owner/verb/Make_Admin()
	set category = "Admin"
	var/people = list()
	for(var/mob/Player/M in logged_in_players)
		if(M.client)
			people += M
		if(M.admin)
			people -= M
	var/mob/M = input("Who would you like to bestow Admin to?", "Make Admin") as null|anything in people
	if(!M)
		return
	M.admin_rank = "Game Helper"
	M.admin_tag = "<font color = #0040FF>\[GH\]"
	M.admin = 1
	M.Check_Admin("Game Helper")
	for(var/mob/Player/g in logged_in_players)
		g.AddChatMessage("<font color = #FFFC17>[M] ([M.key]) has been granted Game Helper powers")
/mob/Owner/verb/Strip_Admin()
	set category = "Admin"
	var/Admins = list()
	for(var/mob/Player/M in logged_in_players)
		if(M.admin)
			Admins += M
		Admins -= usr
	var/mob/M = input("Who would you like to Strip Admin of?", "Strip Admin") as null|anything in Admins
	if(!M)
		return
	else
		M.admin = 0
		M.admin_rank = null
		M.admin_tag = null
		M.Check_Admin("Non-Admin")
		for(var/mob/Player/g in logged_in_players)
			g.AddChatMessage("<font color = #FFFC17>[M] ([M.key]) has been stripped of all Administrative powers")
/mob/Owner/verb/Icon_Options()
	set category = "Admin"
	switch(input("What would you like to do with this icon?", "Icon Options") as null|anything in list("Icon", "Icon State", "Overlay", "Underlay", "Fix Icon"))
		if("Icon")
			var/i = input("Which icon would you like to add?", "Icon") as null|icon
			if(!i)
				return
			switch(alert("What would you like to do with this icon?", "Icon", "Change", "Change Players"))
				if("Change")
					usr.icon = i
					usr.overlays = null
				if("Change Players")
					var/players = list()
					for(var/mob/M in logged_in_players)
						if(M.client)
							players += M
					var/mob/M = input("Whos icon do you wish to Change", "Icon") as null|anything in players
					if(!M)
						return
					M.icon = i
					M.overlays = null
		if("Icon State")
			switch(alert("What would you like to alter in the icon state?", "Icon State", "Change", "Change Players"))
				if("Change")
					var/iconstate = input("Please input the Icon State you wish this person to have.\n- Please be sure this is Case Sensitive", "Icon State") as text|null
					usr.icon_state = iconstate
				if("Change Players")
					var/iconstate = input("Please input the Icon State you wish this person to have.\n- Please be sure this is Case Sensitive", "Icon State") as text|null
					var/players = list()
					for(var/mob/M in logged_in_players)
						if(M.client)
							players += M
					var/mob/M = input("Whos icon state do you wish to Change?", "Icon State") as null|anything in players
					if(!M)
						return
					usr << "<font color=blue>[M]'s Icon State: [iconstate]</font color>"
					M.icon_state = iconstate
		if("Overlay")
			var/i = input("Which overlay would you like to add?", "Overlay") as null|icon
			if(!i)
				return
			switch(alert("What would you like to do with this overlay?", "Overlay", "Change", "Change Players"))
				if("Change")
					usr.overlays += i
				if("Change Players")
					var/players = list()
					for(var/mob/M in logged_in_players)
						if(M.client)
							players += M
					var/mob/M = input("What overlay do you wish to change", "Overlay") as null|anything in players
					if(!M)
						return
					M.overlays += i
		if("Underlay")
			var/i = input("Which Underlay would you like to add?", "Underlay") as null|icon
			if(!i)
				return
			switch(alert("What would you like to do with this Underlay?", "Underlay", "Change", "Change Players"))
				if("Change")
					usr.underlays += i
				if("Change Players")
					var/players = list()
					for(var/mob/M in logged_in_players)
						if(M.client)
							players += M
					var/mob/M = input("What overlay do you wish to change", "Underlay") as null|anything in players
					if(!M)
						return
					M.underlays += i
/mob/Owner/verb/Edit(datum/O as mob|obj|turf|area in world)
	set category = "Admin"
	var/default
	var/variable = input("Which var?", "Var") in O.vars + list("Cancel")
	if(variable == "Cancel")
		return
	var/typeof = O.vars[variable]
	if(isnull(typeof))
		default = "Text"
	else if(isnum(typeof))
		default = "Num"
	else if(istext(typeof))
		default = "Text"
	else if(isloc(typeof))
		default = "Reference"
	else if(isicon(typeof))
		typeof = "\icon[typeof]"
		default = "Icon"
	else if(istype(typeof, /atom) || istype(typeof, /datum))
		default = "Type"
	else if(istype(typeof, /list))
		default = "List"
	else if(istype(typeof, /client))
		default = "Cancel"
	else default = "File"
	var/race = input("What kind of variable?", "Variable Type", default) in list("Text", "Num", "Type", "Reference", "Icon", "File", "Restore to default", "List", "Null", "Cancel")
	switch(race)
		if("Cancel")
			return
		if("Restore to default")
			O.vars[variable] = initial(O.vars[variable])
		if("Text")
			O.vars[variable] = input("Enter new text:", "Text", O.vars[variable]) as text
		if("Num")
			O.vars[variable] = input("Enter new number:", "Num", O.vars[variable]) as num
		if("Type")
			O.vars[variable] = input("Enter type:", "Type", O.vars[variable]) in typesof(/obj, /mob, /area, /turf)
		if("Reference")
			O.vars[variable] = input("Select reference:", "Reference", O.vars[variable]) in world
		if("File")
			O.vars[variable] = input("Pick file:", "File", O.vars[variable]) as file
		if("Icon")
			O.vars[variable] = input("Pick icon:", "Icon", O.vars[variable]) as icon
		if("List")
			input("This is what's in [variable]") in O.vars[variable] + list("Close")
		if("Null")
			if(alert("Are you sure you want to clear this variable?", "Null", "Yes", "No") == "Yes")
				O.vars[variable] = null
/mob/Owner/verb/Summon(mob/Player/target as mob in logged_in_players)
	set category = "Admin"
	var/mob/Player/m = usr
	if(!target || target == m)
		m.AddGameLog("You cannot summon yourself!")
		return
	if(get_dist(m, target) < 5)
		m.AddGameLog("[target.name] is already near you!")
		return
	if(!target.client || target.safezone)
		m.AddGameLog("[target.name] cannot be summoned at this time.")
		return
	target.loc = m.loc
	m.AddGameLog("You have summoned [target.name]!")
	target.AddGameLog("You have been summoned by [m.name]!")
/mob/Player/proc/RefreshAdminPannel()
	set hidden = 1
	var/html
	var/mob/m = src
	if(!m.admin)
		return
	html = "\n        <html>\n        <head>\n        \t<meta charset='UTF-8'>\n\t\t\t<style>\n\t\t\t\t@import url('https://fonts.googleapis.com/css2?family=Orbitron:wght@500;700&display=swap');\n\n\t\t\t\tbody {\n\t\t\t\t\tmargin: 0;\n\t\t\t\t\tpadding: 0;\n\t\t\t\t\tbackground: linear-gradient(to bottom, #0c0f17, #121b29);\n\t\t\t\t\tcolor: #e5e5e5;\n\t\t\t\t\tfont-family: 'Orbitron', sans-serif;\n\t\t\t\t\tfont-size: 13px;\n\t\t\t\t}\n\n\t\t\t\t.header-container {\n\t\t\t\t\tbackground: linear-gradient(to right, #ffc107, #ff9800);\n\t\t\t\t\tcolor: #000;\n\t\t\t\t\ttext-align: center;\n\t\t\t\t\tpadding: 10px 0;\n\t\t\t\t\tfont-size: 18px;\n\t\t\t\t\tfont-weight: 700;\n\t\t\t\t\tletter-spacing: 1px;\n\t\t\t\t\tborder-bottom: 2px solid #444;\n\t\t\t\t\ttext-shadow: 0 0 6px #00000088;\n\t\t\t\t\tbox-shadow: 0 0 12px #ffcc00aa;\n\t\t\t\t}\n\n\t\t\t\t.status-bar {\n\t\t\t\t\tdisplay: flex;\n\t\t\t\t\tjustify-content: space-around;\n\t\t\t\t\talign-items: center;\n\t\t\t\t\tbackground: #1b2230;\n\t\t\t\t\tmargin: 14px auto;\n\t\t\t\t\tpadding: 10px;\n\t\t\t\t\tborder-radius: 10px;\n\t\t\t\t\twidth: 94%;\n\t\t\t\t\tbox-shadow: inset 0 0 8px #00000066;\n\t\t\t\t\tfont-size: 10px;\n\t\t\t\t}\n\n\t\t\t\t.status-bar span {\n\t\t\t\t\tcolor: #00eaff;\n\t\t\t\t\tfont-weight: 700;\n\t\t\t\t\ttext-shadow: 0 0 3px #00eaffaa;\n\t\t\t\t}\n\n\t\t\t\t.section-title {\n\t\t\t\t\tmargin-top: 20px;\n\t\t\t\t\tfont-size: 12px;\n\t\t\t\t\tfont-weight: 700;\n\t\t\t\t\tcolor: #FFD700;\n\t\t\t\t\ttext-align: center;\n\t\t\t\t\ttext-shadow: 0 0 4px #FFD70088;\n\t\t\t\t\tletter-spacing: 0.5px;\n\t\t\t\t}\n\n\t\t\t\t.button-grid {\n\t\t\t\t\tdisplay: grid;\n\t\t\t\t\tgrid-template-columns: repeat(auto-fill, minmax(90px, 30px));\n\t\t\t\t\tgap: 5px;\n\t\t\t\t\tpadding: 6px 12px;\n\t\t\t\t}\n\n\t\t\t\t.admin-btn {\n\t\t\t\t\tbackground: linear-gradient(145deg, #0d6efd, #0b5ed7);\n\t\t\t\t\tborder: 1px solid #2196f3;\n\t\t\t\t\tborder-radius: 6px;\n\t\t\t\t\tcolor: white;\n\t\t\t\t\tpadding: 8px 12px;\n\t\t\t\t\tfont-weight: 600;\n\t\t\t\t\tfont-size: 10px;\n\t\t\t\t\tcursor: pointer;\n\t\t\t\t\ttext-align: center;\n\t\t\t\t\ttext-transform: uppercase;\n\t\t\t\t\tletter-spacing: 0.4px;\n\t\t\t\t\tbox-shadow: 0 0 6px #2196f366;\n\t\t\t\t\ttransition: all 0.2s ease;\n\t\t\t\t}\n\n\t\t\t\t.admin-btn:hover {\n\t\t\t\t\tbackground: linear-gradient(145deg, #1ea6ff, #178cd1);\n\t\t\t\t\ttransform: scale(1.04);\n\t\t\t\t\tbox-shadow: 0 0 8px #1ea6ff66;\n\t\t\t\t}\n\n\t\t\t\t.admin-btn:active {\n\t\t\t\t\tbackground: #0a53be;\n\t\t\t\t\ttransform: scale(0.96);\n\t\t\t\t\tbox-shadow: 0 0 4px #0a53beaa inset;\n\t\t\t\t}\n\n\t\t\t\t.chat-box {\n\t\t\t\t\twidth: 90%;\n\t\t\t\t\tmargin: 0 auto 16px auto;\n\t\t\t\t\tborder: 2px solid #00eaff55;\n\t\t\t\t\tborder-radius: 8px;\n\t\t\t\t\tbackground-color: #111720;\n\t\t\t\t\tbox-shadow: 0 0 8px #00eaff33;\n\t\t\t\t\tpadding: 10px;\n\t\t\t\t\tdisplay: flex;\n\t\t\t\t\tflex-direction: column;\n\t\t\t\t\tgap: 6px;\n\t\t\t\t\tmax-height: 220px;\n\t\t\t\t\toverflow: hidden;\n\t\t\t\t}\n\n\t\t\t\t.chat-messages {\n\t\t\t\t\tmax-height: 160px;\n\t\t\t\t\toverflow-y: auto;\n\t\t\t\t\toverflow-x: hidden;\n\t\t\t\t\tpadding-right: 5px;\n\t\t\t\t\tfont-family: monospace;\n\t\t\t\t\tfont-size: 12px;\n\t\t\t\t\tcolor: #e0e0e0;\n\t\t\t\t\tscrollbar-width: thin;\n\t\t\t\t\tscrollbar-color: #00eaff22 transparent;\n\t\t\t\t}\n\n\t\t\t\t.chat-messages::-webkit-scrollbar-thumb {\n\t\t\t\t\tbackground-color: #00eaff88;\n\t\t\t\t\tborder-radius: 6px;\n\t\t\t\t}\n\t\t\t\t.chat-messages::-webkit-scrollbar-track {\n\t\t\t\t\tbackground: transparent;\n\t\t\t\t}\n\n\t\t\t\t#modchat_input {\n\t\t\t\t\twidth: 100%;\n\t\t\t\t\tpadding: 5px 9px;\n\t\t\t\t\tbackground: #1a1f2b;\n\t\t\t\t\tcolor: #e0e0e0;\n\t\t\t\t\tborder: 1px solid #00eaff;\n\t\t\t\t\tborder-radius: 6px;\n\t\t\t\t\tfont-size: 12px;\n\t\t\t\t\tfont-family: monospace;\n\t\t\t\t}\n\n\t\t\t\t.chat-frame {\n\t\t\t\t\twidth: 100%;\n\t\t\t\t\theight: 120px;\n\t\t\t\t\tborder: none;\n\t\t\t\t\tbackground-color: #0a0e17;\n\t\t\t\t\tcolor: #e0e0e0;\n\t\t\t\t\tfont-family: monospace;\n\t\t\t\t}\n\t\t\t</style>\n\n\n\n        </head>\n        <body onload=\"document.getElementById('modchat_input').focus(); scrollChatToBottom();\">\n\n            <div class='header-container'>Admin Control Panel</div>\n\n            <div class='status-bar'>\n                <div>Logged in as: <span>[m.key]</span></div>\n                <div>Server Time: <span>[time2text(world.realtime)]</span></div>\n                <div>Online Players: <span>[logged_in_players.len]</span></div>\n            </div>\n\t\t"
	html += "\n\t\t<div class='section-title'>Moderator Chat</div>\n\t\t<div class='chat-box'>\n\t\t    <div id='chat_display' class='chat-messages'>\n\t\t"
	for(var/msg in modchat_messages)
		html += "[msg]<br>"
	html += "\n\t\t    </div>\n\t\t    <input type='text' id='modchat_input' onkeydown='if(event.key === \"Enter\") sendModChat();' placeholder='Type your message...' />\n\t\t</div>\n\n\t\t<script>\n\t\t    function sendModChat() {\n\t\t        const msg = document.getElementById('modchat_input').value;\n\t\t        if (!msg.length) return;\n\t\t        window.location.href = `byond://winset?id=;command=SendModChat \"${msg.replace(/\"/g, \"'\")}\"`;\n;\n\t\t        document.getElementById('modchat_input').value = '';\n\t\t    }\n\t\t    function scrollChatToBottom() {\n\t\t        var chatBox = document.getElementById('chat_display');\n\t\t        chatBox.scrollTop = chatBox.scrollHeight;\n\t\t    }\n\t    \tfunction updateChat(v) {\n\t\t\t\tdocument.getElementById('chat_display').innerHTML = v;\n\t\t\t}\n\t\t    function handleNewMessage(v) {\n\t\t        document.getElementById('chat_display').innerHTML = v;\n\n\t\t    }\n\t\t</script>\n\t\t"
	if(m.admin_rank == "Owner")
		html += "<div class='section-title'>Player Management</div>\n            <div class='button-grid'>\n                <a href='byond://winset?id=;command=AdminAction Watch' class='admin-btn'>Watch</a>\n                <a href='byond://winset?id=;command=AdminAction Teleport' class='admin-btn'>Teleport</a>\n                <a href='byond://winset?id=;command=AdminAction TeleportToDragonball' class='admin-btn'>Teleport DB</a>\n                <a href='byond://winset?id=;command=AdminAction Summon' class='admin-btn'>Summon</a>\n            </div>\n\n            <div class='section-title'>Moderation</div>\n            <div class='button-grid'>\n                <a href='byond://winset?id=;command=AdminAction Mute' class='admin-btn'>Mute</a>\n                <a href='byond://winset?id=;command=AdminAction UnMute' class='admin-btn'>Unmute</a>\n                <a href='byond://winset?id=;command=AdminAction ViewMutes' class='admin-btn'>View Mutes</a>\n                <a href='byond://winset?id=;command=AdminAction Jail' class='admin-btn'>Jail</a>\n                <a href='byond://winset?id=;command=AdminAction UnJail' class='admin-btn'>Unjail</a>\n            </div>\n\n            <div class='section-title'>Server</div>\n            <div class='button-grid'>\n                <a href='byond://winset?id=;command=AdminAction Announce' class='admin-btn'>Announce</a>\n                <a href='byond://winset?id=;command=AdminAction Reboot' class='admin-btn'>Reboot</a>\n                <a href='byond://winset?id=;command=AdminAction CheckIP' class='admin-btn'>Check IP</a>\n            </div>\n\n            <div class='section-title'>Permissions</div>\n            <div class='button-grid'>\n                <a href='byond://winset?id=;command=AdminAction Make_Admin' class='admin-btn'>Make Admin</a>\n                <a href='byond://winset?id=;command=AdminAction Strip_Admin' class='admin-btn'>Strip Admin</a>\n            </div>\n\n            <div class='section-title'>Reports & Editing</div>\n            <div class='button-grid'>\n                <a href='byond://winset?id=;command=AdminAction View_Reports' class='admin-btn'>View Reports</a>\n                <a href='byond://winset?id=;command=AdminAction Warn_Player' class='admin-btn'>Warn Player</a>\n                <a href='byond://winset?id=;command=AdminAction Icon_Options' class='admin-btn'>Icon Options</a>\n                <a href='byond://winset?id=;command=AdminAction Edit' class='admin-btn'>Edit</a>\n            </div>\n\n        </body>\n        </html>\n\n        "
	if(m.admin_rank == "Game Helper")
		html += "<div class='section-title'>Player Management</div>\n            <div class='button-grid'>\n                <a href='byond://winset?id=;command=AdminAction Watch' class='admin-btn'>Watch</a>\n            </div>\n\n            <div class='section-title'>Moderation</div>\n            <div class='button-grid'>\n                <a href='byond://winset?id=;command=AdminAction Mute' class='admin-btn'>Mute</a>\n                <a href='byond://winset?id=;command=AdminAction UnMute' class='admin-btn'>Unmute</a>\n                <a href='byond://winset?id=;command=AdminAction ViewMutes' class='admin-btn'>View Mutes</a>\n                <a href='byond://winset?id=;command=AdminAction Jail' class='admin-btn'>Jail</a>\n                <a href='byond://winset?id=;command=AdminAction UnJail' class='admin-btn'>Unjail</a>\n            </div>\n\n            <div class='section-title'>Server</div>\n            <div class='button-grid'>\n                <a href='byond://winset?id=;command=AdminAction Announce' class='admin-btn'>Announce</a>\n                <a href='byond://winset?id=;command=AdminAction Reboot' class='admin-btn'>Reboot</a>\n            </div>\n\n            <div class='section-title'>Reports & Editing</div>\n            <div class='button-grid'>\n                <a href='byond://winset?id=;command=AdminAction View_Reports' class='admin-btn'>View Reports</a>\n                <a href='byond://winset?id=;command=AdminAction Warn_Player' class='admin-btn'>Warn Player</a>\n            </div>\n\n        </body>\n        </html>\n\n        "
	m << browse(html, "window=adminBrowser")
/mob/Player/proc/AddChatMessage(text)
	personal_chat_messages += text
	if(length(personal_chat_messages) > 100)
		personal_chat_messages = personal_chat_messages.Copy(length(personal_chat_messages) - 80 + 1)
	if(!view_game_log)
		src << output(list2params(list("<span>" + jointext(personal_chat_messages, "<br>") + "</span>")), "chatWindow.mainChat:updateChat")
		src << output("", "chatWindow.mainChat:scrollToBottom")
/mob/Player/proc/AddGameLog(text)
	var/time = "<font color=#ffcc00>[Clock()] Game:</font> "
	var/final_text = time + " " + text
	game_log_messages += final_text
	if(length(game_log_messages) > 100)
		game_log_messages = game_log_messages.Copy(length(game_log_messages) - 80 + 1)
	if(view_game_log)
		src << output(list2params(list("<span>" + jointext(game_log_messages, "<br>") + "</span>")), "chatWindow.mainChat:updateChat")
		src << output("", "chatWindow.mainChat:scrollToBottom")
/mob/Player/proc/Filter_Text(msg, chat, target as mob)
	if(Afk)
		Afk = 0
		Frozen = 0
		overlays -= /obj/overlay/Afk
		AddChatMessage("<font color=green>You are no longer AFK</font color>")
	if(muted)
		AddChatMessage("<font color=red>You cannot do this while muted</font color>")
		return
	if(!msg)
		return
	var/low_msg = lowertext(msg)
	if(findtext(low_msg, ".com") || findtext(low_msg, ".net") || findtext(low_msg, ".org") || findtext(low_msg, "http") || findtext(low_msg, "discord.gg") || findtext(low_msg, "://"))
		AddChatMessage("<font color=orange>:no_entry_sign: Advertising is not allowed!:no_entry_sign: </font>")
		var/time = "<font color=silver>([Clock()])"
		var/formatted = "[time]<b style='color:#F9D342;'>[key]:</b> <font color=orange>Advertising Alert </font>[msg] "
		modchat_messages += formatted
		return
	var/blocked_words = list("join my server", "free robux", "buy gold", "www.", "https://", "http://")
	for(var/bad in blocked_words)
		if(findtext(low_msg, bad))
			AddChatMessage("<font color=orange>:no_entry_sign: Advertising is not allowed!:no_entry_sign: </font>")
			var/time = "<font color=silver>([Clock()])"
			var/formatted = "[time]<b style='color:#F9D342;'>[key]:</b> <font color=orange>Advertising Alert </font>[msg] "
			modchat_messages += formatted
			return
	msg = Convert_Emoticons_To_Icons(msg)
	var/time = "<font color=silver>([Clock()])"
	var/admin_text = admin_tag ? "<font color=#00cccc>[admin_tag]" : ""
	var/guild_text = guildtag ? "<font color=#00cccc>[guildtag]" : ""
	var/formatted_msg
	switch(chat)
		if("World-Say")
			formatted_msg = "[time][admin_text][guild_text]<font color=#ffa000> {[myName]}: <font color=white>[msg]"
			for(var/mob/Player/M in logged_in_players)
				M.AddChatMessage(formatted_msg)
		if("Local-Say")
			formatted_msg = "[time]<font color=#0066FF>{[myName]}: <font color=white>[msg]"
			for(var/mob/Player/M in view())
				M.AddChatMessage(formatted_msg)
/mob/Player/proc/RefreshChatWindow()
	var/html
	var/chat_log
	html = "\n        <html>\n        <head>\n            <meta charset='UTF-8'>\n\t\t\t<style>\n\t\t\t\t@import url('https://fonts.googleapis.com/css2?family=Orbitron:wght@500;700&display=swap');\n\n\t\t\t\tbody {\n\t\t\t\t\tmargin: 0;\n\t\t\t\t\tpadding: 10px;\n\t\t\t\t\tbackground: linear-gradient(to bottom, #0c0f17, #121b29);\n\t\t\t\t\tcolor: #e5e5e5;\n\t\t\t\t\tfont-family: 'Orbitron', sans-serif;\n\t\t\t\t\tfont-size: 14px;\n\t\t\t\t}\n\n\t\t\t\t.chat-box {\n\t\t\t\t\twidth: 340px;\n\t\t\t\t\theight: 170px;\n\t\t\t\t\tborder: 2px solid #00eaff55;\n\t\t\t\t\tborder-radius: 8px;\n\t\t\t\t\tbackground-color: #111720;\n\t\t\t\t\tbox-shadow: 0 0 8px #00eaff33;\n\t\t\t\t\tpadding: 5px;\n\t\t\t\t\tdisplay: flex;\n\t\t\t\t\tflex-direction: column;\n\t\t\t\t\tgap: 8px;\n\t\t\t\t\tposition: relative;\n\t\t\t\t}\n\n\t\t\t\t.chat-messages, .emoji-picker {\n\t\t\t\t\toverflow-y: auto;\n\t\t\t\t\tscrollbar-width: thin;\n\t\t\t\t\tscrollbar-color: #00eaff22 transparent;\n\t\t\t\t}\n\t\t\t\t.chat-messages::-webkit-scrollbar,\n\t\t\t\t.emoji-picker::-webkit-scrollbar {\n\t\t\t\t\twidth: 6px;\n\t\t\t\t}\n\t\t\t\t.chat-messages::-webkit-scrollbar-thumb,\n\t\t\t\t.emoji-picker::-webkit-scrollbar-thumb {\n\t\t\t\t\tbackground-color: #00eaff88;\n\t\t\t\t\tborder-radius: 6px;\n\t\t\t\t}\n\t\t\t\t.chat-messages::-webkit-scrollbar-track,\n\t\t\t\t.emoji-picker::-webkit-scrollbar-track {\n\t\t\t\t\tbackground: transparent;\n\t\t\t\t}\n\n\t\t\t\t.chat-messages {\n\t\t\t\t\theight: 200px;\n\t\t\t\t\tfont-family: monospace;\n\t\t\t\t\tfont-size: 12px;\n\t\t\t\t\tcolor: #e0e0e0;\n\t\t\t\t\tpadding-right: 5px;\n\t\t\t\t}\n\n\t\t\t\t.input-row {\n\t\t\t\t\tdisplay: flex;\n\t\t\t\t\tgap: 8px;\n\t\t\t\t\talign-items: center;\n\t\t\t\t\tjustify-content: space-between;\n\t\t\t\t}\n\n\t\t\t\t#chat_input {\n\t\t\t\t\tflex: 1;\n\t\t\t\t\theight: 20px;\n\t\t\t\t\tpadding: 8px 10px;\n\t\t\t\t\tbackground: #1a1f2b;\n\t\t\t\t\tcolor: #e0e0e0;\n\t\t\t\t\tborder: 1px solid #00eaff;\n\t\t\t\t\tborder-radius: 6px;\n\t\t\t\t\tfont-size: 13px;\n\t\t\t\t\tfont-family: monospace;\n\t\t\t\t}\n\n\t\t\t\t#toggle_button,\n\t\t\t\t.emoji-button,\n\t\t\t\t.chat-mode-switch button,\n\t\t\t\t.button-group button,\n\t\t\t\t#log_toggle {\n\t\t\t\t\tbackground-color: #1a1f2b;\n\t\t\t\t\tborder: 1px solid #00eaff;\n\t\t\t\t\tcolor: #00eaff;\n\t\t\t\t\tfont-family: 'Orbitron', sans-serif;\n\t\t\t\t\tborder-radius: 4px;\n\t\t\t\t\tcursor: pointer;\n\t\t\t\t\tbox-shadow: 0 0 4px #00eaff88;\n\t\t\t\t\ttransition: background 0.2s ease;\n\t\t\t\t}\n\n\t\t\t\t#toggle_button {\n\t\t\t\t\twidth: 72px;\n\t\t\t\t\theight: 20px;\n\t\t\t\t\tfont-size: 12px;\n\t\t\t\t\tfont-weight: 700;\n\t\t\t\t\ttext-transform: uppercase;\n\t\t\t\t\tletter-spacing: 0.5px;\n\t\t\t\t\ttext-align: center;\n\t\t\t\t\tline-height: 20px;\n\t\t\t\t\tpadding: 0;\n\t\t\t\t}\n\n\t\t\t\t.emoji-button {\n\t\t\t\t\twidth: 28px;\n\t\t\t\t\theight: 20px;\n\t\t\t\t\tfont-size: 14px;\n\t\t\t\t\ttext-align: center;\n\t\t\t\t\tline-height: 20px;\n\t\t\t\t\tpadding: 0;\n\t\t\t\t}\n\n\t\t\t\t.chat-mode-switch button,\n\t\t\t\t#log_toggle {\n\t\t\t\t\tfont-size: 11px;\n\t\t\t\t\tpadding: 2px 6px;\n\t\t\t\t\tmargin-left: 4px;\n\t\t\t\t\tmargin-top: 2px;\n\t\t\t\t}\n\n\t\t\t\t.button-group button {\n\t\t\t\t\tfont-size: 10px;\n\t\t\t\t\tpadding: 2px 5px;\n\t\t\t\t\tmin-width: 36px;\n\t\t\t\t}\n\n\t\t\t\t#toggle_button:hover,\n\t\t\t\t.emoji-button:hover,\n\t\t\t\t.chat-mode-switch button:hover,\n\t\t\t\t.button-group button:hover,\n\t\t\t\t#log_toggle:hover {\n\t\t\t\t\tbackground-color: #00eaff22;\n\t\t\t\t}\n\n\t\t\t\t.button-group .report {\n\t\t\t\t\tbackground-color: #2f0000;\n\t\t\t\t\tborder: 1px solid #ff3333;\n\t\t\t\t\tcolor: #ff6666;\n\t\t\t\t\tfont-weight: bold;\n\t\t\t\t\tbox-shadow: 0 0 6px #ff000055;\n\t\t\t\t}\n\n\t\t\t\t.emoji-picker {\n\t\t\t\t\tdisplay: none;\n\t\t\t\t\tbackground: #1a1a2f;\n\t\t\t\t\tpadding: 10px;\n\t\t\t\t\tborder-radius: 8px;\n\t\t\t\t\tborder: 1px solid #00eaff55;\n\t\t\t\t\tbox-shadow: 0 0 8px #00eaff55;\n\t\t\t\t\ttext-align: left;\n\t\t\t\t\tmax-height: 80px;\n\t\t\t\t\tposition: absolute;\n\t\t\t\t\tbottom: 40px;\n\t\t\t\t\tright: 12px;\n\t\t\t\t\tz-index: 999;\n\t\t\t\t\twidth: 160px;\n\t\t\t\t}\n\n\t\t\t\t.emoji-picker input {\n\t\t\t\t\twidth: 95%;\n\t\t\t\t\tmargin-bottom: 8px;\n\t\t\t\t\tpadding: 5px 8px;\n\t\t\t\t\tbackground: #0f1622;\n\t\t\t\t\tcolor: white;\n\t\t\t\t\tborder: 1px solid #00eaff33;\n\t\t\t\t\tborder-radius: 6px;\n\t\t\t\t\tfont-family: monospace;\n\t\t\t\t\tfont-size: 13px;\n\t\t\t\t}\n\n\t\t\t\t.emoji-picker .emoji-grid {\n\t\t\t\t\tdisplay: flex;\n\t\t\t\t\tflex-wrap: wrap;\n\t\t\t\t\tgap: 6px;\n\t\t\t\t\tjustify-content: flex-start;\n\t\t\t\t}\n\n\t\t\t\t.emoji-picker span {\n\t\t\t\t\tdisplay: inline-block;\n\t\t\t\t\tfont-size: 20px;\n\t\t\t\t\tcursor: pointer;\n\t\t\t\t\ttransition: transform 0.15s ease, filter 0.15s ease, opacity 0.2s ease;\n\t\t\t\t}\n\t\t\t\t.emoji-picker span:hover {\n\t\t\t\t\ttransform: scale(1.3);\n\t\t\t\t\tfilter: brightness(1.4);\n\t\t\t\t}\n\n\t\t\t\t.chat-mode-switch {\n\t\t\t\t\tposition: absolute;\n\t\t\t\t\tbottom: 1px;\n\t\t\t\t\tleft: 1px;\n\t\t\t\t\tz-index: 1000;\n\t\t\t\t}\n\n\t\t\t\t#jump_notice {\n\t\t\t\t\tdisplay: none;\n\t\t\t\t\tposition: absolute;\n\t\t\t\t\ttop: 80px;\n\t\t\t\t\tleft: 50%;\n\t\t\t\t\ttransform: translateX(-50%);\n\t\t\t\t\tz-index: 999;\n\t\t\t\t}\n\t\t\t\t#jump_notice button {\n\t\t\t\t\tbackground: rgba(0, 170, 255, 0.5);\n\t\t\t\t\tcolor: #ffffff;\n\t\t\t\t\tborder: 1px solid #00eaff55;\n\t\t\t\t\tborder-radius: 6px;\n\t\t\t\t\tpadding: 4px 10px;\n\t\t\t\t\tfont-size: 10px;\n\t\t\t\t\tfont-weight: 600;\n\t\t\t\t\ttext-transform: uppercase;\n\t\t\t\t\tletter-spacing: 0.4px;\n\t\t\t\t\tcursor: pointer;\n\t\t\t\t\tbox-shadow: 0 0 6px #00eaff55;\n\t\t\t\t\tbackdrop-filter: blur(3px);\n\t\t\t\t\ttransition: background 0.2s ease;\n\t\t\t\t}\n\t\t\t\t#jump_notice button:hover {\n\t\t\t\t\tbackground: rgba(0, 170, 255, 0.8);\n\t\t\t\t\ttransform: scale(1.1);\n\t\t\t\t}\n\n\t\t\t\t.button-group {\n\t\t\t\t    position: absolute;\n\t\t\t\t    bottom: 1px;\n\t\t\t\t    left: 100px;\n\t\t\t\t    right: 10px;\n\t\t\t\t    display: flex;\n\t\t\t\t    justify-content: space-between;\n\t\t\t\t    z-index: 1000;\n\t\t\t\t}\n\n\t\t\t\t.button-group-left,\n\t\t\t\t.button-group-right {\n\t\t\t\t    display: flex;\n\t\t\t\t    gap: 4px;\n\t\t\t\t}\n\n\t\t\t\t.pm-suggestions {\n\t\t\t\t\tdisplay: none;\n\t\t\t\t\tposition: absolute;\n\t\t\t\t\tbottom: 45px;\n\t\t\t\t\tleft: 120px;\n\t\t\t\t\tbackground: #1a1f2b;\n\t\t\t\t\tborder: 1px solid #00eaff;\n\t\t\t\t\tborder-radius: 6px;\n\t\t\t\t\tmax-height: 80px;\n\t\t\t\t\toverflow-y: auto;\n\t\t\t\t\tfont-size: 11px;\n\t\t\t\t\tfont-family: 'Orbitron', sans-serif;\n\t\t\t\t\tbox-shadow: 0 0 6px #00eaff55;\n\t\t\t\t\tz-index: 999;\n\t\t\t\t}\n\t\t\t\t.pm-suggestions div {\n\t\t\t\t\tpadding: 4px 8px;\n\t\t\t\t\tcursor: pointer;\n\t\t\t\t}\n\t\t\t\t.pm-suggestions div:hover {\n\t\t\t\t\tbackground: #00eaff33;\n\t\t\t\t}\n\t\t\t</style>\n\n        </head>\n        "
	html += "\n\t\t<body onload='initChat()'>\n\n\t\t\t<div class='chat-mode-switch'>\n\t\t\t\t<button id='log_toggle' onclick='toggleChatView()'>[view_game_log ? "OOC" : "Game Log"]</button>\n\t\t\t</div>\n\t\t"
	html += "\n\t\t<div class='button-group'>\n\t\t\t<div class='button-group-left'>\n\t\t\t\t<button onclick='buttonAction(\"Who\")'>Who</button>\n\t\t\t\t<button onclick='buttonAction(\"Save\")'>Save</button>\n\t\t\t\t<button onclick='buttonAction(\"Drop\")'>Drop</button>\n\t\t\t</div>\n\t\t"
	if(guild)
		html += "\n\t\t\t<div class='button-group-center' id='guild_button_container' style='display: block;'>\n\t\t\t\t<button style='background-color:#003300; border:1px solid #00ff00; color:#00ff00; font-weight:bold;' onclick='buttonAction(\"GuildPanel\")'>Guild</button>\n\t\t\t</div>\n\t\t\t"
	else html += "\n\t\t\t<div class='button-group-center' id='guild_button_container' style='display: none;'>\n\t\t\t\t<button style='background-color:#003300; border:1px solid #00ff00; color:#00ff00; font-weight:bold;' onclick='buttonAction(\"GuildPanel\")'>Guild</button>\n\t\t\t</div>\n\t\t\t"
	html += "\n\t\t\t<div class='button-group-right'>\n\t\t\t\t<button onclick='buttonAction(\"Afk\")'>AFK</button>\n\t\t\t\t<button class='report' onclick='buttonAction(\"Report\")'>Report</button>\n\t\t\t</div>\n\t\t</div>\n\n\t\t<div class='pm-suggestions' id='pm_suggestions'></div>\n\n\t\t<div class='chat-box'>\n\t\t\t<div id='chat_log' class='chat-messages'>\n\t\t\t\t<div id='jump_notice' onclick='scrollToBottom()'>\n\t\t\t\t\t<button>Jump To Present</button>\n\t\t\t\t</div>\n\t\t"
	chat_log = view_game_log ? game_log_messages : personal_chat_messages
	for(var/msg in chat_log)
		html += "[msg]<br>"
	html += "</div>"
	var/emojis = global.emojis
	html += "\n\t\t    <div class='emoji-picker' id='emoji_picker'>\n\t\t        <input type='text' id='emoji_search' placeholder='Search emoji...' oninput='filterEmojis()'>\n\t\t        <div id='emoji_list'>\n\t\t"
	for(var/shortcut in emojis)
		var/e = emojis[shortcut]
		html += "<span onclick='insertEmoji(\"[e["char"]]\")' data-keywords='[jointext(e["keywords"], " ")]' data-shortcut='[shortcut]' title='[shortcut]'>[e["char"]]</span>"
	html += "<script>var ref_src = \"" + "\ref[src]" + "\";</script></div></div>"
	if(!view_game_log)
		html += "\n\t\t        <div class='input-row'>\n\t\t            <button id='toggle_button' onclick='toggleChatMode()'>\n\t\t                <span id='chat_mode_label'>[cur_chat_mode == "Local-Say" ? "Local" : "World"]</span>\n\t\t            </button>\n\t\t            <input type='text' id='chat_input' onkeydown='if(event.key === \"Enter\") sendChat();' placeholder='Type your message here...'>\n\t\t            <button class='emoji-button' onclick='toggleEmojiPicker()'>😊</button>\n\t\t        </div>\n\t\t    "
	var/pm_names = list()
	for(var/mob/Player/M in logged_in_players)
		if(M.client && M.PM)
			pm_names += M
	html += "<script>var pmPlayers = " + json_encode(pm_names) + ";</script>"
	html += "\n\t\t</div>\n\n\t\t<script>\n\t\t    var chat_mode = '[cur_chat_mode]';\n\t\t    var showingLog = [view_game_log ? "true" : "false"];\n\n\t\t    function initChat() {\n\t\t        let input = document.getElementById('chat_input');\n\t\t        if (input) input.focus();\n\t\t        scrollToBottom();\n\t\t    }\n\t    \tfunction updateChat(v) {\n\t\t\t\tdocument.getElementById('chat_log').innerHTML = v;\n\t\t\t}\n\n\t\t    function AddChatMessage(msg) {\n\t\t\t\tlet log = document.getElementById('chat_log');\n\t\t\t\tlog.innerHTML += msg + \"<br>\";\n\t\t\t\tscrollToBottom();\n\t\t\t}\n\n\t\t    function toggleChatMode() {\n\t\t        chat_mode = (chat_mode === 'World-Say') ? 'Local-Say' : 'World-Say';\n\t\t        document.getElementById('chat_mode_label').innerText = chat_mode === 'World-Say' ? 'World' : 'Local';\n\t\t        new Image().src = 'byond://?src=' + ref_src + ';command=SetChatMode&mode=' + encodeURIComponent(chat_mode);\n\t\t        document.getElementById('chat_input')?.focus();\n\t\t    }\n\n\t\t    function toggleChatView() {\n\t\t        showingLog = !showingLog;\n\t\t        document.getElementById('log_toggle').innerText = showingLog ? 'LOG' : 'OOC';\n\n\n\t\t        window.location.href = `byond://winset?id=;command=ChatSystem \"SetChatLogView\" \"\" \"${showingLog ? '1' : '0'}\"`;\n\t\t        scrollToBottom();\n\t\t    }\n\n\t\t    function buttonAction(cmd) {\n\n\t\t        window.location.href = `byond://winset?id=;command=ChatSystem \"ButtonAction\" \"\" \"${encodeURIComponent(cmd)}\"`;\n\t\t    }\n\n\t\t    function toggleEmojiPicker() {\n\t\t        let picker = document.getElementById('emoji_picker');\n\t\t        picker.style.display = picker.style.display === 'block' ? 'none' : 'block';\n\t\t    }\n\n\t\t    function insertEmoji(emoji) {\n\t\t        let input = document.getElementById('chat_input');\n\t\t        if (input) {\n\t\t            input.value += emoji;\n\t\t            input.focus();\n\t\t        }\n\t\t        toggleEmojiPicker();\n\t\t    }\n\t\t\tfunction filterEmojis() {\n\t\t\t    var input = document.getElementById('emoji_search').value.toLowerCase();\n\t\t\t    var emojis = document.querySelectorAll('#emoji_list span');\n\t\t\t    emojis.forEach(function(span) {\n\t\t\t        var keywords = (span.getAttribute('data-keywords') || '').toLowerCase();\n\t\t\t        var shortcut = (span.getAttribute('data-shortcut') || '').toLowerCase();\n\t\t\t        var emojiChar = span.innerText.toLowerCase();\n\t\t\t        span.style.display = (\n\t\t\t            keywords.includes(input) ||\n\t\t\t            shortcut.includes(input) ||\n\t\t\t            emojiChar.includes(input)\n\t\t\t        ) ? 'inline-block' : 'none';\n\t\t\t    });\n\t\t\t}\n\n\t\t    function sendChat() {\n\t\t        let input = document.getElementById('chat_input');\n\t\t        if (!input || input.value.trim().length === 0) return;\n\n\n\t\t        window.location.href = `byond://winset?id=;command=ChatSystem \"${chat_mode}\" \"${encodeURIComponent(input.value)}\" \"\"`;\n\n\t\t        input.value = '';\n\t\t    }\n\n\n\t\t    function scrollToBottom() {\n\t\t        let log = document.getElementById('chat_log');\n\t\t        if (log) log.scrollTop = log.scrollHeight;\n\t\t    }\n\n\t\t    let log = document.getElementById('chat_log');\n\t\t    let jumpNotice = document.getElementById('jump_notice');\n\t\t    log.addEventListener('scroll', () => {\n\t\t        jumpNotice.style.display = (log.scrollTop + log.clientHeight >= log.scrollHeight - 50) ? 'none' : 'block';\n\t\t    });\n\n\t\t    document.addEventListener('click', (e) => {\n\t\t        let picker = document.getElementById('emoji_picker');\n\t\t        let emojiBtn = document.querySelector('.emoji-button');\n\t\t        if (picker && !picker.contains(e.target) && !emojiBtn.contains(e.target)) {\n\t\t            picker.style.display = 'none';\n\t\t        }\n\t\t    });\n\n\t\t    const chatInput = document.getElementById('chat_input');\n\t\t    const suggestionBox = document.getElementById('pm_suggestions');\n\n\t\t    chatInput?.addEventListener('input', () => {\n\t\t        const value = chatInput.value;\n\t\t        const atIndex = value.lastIndexOf('@');\n\t\t        if (atIndex >= 0) {\n\t\t            const fragment = value.slice(atIndex + 1).toLowerCase();\n\t\t            const filtered = pmPlayers.filter(p => p.toLowerCase().includes(fragment)).slice(0, 6);\n\t\t            suggestionBox.style.display = filtered.length ? 'block' : 'none';\n\t\t            suggestionBox.innerHTML = filtered.map(p => `<div onclick='insertPM(\"${p}\")'>${p}</div>`).join('');\n\t\t        } else {\n\t\t            suggestionBox.style.display = 'none';\n\t\t        }\n\t\t    });\n\n\t\t    function insertPM(name) {\n\t\t        const value = chatInput.value;\n\t\t        const atIndex = value.lastIndexOf('@');\n\t\t        chatInput.value = value.slice(0, atIndex + 1) + name + ' ';\n\t\t        chatInput.focus();\n\t\t        suggestionBox.style.display = 'none';\n\t\t    }\n\n\t\t    function setPMTarget(name) {\n\t\t        let input = document.getElementById('chat_input');\n\t\t        if (input) {\n\t\t            input.value = '@' + name + ' ';\n\t\t            input.focus();\n\t\t        }\n\n\t\t    }\n\n\t\t\tfunction toggleGuildButton(show) {\n\t\t\t    const btn = document.getElementById('guild_button_container');\n\t\t\t    if (!btn) return;\n\t\t\t    btn.style.display = show ? 'block' : 'none';\n\t\t\t}\n\t\t</script>\n\t\t</body>\n\t\t</html>\n\t\t"
	src << output("<script>scrollToBottom();</script>", "chatWindow.mainChat")
	src << browse(html, "window=chatWindow.mainChat")
/mob/Player/proc/RefreshPlayer()
	SetupInterface()
	SetupCooldowns()
	HandleDeadState()
	ApplyPlayerEffects()
	FinalizePlayerState()
/mob/Player/proc/SetupInterface()
	set waitfor = 0
	GetHud()
	OpenHudBrowser()
	OpenotherHudBrowser()
	winshow(src, "MainWindow.otherhudWindowChild", 1)
	winshow(src, "MainWindow.hudChild", 1)
	winset(src, "MainWindow", "can-resize=true")
	winshow(src, "MainWindow.afkButton", 1)
	winshow(src, "MainWindow.reportButton", 1)
	winset(src, "menu.Game", "is-disabled=false")
	winset(src, "menu.Options", "is-disabled=false")
	if(admin)
		winset(src, "menu.Admin", "is-disabled=false")
/mob/Player/proc/SetupCooldowns()
	players_with_cooldowns += src
	if(enter_cooldown > 0)
		players_with_enter_cooldowns += src
/mob/Player/proc/HandleDeadState()
	if(dead == "KaiPlanet")
		HandleKaiPlanet()
	else if(dead == "GrandKaiPlanet")
		HandleGrandKaiPlanet()
	else if(dead == "GregoryPlanet")
		HandleGregoryPlanet()
	if(dead)
		overlays += /obj/overlay/halo
/mob/Player/proc/HandleKaiPlanet()
	if(!(src in onKaiPlanet))
		onKaiPlanet += src
		hud_elements["Catch"] = new/obj/Hud/Catch(client)
		if(onKaiPlanet.len == 1)
			var/obj/NPC/Bubbles/b = locate() in locate(286, 21, 5)
			if(b)
				b.StartWandering()
/mob/Player/proc/HandleGrandKaiPlanet()
	if(!(src in onGrandKaiPlanet))
		onGrandKaiPlanet += src
		hud_elements["Catch2"] = new/obj/Hud/Catch2(client)
		if(onGrandKaiPlanet.len == 1)
			var/obj/NPC/Bubble_Gum/b = locate() in oview(src)
			if(b)
				b.StartWandering()
/mob/Player/proc/HandleGregoryPlanet()
	if(!(src in onGregoryPlanet))
		onGregoryPlanet += src
		hud_elements["Hammer"] = new/obj/Hud/Hammer(client)
		if(onGregoryPlanet.len == 1)
			var/obj/NPC/Gregory_Speed/b = locate() in locate(217, 35, 5)
			if(b)
				b.StartWandering()
/mob/Player/proc/ApplyPlayerEffects()
	ApplyAura()
	ApplyDefenseDebuffs()
	ApplyArenaRules()
	ApplyKaiokenRevert()
	ApplySpaceExit()
	HandleGuildBaseExit()
	ResetBebiRace()
/mob/Player/proc/ApplyAura()
	if(auraon && transformedlvl)
		Add_Aura("Transform2")
/mob/Player/proc/ApplyDefenseDebuffs()
	if(energybarrier)
		defense -= 150
	if(energyshield)
		dodge -= 50
/mob/Player/proc/ApplyArenaRules()
	if(arena)
		loc = locate(270, 60, 2)
		safezone = 1
/mob/Player/proc/ApplyKaiokenRevert()
	if(Kaioken)
		Kaioken = 0
		kipower -= 25
		strength -= 25
		defense += 5
/mob/Player/proc/ApplySpaceExit()
	if(inspace)
		TravelLogout(src)
/mob/Player/proc/HandleGuildBaseExit()
	if(inguild_base.Find(src))
		inguild_base -= src
		safezone = 0
		loc = locate(37, 26, 1)
/mob/Player/proc/ResetBebiRace()
	if(race == "Bebi")
		swapped = null
		icon = skin
		hairstyle = null
		hair = null
		overlays = null
		if(transformedlvl)
			Revert_Back()
/mob/Player/proc/FinalizePlayerState()
	CheckIfAnyClothesStored()
	ApplyOverlays()
	if(admin)
		Check_Admin(admin_rank)
/mob/Player/proc/ApplyOverlays()
	var/m = src
	var/overlayList = list(hair, tail, eyes, electricity, features)
	for(var/overlay in overlayList)
		if(overlay)
			if(!(overlay in m:overlays))
				m:overlays += overlay
/mob/Player/proc/ResetStates()
	var/mob/Player/m = src
	if(m.flying)
		var/obj/Technique/T = m.learnedTechniques["Fly"]
		m.flying = 0
		SetFlyingState(m, 0)
		Handle_Aura(m)
		T.Add_Cooldown(m)
		m.AddGameLog("<font color=white>You were forced to stop flying")
	if(m.poweruping)
		Stop_Power_Up(m, "You were forced to stop powering up")
	if(m.resting)
		Stop_Rest(m, "You were forced to stop resting")
	if(m.meditating)
		Stop_Meditate(m, "You were forced to stop meditate")
	if(m.transforming)
		m.transforming = 0
		m.AddGameLog("<font color=orange> You were forced to stop transforming")
/mob/Player/proc/Check_Dragonballs(db_type)
	var/required_count = db_type == "Earth" ? 7 : 7
	var/current_count = 0
	for(var/obj/Items/Dragonballs/O in contents)
		if(O.db_type == db_type)
			current_count++
	if(current_count >= required_count)
		for(var/mob/Player/g in logged_in_players)
			g.AddChatMessage("<font color=green>~[src] has gathered all seven [db_type] Dragonballs and may now summon the eternal dragon!")
/mob/Player/proc/Dragonball_Timer()
	set waitfor = 0
	while(earthwishtime > 0 || namekwishtime > 0)
		sleep(3600)
		if(earthwishtime > 0)
			earthwishtime--
		if(namekwishtime > 0)
			namekwishtime--
/mob/Player/proc/HandleWish(wish_type)
	set hidden = 1
	var/db_type_info = planet == "Earth" ? list("Earth Dragonballs", 60, "Shenron") : list("Namek Dragonballs", 30, "Porunga")
	var/dragonball_name = db_type_info[1]
	var/wish_timer = db_type_info[2]
	var/dragon_name = db_type_info[3]
	winshow(src, "WishWindow", 0)
	switch(wish_type)
		if("Exp")
			var/exp_crystals = planet == "Earth" ? 3 : 1
			for(var/i = 1 to exp_crystals)
				contents += new/obj/Items/Crystals/ExpCrystal()
			AddGameLog("You gain [exp_crystals] Exp Crystal(s) from [dragon_name]")
		if("Zenni")
			var/zenni_bonus = planet == "Earth" ? rand(10000, 25000) : rand(5000, 15000)
			zenni += zenni_bonus
			AddGameLog("You gain [zenni_bonus] Zenni from [dragon_name]")
		if("Coins")
			var/coin_bonus = planet == "Earth" ? rand(10000, 25000) : rand(5000, 15000)
			coins += coin_bonus
			AddGameLog("You gain [coin_bonus] Coins from [dragon_name]")
	ScatterDragonballs(planet)
	for(var/mob/Player/g in logged_in_players)
		g.AddChatMessage("<font color=green>~The [dragonball_name] scatter around the world as [dragon_name] departs.")
	if(planet == "Earth")
		earthwishtime = wish_timer
	else namekwishtime = wish_timer
	if(earthwishtime > 0 || namekwishtime > 0)
		spawn(0)
			Dragonball_Timer()
/mob/Player/proc/ScatterDragonballs(db_type)
	for(var/obj/Items/Dragonballs/O in contents)
		if(O.db_type == db_type)
			del(O)
/mob/Player/proc/Jail_Timer()
	set waitfor = 0
	if(!jailed)
		return
	while(jailed)
		sleep(600)
		jailtime--
		if(jailtime <= 0)
			Release_From_Jail()
			break
/mob/Player/proc/Release_From_Jail()
	jailtime = 0
	jailed = 0
	loc = locate(187, 210, 1)
	safezone = 0
	mutereason = null
	planet = "Earth"
	JailList -= client.address
	for(var/mob/Player/g in logged_in_players)
		g.AddChatMessage("[alert] [src] ([key]) has been unjailed")
/mob/Player/proc/Auto_Jail()
	if(!client || !jailed && key in JailList && client.address in JailList)
		var/time = 60
		var/reason = "Jail Avoid"
		var/random_loc = pick(locate(244, 79, 5), locate(252, 79, 5), locate(260, 79, 5))
		loc = random_loc
		safezone = 0
		jailed = 1
		jailtime = time
		jailreason = "[reason]; Jailed by Auto-Jail-Check; Original Time: [time] Minutes"
		planet = "Earth"
		for(var/mob/Player/g in logged_in_players)
			g.AddChatMessage("[alert] [src] ([key]) has been auto-jailed for [time] minutes for [reason]")
		Jail_Timer()
/mob/Player/proc/Mute_Timer()
	set waitfor = 0
	if(!muted)
		return
	while(muted)
		sleep(600)
		mutetime--
		if(mutetime <= 0)
			Unmute_Player()
			break
/mob/Player/proc/Auto_Mute()
	if(muted)
		return
	if((key in MuteListKey) || (client.address in MuteList))
		var/time = 60
		var/reason = "Mute Avoid"
		for(var/mob/Player/g in logged_in_players)
			g.AddChatMessage("<font color=red>[src] ([key]) has been auto-muted for [time] minutes due to [reason].")
		muted = 1
		mutetime = time
		mutereason = "[reason]; Muted by Auto-Mute-Check; Original Time: [time] Minutes"
		Mute_Timer()
/mob/Player/proc/Unmute_Player()
	if(!muted)
		AddGameLog("<font color=orange>[src] is not muted!</font>")
		return
	mutetime = 0
	muted = 0
	mutereason = null
	if(client.address in MuteList)
		MuteList -= client.address
	if(key in MuteListKey)
		MuteListKey -= key
	for(var/mob/Player/g in logged_in_players)
		g.AddChatMessage("[g.alert]<font color=green>[src] ([key]) has been unmuted.")
/mob/Player/proc/OpengCreationWindow()
	set hidden = 1
	var/visible
	var/mob/Player/m = src
	visible = winget(m, "guildCreation", "is-visible")
	if(visible == "true")
		winshow(m, "guildCreation", 0)
	else
		CenterWindow("guildCreation", 400, 330)
		m.ShowGuildCreation()
/mob/Player/proc/ShowGuildCreation(charter as obj)
	var/html
	html = "\n    <html>\n    <head>\n        <meta charset='UTF-8'>\n        <style>\n            body {\n                background: linear-gradient(to bottom, #0c0f17, #121b29);\n                color: #e5e5e5;\n                font-family: 'Orbitron', sans-serif;\n                padding: 20px;\n                text-align: center;\n            }\n            input, button {\n                background: #1a1f2b;\n                color: #00eaff;\n                border: 1px solid #00eaff;\n                border-radius: 6px;\n                padding: 6px 12px;\n                margin: 6px;\n                font-family: monospace;\n            }\n            button:hover {\n                background: #00eaff22;\n            }\n            h2 {\n                color: #00eaff;\n                text-shadow: 0 0 5px #00eaffaa;\n                margin-bottom: 20px;\n            }\n            .error-message {\n                background: rgba(255, 76, 76, 0.2);\n                color: #FF4C4C;\n                border: 1px solid #FF4C4C;\n                border-radius: 5px;\n                padding: 8px;\n                font-size: 12px;\n                margin: 10px 0;\n                display: none; /* Skrito, dokler ni napake */\n            }\n            .char-count {\n                color: #00eaff;\n                font-size: 12px;\n                margin-bottom: 5px;\n            }\n            .confirmation-dialog {\n                position: fixed;\n                top: 0;\n                left: 0;\n                width: 100%;\n                height: 100%;\n                background: rgba(0, 0, 0, 0.8);\n                display: none;\n                justify-content: center;\n                align-items: center;\n            }\n            .confirmation-box {\n                background: #1a1f2b;\n                border: 2px solid #00eaff;\n                border-radius: 10px;\n                padding: 20px;\n                text-align: center;\n                box-shadow: 0 0 10px #00eaffaa;\n            }\n            .confirmation-box p {\n                color: #e5e5e5;\n                margin-bottom: 15px;\n            }\n            .confirmation-box button {\n                margin: 0 10px;\n            }\n        </style>\n        <link href='https://fonts.googleapis.com/css2?family=Orbitron:wght@400;700&display=swap' rel='stylesheet'>\n    </head>\n    <body>\n        <h2>Guild Charter Creation</h2>\n        <div id='errorMessage' class='error-message'></div>\n        <div id='guildNameCharCount' class='char-count'>Characters: 0/20</div>\n        <input type='text' id='guild_name' placeholder='Guild Name (Max 20)' maxlength='20' onkeyup='updateCharCount()'><br>\n        <div id='guildTagCharCount' class='char-count'>Characters: 0/3</div>\n        <input type='text' id='guild_tag' placeholder='Guild Tag (Max 3)' maxlength='3' onkeyup='updateCharCount()'><br>\n\n        <button onclick='showConfirmation()'>Submit</button>\n        <button onclick='cancelGuild()'>Cancel</button>\n\n        <div id='confirmationDialog' class='confirmation-dialog'>\n            <div class='confirmation-box'>\n                <p>Are you sure you wish to submit your guild charter?</p>\n                <button onclick='confirmSubmit()'>Yes</button>\n                <button onclick='hideConfirmation()'>No</button>\n            </div>\n        </div>\n\n        <script>\n            function updateCharCount() {\n                var name = document.getElementById('guild_name').value;\n                var tag = document.getElementById('guild_tag').value;\n                document.getElementById('guildNameCharCount').innerHTML = 'Characters: ' + name.length + '/20';\n                document.getElementById('guildTagCharCount').innerHTML = 'Characters: ' + tag.length + '/3';\n            }\n\n            function showConfirmation() {\n                var name = document.getElementById('guild_name').value;\n                var tag = document.getElementById('guild_tag').value;\n                var errorDiv = document.getElementById('errorMessage');\n\n                // Počisti prejšnjo napako\n                errorDiv.style.display = 'none';\n                errorDiv.innerHTML = '';\n\n                // Preveri, ali so vnosi veljavni\n                if(name.length < 1 || tag.length < 1) {\n                    errorDiv.innerHTML = 'Name and Tag must be filled!';\n                    errorDiv.style.display = 'block';\n                    return;\n                }\n\n                // Prikaži potrditveni dialog\n                document.getElementById('confirmationDialog').style.display = 'flex';\n            }\n\n            function showError(v) {\n            \tdocument.getElementById('confirmationDialog').style.display = 'none';\n            \tvar errorDiv = document.getElementById('errorMessage')\n                // Počisti prejšnjo napako\n                errorDiv.style.display = 'none';\n                errorDiv.innerHTML = '';\n\n                errorDiv.innerHTML = v;\n                errorDiv.style.display = 'block';\n\n\n                return;\n            }\n\n\n            function hideConfirmation() {\n                document.getElementById('confirmationDialog').style.display = 'none';\n            }\n\n            function confirmSubmit() {\n                var name = document.getElementById('guild_name').value;\n                var tag = document.getElementById('guild_tag').value;\n                window.location.href = `byond://winset?id=;command=GuildSubmit \"${name}\" \"${tag}\"`;\n\n            }\n\n            function cancelGuild() {\n                window.location.href = `byond://winset?id=;command=Cancel`;\n            }\n        </script>\n    </body>\n    </html>\n    "
	src << browse(html, "window=guildCreation.gCreationBrowser")
/mob/Player/proc/CreateGuildFinal(mob/Player/m as mob, name, tag)
	winshow(m, "guildCreation", 0)
	var/obj/Items/Guild_Objects/Guild_Approved/G = new()
	G.name = name
	G.leader = "[m] {[m.key]}"
	G.title = "[G.name]'s Guild Page"
	G.loc = locate(1, 1, 2)
	m.guildname = G.name
	m.guildtag = "<font color=#66CD00>\[[tag]\]</font>"
	m.guild = 1
	m.guildrank = "Leader"
	m.guildlevel = 5
	m.Give_Guild_Verbs()
	var/obj/Items/Guild_Objects/Guild_Unapproved/O = locate() in m.contents
	if(O)
		m.contents -= O
		del(O)
	m.UpdateBag()
	for(var/mob/Player/g in logged_in_players)
		g.AddChatMessage("<font color=#66CD00>Guild Alert: </font color>The guild '[G.name]', led by [m.myName], has been formed")
	m << output("", "chatWindow.mainChat:toggleGuildButton(true)")
/mob/Player/proc/Guild()
	var/player_key = "[src] {[key]}"
	if(decruits.Find(player_key))
		Reset_Guild_Status()
		decruits.Remove(player_key)
		Notify_Decruit()
/mob/Player/proc/Reset_Guild_Status()
	guild = 0
	guildname = "N/A"
	guildtag = null
	guildrank = null
	guildlevel = 0
	Give_Guild_Verbs()
	winshow(src, "guildWindow", 0)
	src << output("", "chatWindow.mainChat:toggleGuildButton(true)")
/mob/Player/proc/Notify_Decruit()
	AddGameLog("<font color=#66CD00>Guild Alert: </font color>You have been decruited from your guild.")
/mob/Player/proc/Give_Guild_Verbs()
	verbs -= typesof(/mob/Player/Guild/verb)
	verbs -= typesof(/mob/Player/GuildAdmin/verb)
	if(guildrank in list("Member", "Co-Leader", "Leader"))
		verbs += typesof(/mob/Player/Guild/verb)
	if(guildrank in list("Co-Leader", "Leader"))
		verbs += typesof(/mob/Player/GuildAdmin/verb)
/mob/Player/proc/OpenHudBrowser()
	var/mypl = max(0, min(100, round(powerlevel / maxpowerlevel * 100)))
	var/myki = max(0, min(100, round(ki / maxki * 100)))
	var/myst = max(0, min(100, round(stamina / maxstamina * 100)))
	var/myexp = max(0, min(100, round(exp / maxexp * 100)))
	var/html = ""
	html += "\n<!DOCTYPE html>\n<html lang=\"en\">\n<head>\n    <meta charset=\"UTF-8\">\n    <link href=\"https://fonts.googleapis.com/css2?family=Orbitron:wght@400;700&display=swap\" rel=\"stylesheet\">\n    <link href=\"https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css\" rel=\"stylesheet\">\n    <style>\n        body {\n            margin: 0;\n            background: transparent;\n            font-family: 'Orbitron', sans-serif;\n            overflow: hidden;\n        }\n        .hud {\n            display: flex;\n            align-items: center;\n            background: linear-gradient(145deg, rgba(10, 15, 25, 0.95), rgba(20, 30, 50, 0.9));\n            border: 2px solid #00eaff;\n            padding: 8px;\n            width: 250px;\n            transform: scale(0.85);\n            transform-origin: top left;\n            position: relative;\n            box-shadow: 0 0 12px rgba(0, 234, 255, 0.5);\n            animation: pulse 4s infinite ease-in-out;\n        }\n        @keyframes pulse {\n            0%, 100% { box-shadow: 0 0 12px rgba(0, 234, 255, 0.5); }\n            50% { box-shadow: 0 0 18px rgba(0, 234, 255, 0.7); }\n        }\n        .portrait {\n            width: 54px;\n            height: 54px;\n            border: 3px solid #FF8C00;\n            border-radius: 50%;\n            position: relative;\n            overflow: hidden;\n            box-shadow: 0 0 8px rgba(255, 140, 0, 0.4);\n            margin-right: 8px;\n        }\n        .transform-bar {\n            position: absolute;\n            top: 0;\n            left: 0;\n            width: 100%;\n            height: 100%;\n            background: transparent;\n            border-radius: 50%;\n            overflow: hidden;\n            display: none;\n        }\n        .transform-bar.active {\n            display: block;\n            animation: transform-glow 0.8s infinite alternate;\n        }\n        .transform-fill {\n            position: absolute;\n            bottom: 0;\n            left: 0;\n            width: 100%;\n            height: 0%;\n            background: linear-gradient(to top, #FF4500, #FF8C00 50%, #FFA500);\n            transition: height 0.6s cubic-bezier(0.68, -0.55, 0.27, 1.55);\n            animation: water-ripple 1.2s infinite ease-in-out;\n        }\n        .transform-fill::before {\n            content: '';\n            position: absolute;\n            top: 0;\n            left: 0;\n            width: 100%;\n            height: 15%;\n            background: url('data:image/svg+xml;utf8,<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 100 10\"><path d=\"M0,5 C20,2 40,8 50,5 C60,2 80,8 100,5\" fill=\"none\" stroke=\"rgba(255,255,255,0.6)\" stroke-width=\"2\"/></svg>') no-repeat top;\n            background-size: 100% 100%;\n            animation: wave-surface 0.8s infinite ease-in-out;\n        }\n        .transform-fill::after {\n            content: '';\n            position: absolute;\n            top: 0;\n            left: 0;\n            width: 100%;\n            height: 100%;\n            background: url('data:image/svg+xml;utf8,<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 100 100\"><circle cx=\"20\" cy=\"80\" r=\"3\" fill=\"rgba(255,255,255,0.7)\"/><circle cx=\"40\" cy=\"90\" r=\"2\" fill=\"rgba(255,255,255,0.6)\"/><circle cx=\"60\" cy=\"85\" r=\"3.5\" fill=\"rgba(255,255,255,0.8)\"/><circle cx=\"80\" cy=\"75\" r=\"2\" fill=\"rgba(255,255,255,0.7)\"/></svg>') no-repeat center;\n            background-size: 100% 100%;\n            animation: bubbles 1.5s infinite ease-in-out;\n        }\n        @keyframes wave-surface {\n            0% { transform: translateY(0) scaleX(1); }\n            50% { transform: translateY(2%) scaleX(1.02); }\n            100% { transform: translateY(0) scaleX(1); }\n        }\n        @keyframes water-ripple {\n            0% { transform: translateY(0) scale(1); }\n            50% { transform: translateY(-2%) scale(1.01); }\n            100% { transform: translateY(0) scale(1); }\n        }\n        @keyframes bubbles {\n            0% { transform: translateY(0); opacity: 0.5; }\n            50% { transform: translateY(-15%); opacity: 0.8; }\n            100% { transform: translateY(0); opacity: 0.5; }\n        }\n        @keyframes transform-glow {\n            0% { box-shadow: 0 0 5px #FF8C00, inset 0 0 3px #FF8C00; }\n            100% { box-shadow: 0 0 12px #FF8C00, inset 0 0 6px #FF8C00; }\n        }\n        .bars {\n            flex: 1;\n            position: relative;\n        }\n        .bar {\n            background: linear-gradient(90deg, #1a2333, #2a3444);\n            border: 1px solid #00eaff;\n            border-radius: 3px;\n            overflow: hidden;\n            height: 6px;\n            margin-bottom: 4px;\n            position: relative;\n            box-shadow: inset 0 0 2px rgba(0, 234, 255, 0.2);\n        }\n        .bar.exp {\n            border: 1px solid #9932CC;\n            box-shadow: inset 0 0 2px rgba(153, 50, 204, 0.3);\n        }\n        .bar-label {\n            position: absolute;\n            left: -30px;\n            top: 50%;\n            transform: translateY(-50%);\n            font-size: 6px;\n            color: #00eaff;\n            text-shadow: 0 0 2px rgba(0, 234, 255, 0.5);\n            width: 25px;\n            text-align: right;\n        }\n        .bar.exp .bar-label {\n            color: #9932CC;\n            text-shadow: 0 0 2px rgba(153, 50, 204, 0.5);\n        }\n        .bar-fill {\n            height: 100%;\n            transition: width 0.4s cubic-bezier(0.68, -0.55, 0.27, 1.55);\n            position: relative;\n            overflow: hidden;\n            background-size: 150% 100%;\n            animation: energy-flow 2.5s infinite linear;\n        }\n        .bar-fill.exp-fill {\n            background: linear-gradient(to right, #9932CC, #BA55D3, #9932CC);\n            animation: water-flow 1.8s infinite ease-in-out;\n        }\n        .bar-fill.exp-fill::before {\n            content: '';\n            position: absolute;\n            top: 0;\n            left: 0;\n            width: 100%;\n            height: 100%;\n            background: url('data:image/svg+xml;utf8,<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 100 100\"><circle cx=\"30\" cy=\"80\" r=\"0.8\" fill=\"rgba(255,255,255,0.6)\"/><circle cx=\"50\" cy=\"90\" r=\"0.6\" fill=\"rgba(255,255,255,0.5)\"/></svg>') no-repeat center;\n            background-size: 100% 100%;\n            animation: bubbles 2s infinite ease-in-out;\n        }\n        .bar-fill::after {\n            content: '';\n            position: absolute;\n            top: 0;\n            left: 0;\n            width: 100%;\n            height: 100%;\n            background: linear-gradient(45deg, rgba(255, 255, 255, 0.2), transparent 50%, rgba(255, 255, 255, 0.2));\n            animation: shimmer 4s infinite linear;\n        }\n        .bar-fill.exp-fill::after {\n            background: linear-gradient(45deg, rgba(255, 255, 255, 0.2), transparent 50%, rgba(255, 255, 255, 0.2));\n            animation: shimmer 4s infinite linear;\n        }\n        @keyframes energy-flow {\n            0% { background-position: 0% 0; }\n            100% { background-position: 150% 0; }\n        }\n        @keyframes water-flow {\n            0% { transform: translateY(0) scale(1); }\n            50% { transform: translateY(-1%) scale(1.005); }\n            100% { transform: translateY(0) scale(1); }\n        }\n        @keyframes shimmer {\n            0% { transform: translateX(-100%); }\n            100% { transform: translateX(100%); }\n        }\n        .pl {\n            background: linear-gradient(to right, #ff3300, #ff6600, #ff3300);\n        }\n        .ki {\n            background: linear-gradient(to right, #0077ff, #00aaff, #0077ff);\n        }\n        .en {\n            background: linear-gradient(to right, #ffcc00, #ffee55, #ffcc00);\n        }\n        .lvl {\n            display: inline-block;\n            font-size: 10px;\n            color: #FFD700;\n            font-weight: bold;\n            text-shadow: 0 0 5px #00eaff, 0 0 8px #00eaff;\n            margin-bottom: 5px;\n            letter-spacing: 1px;\n            text-transform: uppercase;\n            transition: opacity 0.3s ease;\n        }\n        .lvl.fade-in {\n            animation: fade-in 0.3s ease;\n        }\n        @keyframes fade-in {\n            0% { opacity: 0; transform: translateY(-5px); }\n            100% { opacity: 1; transform: translateY(0); }\n        }\n        .buttons {\n            display: flex;\n            flex-direction: column;\n            gap: 4px;\n            margin-left: 6px;\n            align-items: center;\n        }\n        .btn {\n            background: linear-gradient(145deg, #1a2333, #2a3444);\n            border: 1px solid #00eaff;\n            color: #00eaff;\n            font-size: 11px;\n            padding: 3px 6px;\n            border-radius: 3px;\n            cursor: pointer;\n            text-align: center;\n            transition: all 0.3s ease;\n            position: relative;\n            overflow: hidden;\n            width: 40px;\n            box-shadow: 0 0 5px rgba(0, 234, 255, 0.3);\n        }\n        .btn:hover {\n            background: #00eaff;\n            color: #1a2333;\n            box-shadow: 0 0 10px #00eaff;\n            transform: translateY(-1px);\n        }\n        .btn:active {\n            transform: scale(0.95);\n        }\n        .btn::before {\n            content: '';\n            position: absolute;\n            top: 0;\n            left: -100%;\n            width: 100%;\n            height: 100%;\n            background: linear-gradient(90deg, transparent, rgba(0, 234, 255, 0.4), transparent);\n            transition: left 0.3s ease;\n        }\n        .btn:hover::before {\n            left: 100%;\n        }\n        @media (max-width: 360px) {\n            .hud { width: 250px; }\n            .portrait { width: 48px; height: 48px; }\n            .lvl { font-size: 12px; }\n            .bar { height: 7px; }\n            .transform-bar { width: 48px; height: 48px; }\n        }\n        @keyframes blink {\n            0%, 100% { opacity: 1; }\n            50% { opacity: 0.5; }\n        }\n        .bar-fill.blinking {\n            animation: blink 0.5s infinite ease-in-out;\n        }\n        .cooldown-box {\n            display: none;\n            justify-content: center;\n            align-items: center;\n            width: 18px;\n            height: 18px;\n            border-radius: 50%;\n            background: linear-gradient(145deg, rgba(255, 51, 51, 0.9), rgba(200, 0, 0, 0.8));\n            border: 2px solid #FF3333;\n            transition: all 0.3s ease;\n            box-shadow: 0 0 6px rgba(255, 51, 51, 0.4);\n            position: absolute;\n            top: 2px;\n            left: 2px; /* Začetna pozicija, prilagojena z JS */\n        }\n        .cooldown-box.active {\n            display: flex;\n            animation: pulse-glow 1.5s infinite ease-in-out;\n        }\n        .cooldown-box.low {\n            background: linear-gradient(145deg, rgba(255, 165, 0, 0.9), rgba(200, 100, 0, 0.8));\n            border: 2px solid #FFA500;\n            box-shadow: 0 0 6px rgba(255, 165, 0, 0.4);\n            animation: blink 0.5s infinite ease-in-out;\n        }\n        .cooldown-count {\n            font-size: 10px;\n            color: #fff;\n            text-shadow: 0 0 2px #000;\n            font-weight: bold;\n        }\n        @keyframes pulse-glow {\n            0% { transform: scale(1); box-shadow: 0 0 6px rgba(255, 51, 51, 0.4); }\n            50% { transform: scale(1.1); box-shadow: 0 0 10px rgba(255, 51, 51, 0.6); }\n            100% { transform: scale(1); box-shadow: 0 0 6px rgba(255, 51, 51, 0.4); }\n        }\n    </style>\n</head>\n<body>\n    <div class=\"hud\">\n        <div class=\"portrait\">\n            <div class=\"transform-bar\" id=\"transform-bar\">\n                <div class=\"transform-fill\" id=\"transform-fill\"></div>\n            </div>\n        </div>\n        <div class=\"bars\">\n            <div class=\"lvl\" id=\"level\">LVL: [level]</div>\n            <div class=\"bar\"><div class=\"bar-label\">PL</div><div class=\"bar-fill pl\" id=\"pl-bar\" style=\"width:[mypl]%\"></div></div>\n            <div class=\"bar\"><div class=\"bar-label\">KI</div><div class=\"bar-fill ki\" id=\"ki-bar\" style=\"width:[myki]%\"></div></div>\n            <div class=\"bar\"><div class=\"bar-label\">EN</div><div class=\"bar-fill en\" id=\"en-bar\" style=\"width:[myst]%\"></div></div>\n            <div class=\"bar exp\"><div class=\"bar-label\">EXP</div><div class=\"bar-fill exp-fill\" id=\"exp-bar\" style=\"width:[myexp]%\"></div></div>\n        </div>\n        <div class=\"buttons\">\n            <div class=\"btn\" onclick=\"AC()\">⚡ CS</div>\n            <div class=\"btn\" onclick=\"TS()\">🌌 TT</div>\n        </div>\n        <div class=\"cooldown-box\" id=\"cooldown-box\"><span class=\"cooldown-count\" id=\"cooldown-count\"></span></div>\n    </div>\n    <script>\n        function AC() {\n            window.location.href = \"byond://winset?id=;command=ACTS AC\";\n        }\n        function TS() {\n            window.location.href = \"byond://winset?id=;command=ACTS TS\";\n        }\n        function updateLevel(level) {\n\t\t    const levelDisplay = document.getElementById('level');\n\t\t    levelDisplay.innerText = \"LVL: \" + level;\n\t\t    levelDisplay.classList.add('fade-in');\n\t\t    setTimeout(() => levelDisplay.classList.remove('fade-in'), 300);\n\t\t}\n\n        function updatePL(value) {\n            const plBar = document.getElementById('pl-bar');\n            plBar.style.width = Math.min(value, 100) + '%';\n            if (value <= 15) {\n                plBar.classList.add('blinking');\n            } else {\n                plBar.classList.remove('blinking');\n            }\n        }\n        function updateKI(value) {\n            const kiBar = document.getElementById('ki-bar');\n            kiBar.style.width = Math.min(value, 100) + '%';\n            if (value <= 15) {\n                kiBar.classList.add('blinking');\n            } else {\n                kiBar.classList.remove('blinking');\n            }\n        }\n        function updateEN(value) {\n            const enBar = document.getElementById('en-bar');\n            enBar.style.width = Math.min(value, 100) + '%';\n            if (value <= 15) {\n                enBar.classList.add('blinking');\n            } else {\n                enBar.classList.remove('blinking');\n            }\n        }\n        function updateEXP(value) {\n            const expBar = document.getElementById('exp-bar');\n            expBar.style.width = Math.min(value, 100) + '%';\n            if (value >= 100) {\n                updateEXP(0);\n            }\n        }\n        function updateTransform(value) {\n            const transformBar = document.getElementById('transform-bar');\n            const transformFill = document.getElementById('transform-fill');\n            transformBar.classList.add('active');\n            transformFill.style.height = Math.min(value, 100) + '%';\n            if (value >= 100) {\n                setTimeout(() => {\n                    transformBar.classList.remove('active');\n                    transformFill.style.height = '0%';\n                }, 500);\n            }\n        }\n        function execute(cooldownValue) {\n            try {\n                const cooldownBox = document.getElementById('cooldown-box');\n                const cooldownCount = document.getElementById('cooldown-count');\n                const value = parseInt(cooldownValue);\n                if (value > 0) {\n                    cooldownBox.classList.add('active');\n                    cooldownCount.textContent = value;\n                    if (value <= 5) {\n                        cooldownBox.classList.add('low');\n                    } else {\n                        cooldownBox.classList.remove('low');\n                    }\n                } else {\n                    cooldownBox.classList.remove('active', 'low');\n                    cooldownCount.textContent = '';\n                }\n            } catch (e) {\n                console.error('Napaka pri obdelavi cooldowna:', e);\n            }\n        }\n    </script>\n</body>\n</html>\n\t\t\t\t"
	src << browse(html, "window=hudWindow.hudBrowser")
/mob/Player/proc/updateStats()
	var/mypl = max(0, min(100, round(powerlevel / maxpowerlevel * 100)))
	var/myki = max(0, min(100, round(ki / maxki * 100)))
	var/myst = max(0, min(100, round(stamina / maxstamina * 100)))
	var/myexp = max(0, min(100, round(exp / maxexp * 100)))
	var/mytrans = max(0, min(100, round(energy / maxenergy * 100)))
	src << output("", "hudWindow.hudBrowser:updatePL([mypl])")
	src << output("", "hudWindow.hudBrowser:updateKI([myki])")
	src << output("", "hudWindow.hudBrowser:updateEN([myst])")
	src << output("", "hudWindow.hudBrowser:updateEXP([myexp])")
	src << output("", "hudWindow.hudBrowser:updateTransform([mytrans])")
/mob/Player/proc/OpenotherHudBrowser()
	var/html = ""
	html += "\n<!DOCTYPE html>\n<html lang='sl'>\n<head>\n  <meta charset='UTF-8'>\n  <meta name='viewport' content='width=device-width, initial-scale=1.0'>\n  <title>HUD</title>\n  <link href='https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css' rel='stylesheet'>\n  <link href='https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css' rel='stylesheet'>\n  <style>\n    html, body {\n        margin: 0;\n        padding: 0;\n        background: #000;\n        width: 100%;\n        height: 100%;\n        overflow: hidden;\n        display: flex;\n        justify-content: center;\n        align-items: center;\n    }\n\n    .icon-container {\n        display: flex;\n        gap: 6px;\n        background: #000;\n        padding: 6px;\n        border-radius: 6px;\n        box-shadow: 0 0 12px rgba(0, 255, 255, 0.4);\n        border: 1px solid rgba(0, 255, 255, 0.2);\n    }\n\n    .icon-box {\n        display: flex;\n        justify-content: center;\n        align-items: center;\n        width: 22px;\n        height: 22px;\n        border-radius: 5px;\n        cursor: pointer;\n        transition: all 0.3s ease;\n        background: rgba(0, 0, 0, 0.4);\n    }\n\n    .icon-box:hover {\n        transform: scale(1.2);\n        background: #00f7ff33;\n        box-shadow: 0 0 10px #00f7ff;\n    }\n\n    .icon-box i {\n        font-size: 1.0rem;\n        color: #00f7ff;\n    }\n\n    .icon-box:hover i {\n        color: #00b7eb;\n    }\n  </style>\n</head>\n<body>\n  <div class='icon-container'>\n    <div class='icon-box' onclick='OpenBAG()'><i class='bi bi-bag-fill'></i></div>\n    <div class='icon-box' onclick='OpenQuests()'><i class='bi bi-book-fill'></i></div>\n    <div class='icon-box' onclick='OpenSettings()'><i class='bi bi-gear-fill'></i></div>\n    <div class='icon-box' onclick='OpenSaga()'><i class='bi bi-journal-bookmark-fill'></i></div>\n    <div class='icon-box' onclick='OpenCompass()'><i class='bi bi-compass-fill'></i></div>\n\n  </div>\n\n<script>\nfunction OpenBAG(){\n\twindow.location.href = \"byond://winset?id=;command=MenuOpen _bag\";\n}\n\nfunction OpenQuests(){\n\twindow.location.href = \"byond://winset?id=;command=MenuOpen _quest\";\n}\n\nfunction OpenSettings(){\n\twindow.location.href = \"byond://winset?id=;command=MenuOpen _settings\";\n}\n\nfunction OpenSaga(){\n\twindow.location.href = \"byond://winset?id=;command=MenuOpen _saga\";\n}\nfunction OpenCompass(){\n\twindow.location.href = \"byond://winset?id=;command=MenuOpen _compass\";\n}\n</script>\n</body>\n</html>\n"
	src << browse(html, "window=otherhudWindow.otherhudBrowser")
/mob/Player/proc/Level_Up()
	set waitfor = 0
	if(level == 200)
		exp = maxexp
	while(exp >= maxexp && level < 200)
		var/rollover_exp = exp - maxexp
		level++
		exp = max(0, rollover_exp)
		maxexp = round(340 + level ** 2.6 * 3)
		IncreasePowerlevel()
		IncreaseKiAndStamina()
		IncreasePoints()
		Indicator_LvLup()
		UpdateHud()
		sleep(rand(1, 2))
	getTechniques()
	src << output("", "hudWindow.hudBrowser:updateLevel([level])")
/mob/Player/proc/getTechniques()
	var/technique_data = list("Transform" = list("level" = 25, "path" = /obj/Technique/Transform), "Revert" = list("level" = 25, "path" = /obj/Technique/Transform), "Sense" = list("level" = 7, "path" = /obj/Technique/Sense), "Meditate" = list("level" = 10, "path" = /obj/Technique/Meditate), "InstantTransmission" = list("level" = 12, "path" = /obj/Technique/InstantTransmission))
	for(var/tech_name in technique_data)
		if(!learnedTechniques[tech_name] && level >= technique_data[tech_name]["level"])
			var/type = technique_data[tech_name]["path"]
			var/tech = new type
			learnedTechniques[tech_name] = tech
/mob/Player/proc/IncreasePowerlevel()
	maxpowerlevel += 570
	powerlevel = min(powerlevel, maxpowerlevel)
/mob/Player/proc/IncreaseKiAndStamina()
	maxki += 50
	maxstamina += 50
	ki = min(ki, maxki)
	stamina = min(stamina, maxstamina)
/mob/Player/proc/IncreasePoints()
	techniquePoints += 2
	battlepoints += 3
/mob/Player/proc/loadDefault()
	categories = list("Interaction commands" = list("Casino Play" = "p", "Scouter Scan" = "", "Get" = "g", "Talk" = "x", "Body Swap" = "", "Body Return" = "", "HealMe" = "b", "LevelUp" = "n"), "Movement" = list("North" = "north", "South" = "south", "East" = "east", "West" = "west"), "Passive attacks" = list("Punch" = "q", "Fly" = "f", "Transform" = "", "Revert" = "", "Instant Transmission" = "", "Rest" = "v", "Power Up" = "c", "Kaioken" = "", "Sense" = "", "Meditate" = ""), "Ki attacks" = list("Ki Blast" = "", "Energy Dan" = "", "Crusher Ball" = "", "Kamehameha" = "", "Buster Cannon" = "", "Big Bang" = "", "Beam Cannon" = "", "Ki Sword" = "", "Ten X Kamehameha" = ""), "Melee attacks" = list("Focused Punch" = "", "Wolf Fang Fist" = "", "Zanzoken" = "", "Dragon Fist" = "", "Dash" = "", "Ki Punch" = "", "Dynamite Punch" = "", "Shock Wave" = "", "Golden Dragon Fist" = ""), "Def attacks" = list("Throw" = "", "Solar Flare" = "", "Confuse Wave" = "", "Energy Barrier" = "", "Energy Rings" = "", "Illusion" = "", "Energy Shield" = "", "Hana Gaeshi" = "", "Energy Ball" = ""))
/mob/Player/proc/GetAllCommandsWithKeys()
	var/all_commands = list()
	for(var/category in categories)
		var/commands = categories[category]
		for(var/command in commands)
			all_commands[command] = commands[command]
	return all_commands
/mob/Player/proc/AddBinding(category, command, is_new_category)
	if(!category || !command)
		return
	var/safe_category = replacetext(category, " ", "_")
	var/html = ""
	if(is_new_category)
		html += "\n                <div class='category-title' id='title-[safe_category]'>\n                    [category]\n                    <a href='javascript:void(0);' class='btn-custom btn-delete' onclick='showDeleteCategoryModal(\"[category]\")'>\n                        <i class='fas fa-trash'></i> Delete\n                    </a>\n                </div>\n                <div class='row' id='category-[safe_category]'>\n            "
	html += "\n            <div class='col-6 mb-1'>\n                <div class='command-row'>\n\t                <button type='button' class='btn-custom btn-delete command-close' onclick='showDeleteCommandModal(\"[category]\", \"[command]\")'>\n\t\t\t\t\t    <i class='fas fa-trash'></i>\n\t\t\t\t\t</button>\n                    <div class='row align-items-center'>\n                        <div class='col-6 command-name'>[command]</div>\n                        <div class='col-2 command-key empty'>NONE</div>\n                        <div class='col-4'>\n                            <a href='javascript:void(0);' class='btn-custom btn-change' onclick='showChangeModal(\"[category]\", \"[command]\", \"\")'>\n                                <i class='fas fa-edit'></i> Change\n                            </a>\n                        </div>\n                    </div>\n                </div>\n            </div>\n        "
	if(is_new_category)
		html += "</div>"
	var/params2 = list2params(list(html, category))
	if(is_new_category)
		src << output("[params2]", "macrosWindow.macrobrowser:addBindingRow")
	else UpdateKeybindsBrowser()
	var/params = list2params(list(command))
	src << output("[params]", "macrosWindow.macrobrowser:removeCommandOption")
/mob/Player/proc/UpdateKeybindsBrowser()
	var/html
	html = "\n        <html>\n        <head>\n            <meta charset='UTF-8'>\n            <link href='https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css' rel='stylesheet' integrity='sha384-T3c6CoIi6uLrA9TneNEoa7RxnatzjcDSCmG1MXxSR1GAsXEV/Dwwykc2MPK8M2HN' crossorigin='anonymous'>\n            <link href='https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css' rel='stylesheet'>\n            <style>\n\t\t\t\thtml, body {\n\t\t\t\t    margin: 0;\n\t\t\t\t    padding: 0;\n\t\t\t\t    width: 100%;\n\t\t\t\t    min-height: 100vh;\n\t\t\t\t    background: linear-gradient(135deg, #0a0f1a, #1c2526);\n\t\t\t\t    color: #e0e0e0;\n\t\t\t\t    font-family: 'Poppins', sans-serif;\n\t\t\t\t    display: flex;\n\t\t\t\t    flex-direction: column;\n\t\t\t\t}\n\t\t\t\tbody {\n\t\t\t\t    flex: 1;\n\t\t\t\t}\n\t\t\t\tbody::-webkit-scrollbar {\n\t\t\t\t    width: 6px;\n\t\t\t\t}\n\t\t\t\tbody::-webkit-scrollbar-track {\n\t\t\t\t    background: #1a2333;\n\t\t\t\t    border-radius: 3px;\n\t\t\t\t}\n\t\t\t\tbody::-webkit-scrollbar-thumb {\n\t\t\t\t    background: #00d4ff;\n\t\t\t\t    border-radius: 3px;\n\t\t\t\t    box-shadow: 0 0 2px rgba(0, 212, 255, 0.4);\n\t\t\t\t}\n\t\t\t\t.container {\n\t\t\t\t    width: 100%;\n\t\t\t\t    min-height: 100%;\n\t\t\t\t    background: rgba(15, 20, 30, 0.98);\n\t\t\t\t    border: 1px solid #00d4ff;\n\t\t\t\t    border-radius: 8px;\n\t\t\t\t    box-shadow: 0 0 12px rgba(0, 212, 255, 0.15);\n\t\t\t\t    padding: 12px;\n\t\t\t\t    box-sizing: border-box;\n\t\t\t\t    overflow-y: auto;\n\t\t\t\t    scrollbar-width: thin;\n\t\t\t\t    scrollbar-color: #00d4ff #1a2333;\n\t\t\t\t}\n\t\t\t\t.container::-webkit-scrollbar {\n\t\t\t\t    width: 6px;\n\t\t\t\t}\n\t\t\t\t.container::-webkit-scrollbar-track {\n\t\t\t\t    background: #1a2333;\n\t\t\t\t    border-radius: 3px;\n\t\t\t\t}\n\t\t\t\t.container::-webkit-scrollbar-thumb {\n\t\t\t\t    background: #00d4ff;\n\t\t\t\t    border-radius: 3px;\n\t\t\t\t    box-shadow: 0 0 2px rgba(0, 212, 255, 0.4);\n\t\t\t\t}\n\t\t\t\t.header {\n\t\t\t\t    text-align: center;\n\t\t\t\t    color: #ffd700;\n\t\t\t\t    font-size: 18px;\n\t\t\t\t    font-weight: 600;\n\t\t\t\t    text-transform: uppercase;\n\t\t\t\t    text-shadow: 0 0 3px rgba(0, 212, 255, 0.4);\n\t\t\t\t    padding: 6px 0;\n\t\t\t\t    border-bottom: 1px solid #00d4ff;\n\t\t\t\t    margin-bottom: 12px;\n\t\t\t\t    animation: glow 2s ease-in-out infinite alternate;\n\t\t\t\t}\n\t\t\t\t.category-title {\n\t\t\t\t    color: #00d4ff;\n\t\t\t\t    font-size: 16px;\n\t\t\t\t    font-weight: 500;\n\t\t\t\t    text-shadow: 0 0 2px rgba(0, 212, 255, 0.3);\n\t\t\t\t    margin-top: 12px;\n\t\t\t\t    margin-bottom: 6px;\n\t\t\t\t    padding-bottom: 2px;\n\t\t\t\t    border-bottom: 1px solid #00d4ff80;\n\t\t\t\t    display: flex;\n\t\t\t\t    justify-content: space-between;\n\t\t\t\t    align-items: center;\n\t\t\t\t}\n\t\t\t\t.command-row {\n\t\t\t\t    position: relative;\n\t\t\t\t    background: linear-gradient(145deg, #1a2333, #2b3a4d);\n\t\t\t\t    border: 1px solid #00d4ff80;\n\t\t\t\t    border-radius: 6px;\n\t\t\t\t    margin-bottom: 6px;\n\t\t\t\t    padding: 6px;\n\t\t\t\t    box-shadow: 0 0 3px rgba(0, 212, 255, 0.1);\n\t\t\t\t    transition: all 0.3s ease;\n\t\t\t\t}\n\t\t\t\t.command-row:hover {\n\t\t\t\t    transform: translateY(-2px);\n\t\t\t\t    box-shadow: 0 0 6px rgba(0, 212, 255, 0.25);\n\t\t\t\t    background: linear-gradient(145deg, #2b3a4d, #3c5266);\n\t\t\t\t}\n\t\t\t\t.command-row.changed {\n\t\t\t\t    animation: pulse 0.5s ease;\n\t\t\t\t    border-color: #ffd700;\n\t\t\t\t    box-shadow: 0 0 8px rgba(255, 215, 0, 0.4);\n\t\t\t\t}\n\t\t\t\t.command-name {\n\t\t\t\t    font-size: 12px;\n\t\t\t\t    color: #e0e0e0;\n\t\t\t\t    font-weight: 500;\n\t\t\t\t    padding-left: 40px; /* ali več po želji */\n\t\t\t\t}\n\t\t\t\t.command-key {\n\t\t\t\t    font-size: 12px;\n\t\t\t\t    color: #00d4ff;\n\t\t\t\t    font-weight: 500;\n\t\t\t\t    text-shadow: 0 0 2px rgba(0, 212, 255, 0.3);\n\t\t\t\t    background: rgba(0, 212, 255, 0.2);\n\t\t\t\t    padding: 4px 6px;\n\t\t\t\t    border-radius: 3px;\n\t\t\t\t    text-align: center;\n\t\t\t\t    text-transform: uppercase;\n\t\t\t\t    width: 40px;\n\t\t\t\t    display: inline-block;\n\t\t\t\t}\n\t\t\t\t.command-key.empty {\n\t\t\t\t    color: #6c757d;\n\t\t\t\t    background: rgba(108, 117, 125, 0.2);\n\t\t\t\t    text-shadow: none;\n\t\t\t\t}\n\t\t\t\t.command-key.changed {\n\t\t\t\t    background: #ffd700;\n\t\t\t\t    color: #1a2333;\n\t\t\t\t    text-shadow: 0 0 2px rgba(255, 215, 0, 0.5);\n\t\t\t\t    animation: keyGlow 0.5s ease;\n\t\t\t\t}\n\t\t\t\t.btn-custom {\n\t\t\t\t    font-size: 10px;\n\t\t\t\t    padding: 4px 6px;\n\t\t\t\t    font-weight: 500;\n\t\t\t\t    border-radius: 3px;\n\t\t\t\t    transition: all 0.3s ease;\n\t\t\t\t    text-decoration: none;\n\t\t\t\t    border: 1px solid #00d4ff;\n\t\t\t\t    box-shadow: 0 0 2px rgba(0, 212, 255, 0.15);\n\t\t\t\t    display: inline-flex;\n\t\t\t\t    align-items: center;\n\t\t\t\t    gap: 3px;\n\t\t\t\t}\n\t\t\t\t.btn-change {\n\t\t\t\t    background: linear-gradient(to right, #17a2b8, #138496);\n\t\t\t\t    color: #ffffff;\n\t\t\t\t}\n\t\t\t\t.btn-change:hover {\n\t\t\t\t    background: linear-gradient(to right, #138496, #117a8b);\n\t\t\t\t    transform: scale(1.05);\n\t\t\t\t    box-shadow: 0 0 4px rgba(23, 162, 184, 0.4);\n\t\t\t\t}\n\t\t\t\t.btn-add {\n\t\t\t\t    background: linear-gradient(to right, #32cd32, #28a428);\n\t\t\t\t    color: #ffffff;\n\t\t\t\t}\n\t\t\t\t.btn-add:hover {\n\t\t\t\t    background: linear-gradient(to right, #28a428, #1e7b1e);\n\t\t\t\t    transform: scale(1.05);\n\t\t\t\t    box-shadow: 0 0 4px rgba(50, 205, 50, 0.4);\n\t\t\t\t}\n\t\t\t\t.btn-cancel {\n\t\t\t\t    background: linear-gradient(to right, #6c757d, #5a6268);\n\t\t\t\t    color: #ffffff;\n\t\t\t\t}\n\t\t\t\t.btn-cancel:hover {\n\t\t\t\t    background: linear-gradient(to right, #5a6268, #495057);\n\t\t\t\t    transform: scale(1.05);\n\t\t\t\t    box-shadow: 0 0 4px rgba(108, 117, 125, 0.4);\n\t\t\t\t}\n\t\t\t\t.btn-confirm {\n\t\t\t\t    background: linear-gradient(to right, #dc3545, #c82333);\n\t\t\t\t    color: #ffffff;\n\t\t\t\t}\n\t\t\t\t.btn-confirm:hover {\n\t\t\t\t    background: linear-gradient(to right, #c82333, #bd2130);\n\t\t\t\t    transform: scale(1.05);\n\t\t\t\t    box-shadow: 0 0 4px rgba(220, 53, 69, 0.4);\n\t\t\t\t}\n\t\t\t\t.btn-delete {\n\t\t\t\t    background: linear-gradient(to right, #ff4d4d, #cc0000);\n\t\t\t\t    color: #ffffff;\n\t\t\t\t}\n\t\t\t\t.btn-delete:hover {\n\t\t\t\t    background: linear-gradient(to right, #cc0000, #b30000);\n\t\t\t\t    transform: scale(1.2);\n\t\t\t\t    box-shadow: 0 0 4px rgba(255, 77, 77, 0.4);\n\t\t\t\t}\n\t\t\t\t.command-close {\n\t\t\t\t    position: absolute;\n\t\t\t\t    top: 8px;\n\t\t\t\t    left: 5px; /* namesto right */\n\t\t\t\t    font-size: 14px;\n\t\t\t\t    opacity: 0.7;\n\t\t\t\t    transition: all 0.3s ease;\n\t\t\t\t    padding: 2px 4px;\n\t\t\t\t    border-radius: 2px;\n\t\t\t\t}\n\n\t\t\t\t.command-close:hover {\n\t\t\t\t    opacity: 1;\n\t\t\t\t    transform: scale(1.2);\n\t\t\t\t}\n                .btn-add2 {\n\t\t\t\t    background: linear-gradient(to right, #32aecd, #28a0a4);\n\t\t\t\t    color: #ffffff;\n\t\t\t\t}\n\n\t\t\t\t.btn-add2:hover {\n\t\t\t\t    background: linear-gradient(to right, #288ba4, #1e6d7b);\n\t\t\t\t    transform: scale(1.05);\n\t\t\t\t    box-shadow: 0 0 4px rgba(59, 185, 207, 0.4);\n\t\t\t\t}\n\t\t\t\t.input-group {\n\t\t\t\t    display: flex;\n\t\t\t\t    gap: 8px;\n\t\t\t\t    margin-bottom: 12px;\n\t\t\t\t    flex-wrap: wrap;\n\t\t\t\t    background: rgba(26, 35, 51, 0.95);\n\t\t\t\t    padding: 12px;\n\t\t\t\t    border-radius: 6px;\n\t\t\t\t    border: 1px solid #00d4ff66;\n\t\t\t\t    box-shadow: inset 0 0 2px rgba(0, 212, 255, 0.1);\n\t\t\t\t}\n\t\t\t\t.category-input, .command-select, .key-input {\n\t\t\t\t    background: #1a2333;\n\t\t\t\t    color: #e0e0e0;\n\t\t\t\t    border: 1px solid #00d4ff;\n\t\t\t\t    border-radius: 3px;\n\t\t\t\t    padding: 6px;\n\t\t\t\t    font-size: 12px;\n\t\t\t\t    transition: all 0.3s ease;\n\t\t\t\t    text-transform: uppercase;\n\t\t\t\t}\n\t\t\t\t.category-input, .command-select {\n\t\t\t\t    width: 140px;\n\t\t\t\t}\n\t\t\t\t.category-input:focus, .command-select:focus, .key-input:focus {\n\t\t\t\t    outline: none;\n\t\t\t\t    box-shadow: 0 0 4px rgba(0, 212, 255, 0.3);\n\t\t\t\t    border-color: #00f0ff;\n\t\t\t\t}\n\t\t\t\t.command-select {\n\t\t\t\t\tmax-height: 35%; /* višina samega select boxa */\n\t\t\t\t    background: #1a2333 url('data:image/svg+xml;utf8,<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"10\" height=\"10\" viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"#00d4ff\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"><polyline points=\"6 9 12 15 18 9\"></polyline></svg>') no-repeat right 6px center;\n\t\t\t\t    background-size: 12px;\n\t\t\t\t    appearance: none;\n\t\t\t\t    -webkit-appearance: none;\n\t\t\t\t    -moz-appearance: none;\n\n\t\t\t\t}\n\t\t\t\t.command-select::-webkit-scrollbar {\n\t\t\t\t    width: 6px;\n\n\t\t\t\t}\n\n\t\t\t\t.command-select::-webkit-scrollbar-track {\n\t\t\t\t    background: #1a2333;\n\t\t\t\t    border-radius: 3px;\n\t\t\t\t}\n\n\t\t\t\t.command-select::-webkit-scrollbar-thumb {\n\t\t\t\t    background: #00d4ff;\n\t\t\t\t    border-radius: 3px;\n\t\t\t\t    box-shadow: 0 0 2px rgba(0, 212, 255, 0.4);\n\t\t\t\t}\n\n\t\t\t\t.command-select:disabled {\n\t\t\t\t    opacity: 0.6;\n\t\t\t\t    cursor: not-allowed;\n\t\t\t\t}\n\t\t\t\t.key-input {\n\t\t\t\t    width: 120px;\n\t\t\t\t    color: #00d4ff;\n\t\t\t\t    text-align: center;\n\t\t\t\t    cursor: pointer;\n\t\t\t\t}\n\t\t\t\t.key-input:hover {\n\t\t\t\t    background: #2b3a4d;\n\t\t\t\t    box-shadow: 0 0 4px rgba(0, 212, 255, 0.3);\n\t\t\t\t}\n\t\t\t\t.key-input.active {\n\t\t\t\t    background: #2b3a4d;\n\t\t\t\t    box-shadow: 0 0 6px rgba(0, 212, 255, 0.5);\n\t\t\t\t    color: #ffd700;\n\t\t\t\t}\n\t\t\t\t.modal-overlay {\n\t\t\t\t    display: none;\n\t\t\t\t    position: fixed;\n\t\t\t\t    top: 0;\n\t\t\t\t    left: 0;\n\t\t\t\t    width: 100%;\n\t\t\t\t    height: 100%;\n\t\t\t\t    background: rgba(0, 0, 0, 0.75);\n\t\t\t\t    z-index: 1000;\n\t\t\t\t    justify-content: center;\n\t\t\t\t    align-items: center;\n\t\t\t\t}\n\t\t\t\t.modal-content {\n\t\t\t\t    background: #1a2333;\n\t\t\t\t    border: 1px solid #00d4ff;\n\t\t\t\t    border-radius: 6px;\n\t\t\t\t    padding: 12px;\n\t\t\t\t    width: 90%;\n\t\t\t\t    max-width: 250px;\n\t\t\t\t    text-align: center;\n\t\t\t\t    box-shadow: 0 0 8px rgba(0, 212, 255, 0.25);\n\t\t\t\t    animation: fadeIn 0.3s ease;\n\t\t\t\t}\n\t\t\t\t.modal-header {\n\t\t\t\t    color: #ffd700;\n\t\t\t\t    font-size: 14px;\n\t\t\t\t    font-weight: 500;\n\t\t\t\t    margin-bottom: 8px;\n\t\t\t\t    text-shadow: 0 0 2px rgba(0, 212, 255, 0.3);\n\t\t\t\t    text-align: center;\n\t\t\t\t}\n\t\t\t\t.modal-body {\n\t\t\t\t    color: #e0e0e0;\n\t\t\t\t    font-size: 14px;\n\t\t\t\t    margin-bottom: 12px;\n\t\t\t\t}\n\t\t\t\t.modal-key-input {\n\t\t\t\t    display: none;\n\t\t\t\t    justify-content: center;\n\t\t\t\t    margin-bottom: 12px;\n\t\t\t\t}\n\t\t\t\t.modal-key-input.active {\n\t\t\t\t    display: flex;\n\t\t\t\t}\n\t\t\t\t.modal-footer {\n\t\t\t\t    display: none;\n\t\t\t\t    justify-content: center;\n\t\t\t\t    gap: 8px;\n\t\t\t\t}\n\t\t\t\t.modal-footer.active {\n\t\t\t\t    display: flex;\n\t\t\t\t}\n\t\t\t\t@keyframes glow {\n\t\t\t\t    from { text-shadow: 0 0 2px rgba(0, 212, 255, 0.4); }\n\t\t\t\t    to { text-shadow: 0 0 5px rgba(0, 212, 255, 0.7); }\n\t\t\t\t}\n\t\t\t\t@keyframes fadeIn {\n\t\t\t\t    from { opacity: 0; transform: scale(0.95); }\n\t\t\t\t    to { opacity: 1; transform: scale(1); }\n\t\t\t\t}\n\t\t\t\t@keyframes pulse {\n\t\t\t\t    0% { transform: scale(1); box-shadow: 0 0 0 rgba(255, 215, 0, 0.4); }\n\t\t\t\t    50% { transform: scale(1.02); box-shadow: 0 0 10px rgba(255, 215, 0, 0.6); }\n\t\t\t\t    100% { transform: scale(1); box-shadow: 0 0 0 rgba(255, 215, 0, 0.4); }\n\t\t\t\t}\n\t\t\t\t@keyframes keyGlow {\n\t\t\t\t    0% { background: rgba(0, 212, 255, 0.2); }\n\t\t\t\t    50% { background: #ffd700; }\n\t\t\t\t    100% { background: rgba(255, 215, 0, 0.4); }\n\t\t\t\t}\n            </style>\n            <link href='https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700&display=swap' rel='stylesheet'>\n            <script>\n                let listeningForKey = false;\n                let currentCommand = null;\n                let currentCategory = null;\n                let modalAction = null; // Nova spremenljivka za sledenje akcije\n                const blockedKeys = \['shift', 'control', 'alt', 'meta', 'tab', 'capslock', 'escape'\];\n\n\t\t\t\tfunction confirmChange() {\n\t\t\t\t    var keyInput = document.getElementById('key-input');\n\t\t\t\t    var key = keyInput.value.toLowerCase();\n\n\t\t\t\t    // Če je prazno ali vsebuje invalid key\n\t\t\t\t    const blockedKeys = \['shift', 'control', 'alt', 'meta', 'tab', 'capslock', 'escape', 'invalid key', 'click to set key', 'press a key...'\];\n\t\t\t\t    if (!key || blockedKeys.includes(key)) {\n\t\t\t\t        showModal('Error', 'Please select a valid key.');\n\t\t\t\t        return;\n\t\t\t\t    }\n\n\t\t\t\t    if (currentCategory && currentCommand) {\n\n\n\t\t\t\t    \twindow.location = `byond://winset?id=;command=change-binding \"${encodeURIComponent(currentCategory)}\" \"${encodeURIComponent(currentCommand)}\" \"${encodeURIComponent(key)}\"`;\n\n\t\t\t\t    }\n\n\t\t\t\t    closeModal();\n\t\t\t\t}\n\n\n                function startKeyListen(input) {\n                    listeningForKey = true;\n                    input.value = 'Press a key...';\n                    input.classList.add('active');\n                }\n\n\t\t\t\tdocument.addEventListener('keydown', function(event) {\n\t\t\t\t    if (!listeningForKey) return;\n\t\t\t\t    event.preventDefault();\n\n\t\t\t\t    var keyInput = document.getElementById('key-input');\n\t\t\t\t    var key = event.key.toLowerCase();\n\n\t\t\t\t    // Pretvori arrow keys v smeri\n\t\t\t\t    if (key === 'arrowup') {\n\t\t\t\t        key = 'north';\n\t\t\t\t    } else if (key === 'arrowdown') {\n\t\t\t\t        key = 'south';\n\t\t\t\t    } else if (key === 'arrowleft') {\n\t\t\t\t        key = 'west';\n\t\t\t\t    } else if (key === 'arrowright') {\n\t\t\t\t        key = 'east';\n\t\t\t\t    }\n\n\t\t\t\t    // Prepreči blokirane tipke\n\t\t\t\t    if (blockedKeys.includes(key)) {\n\t\t\t\t        keyInput.value = '❌';\n\t\t\t\t    } else {\n\t\t\t\t        if (key === ' ') key = 'space';  // Za presledke, ki postanejo 'space'\n\t\t\t\t        keyInput.value = key;\n\t\t\t\t    }\n\n\t\t\t\t    listeningForKey = false;\n\t\t\t\t    keyInput.classList.remove('active');\n\t\t\t\t});\n\n\t\t\t\tfunction showChangeModal(category, command, currentKey) {\n\t\t\t\t    currentCategory = category;\n\t\t\t\t    currentCommand = command;\n\t\t\t\t    modalAction = 'change';\n\n\t\t\t\t    let elements = document.getElementsByClassName('command-row');\n\t\t\t\t    let keyValue = currentKey;\n\n\t\t\t\t    for (let el of elements) {\n\t\t\t\t        let name = el.querySelector('.command-name').innerText;\n\t\t\t\t        if (name == command) {\n\t\t\t\t            keyValue = el.querySelector('.command-key').innerText;\n\t\t\t\t            break;\n\t\t\t\t        }\n\t\t\t\t    }\n\n\t\t\t\t    var modal = document.getElementById('change-modal');\n\t\t\t\t    var modalHeader = document.getElementById('modal-header');\n\t\t\t\t    var modalBody = document.getElementById('modal-body');\n\t\t\t\t    var keyInput = document.getElementById('key-input');\n\t\t\t\t    var modalKeyInput = document.querySelector('.modal-key-input');\n\t\t\t\t    var modalFooter = document.querySelector('.modal-footer');\n\n\t\t\t\t    modalHeader.innerText = 'Change Key for ' + command;\n\t\t\t\t    modalBody.innerText = 'Current key: ' + (keyValue || 'NONE');\n\t\t\t\t    keyInput.value = 'Click to set key';\n\t\t\t\t    modalKeyInput.classList.add('active');\n\t\t\t\t    modalFooter.classList.add('active');\n\t\t\t\t    modal.style.display = 'flex';\n\t\t\t\t}\n\n\n                function showDeleteCategoryModal(category) {\n                    currentCategory = category;\n                    currentCommand = null;\n                    modalAction = 'delete_category'; // Nastavimo akcijo\n                    var modal = document.getElementById('change-modal');\n                    var modalHeader = document.getElementById('modal-header');\n                    var modalBody = document.getElementById('modal-body');\n                    var modalKeyInput = document.querySelector('.modal-key-input');\n                    var modalFooter = document.querySelector('.modal-footer');\n\n                    modalHeader.innerText = 'Delete Category';\n                    modalBody.innerText = 'Are you sure you want to delete the category \"' + category + '\" and all its commands?';\n                    modalKeyInput.classList.remove('active');\n                    modalFooter.classList.add('active');\n                    modal.style.display = 'flex';\n\n\n                }\n\n                function showDeleteCommandModal(category, command) {\n                    currentCategory = category;\n                    currentCommand = command;\n                    modalAction = 'delete_command'; // Nastavimo akcijo\n                    var modal = document.getElementById('change-modal');\n                    var modalHeader = document.getElementById('modal-header');\n                    var modalBody = document.getElementById('modal-body');\n                    var modalKeyInput = document.querySelector('.modal-key-input');\n                    var modalFooter = document.querySelector('.modal-footer');\n\n                    modalHeader.innerText = 'Delete Command';\n                    modalBody.innerText = 'Are you sure you want to delete the command \"' + command + '\" from \"' + category + '\"?';\n                    modalKeyInput.classList.remove('active');\n                    modalFooter.classList.add('active');\n                    modal.style.display = 'flex';\n                }\n\n                function confirmDeleteCategory() {\n                    if (currentCategory) {\n                        // Debug izpis\n\n                        window.location = `byond://winset?id=;command=delete-category \"${encodeURIComponent(currentCategory)}\"`;\n                    }\n                    closeModal();\n                }\n\n                function confirmDeleteCommand() {\n                    if (currentCategory && currentCommand) {\n                        // Debug izpis\n\n\n\n                        window.location = `byond://winset?id=;command=delete-command \"${encodeURIComponent(currentCategory)}\" \"${encodeURIComponent(currentCommand)}\"`;\n\n                    }\n                    closeModal();\n                }\n\n                function confirmModal() {\n\n                    // Uporabimo modalAction za določitev akcije\n                    console.log('confirmModal: modalAction=' + modalAction);\n                    if (modalAction === 'change') {\n                        confirmChange();\n                    } else if (modalAction === 'delete_command') {\n                        confirmDeleteCommand();\n                    } else if (modalAction === 'delete_category') {\n                        confirmDeleteCategory();\n                    } else {\n                        console.log('confirmModal: no valid action');\n                        closeModal();\n                    }\n                }\n\n\t\t\t\t// V <script> znotraj UpdateKeybindsBrowser()\n\t\t\t\tfunction updateSingleKey(command, new_key) {\n\n\t\t\t\t    let elements = document.getElementsByClassName('command-row');\n\t\t\t\t    for (let el of elements) {\n\t\t\t\t        let name = el.querySelector('.command-name').innerText;\n\t\t\t\t        if (name == command) {\n\t\t\t\t            let keyElement = el.querySelector('.command-key');\n\t\t\t\t            keyElement.innerText = new_key ? new_key.toUpperCase() : 'NONE';\n\n\t\t\t\t            if (new_key) {\n\t\t\t\t                keyElement.classList.remove('empty');\n\t\t\t\t            } else {\n\t\t\t\t                keyElement.classList.add('empty');\n\t\t\t\t            }\n\t\t\t\t            break;\n\t\t\t\t        }\n\t\t\t\t    }\n\t\t\t\t}\n\n                function addBinding() {\n                    var categoryInput = document.getElementById('category-input');\n                    var commandSelect = document.getElementById('command-select');\n                    var category = categoryInput.value.trim();\n                    var command = commandSelect.value;\n                    if (category && command) {\n\n                        window.location = `byond://winset?id=;command=add-binding \"${encodeURIComponent(category)}\" \"${encodeURIComponent(command)}\"`;\n\n\n\n                    } else {\n                        showModal('Error', 'Please enter a category and select a command.');\n                    }\n                }\n\n                function addDefault() {\n\n                \twindow.location = 'byond://winset?id=;command=default-setting'\n                }\n\n                function closeModal() {\n                    var modal = document.getElementById('change-modal');\n                    var modalKeyInput = document.querySelector('.modal-key-input');\n                    var modalFooter = document.querySelector('.modal-footer');\n                    modal.style.display = 'none';\n                    modalKeyInput.classList.remove('active');\n                    modalFooter.classList.remove('active');\n                    currentCommand = null;\n                    currentCategory = null;\n                    modalAction = null; // Ponastavimo akcijo\n                    listeningForKey = false;\n                }\n\n                function showModal(title, message) {\n                    var modal = document.getElementById('change-modal');\n                    var modalHeader = document.getElementById('modal-header');\n                    var modalBody = document.getElementById('modal-body');\n                    var modalKeyInput = document.querySelector('.modal-key-input');\n                    var modalFooter = document.querySelector('.modal-footer');\n\n                    modalHeader.innerText = title;\n                    modalBody.innerText = message;\n                    modalKeyInput.classList.remove('active');\n                    modalFooter.classList.remove('active');\n                    modal.style.display = 'flex';\n                    setTimeout(closeModal, 1000);\n                }\n\n\t\t\t\tfunction addBindingRow(html, category) {\n\t\t\t\t    console.log('addBindingRow: category=' + category + ', html=' + html); // Debug\n\t\t\t\t    var bindingsList = document.getElementById('bindings-list');\n\t\t\t\t    if (!bindingsList) {\n\t\t\t\t        console.log('addBindingRow: #bindings-list not found');\n\t\t\t\t        return;\n\t\t\t\t    }\n\n\t\t\t\t    // Če je kategorija nova (nima title-\[category\])\n\t\t\t\t    if (!document.getElementById('title-' + category)) {\n\t\t\t\t        bindingsList.insertAdjacentHTML('beforeend', html);\n\t\t\t\t    } else {\n\t\t\t\t        // Obstojeca kategorija: najdemo category-title in row\n\t\t\t\t        var categoryTitle = document.getElementById('title-' + category);\n\t\t\t\t        if (categoryTitle) {\n\t\t\t\t            var row = categoryTitle.nextElementSibling;\n\t\t\t\t            if (row && row.classList.contains('row')) {\n\t\t\t\t                // Odstranimo category-title in row iz html, da vstavimo samo command-row\n\t\t\t\t                var tempDiv = document.createElement('div');\n\t\t\t\t                tempDiv.innerHTML = html;\n\t\t\t\t                var commandRow = tempDiv.querySelector('.col-6.mb-1');\n\t\t\t\t                if (commandRow) {\n\t\t\t\t                    row.insertAdjacentElement('beforeend', commandRow);\n\t\t\t\t                }\n\t\t\t\t            }\n\t\t\t\t        }\n\t\t\t\t    }\n\t\t\t\t}\n\n\t\t\tfunction removeCommandRow(category, command) {\n\t\t\t    let elements = document.getElementsByClassName('command-row');\n\t\t\t    for (let el of elements) {\n\t\t\t        let name = el.querySelector('.command-name').innerText;\n\t\t\t        if (name == command) {\n\t\t\t            el.parentElement.remove(); // .col-6.mb-1\n\t\t\t            break;\n\t\t\t        }\n\t\t\t    }\n\t\t\t}\n\n\t\t\tfunction removeCategory(category) {\n\t\t\t    let categoryTitle = document.getElementById('title-' + category.replace(/ /g, \"_\"));\n\t\t\t    if (categoryTitle) {\n\t\t\t        let row = categoryTitle.nextElementSibling;\n\t\t\t        categoryTitle.remove();\n\t\t\t        if (row && row.classList.contains('row')) {\n\t\t\t            row.remove();\n\t\t\t        }\n\t\t\t    }\n\t\t\t}\n\n\t\t\tfunction removeCommandOption(command) {\n\t\t\t    console.log('removeCommandOption: command=' + command); // Debug\n\t\t\t    var select = document.getElementById('command-select');\n\t\t\t    if (select) {\n\t\t\t        var option = select.querySelector('option\[value=\"' + command + '\"\]');\n\t\t\t        if (option) {\n\t\t\t            option.remove();\n\t\t\t        }\n\t\t\t    }\n\t\t\t}\n\t\t\tfunction addCommandOption(command) {\n\t\t\t    console.log('addCommandOption: command=' + command); // Debug\n\t\t\t    var select = document.getElementById('command-select');\n\t\t\t    if (select) {\n\t\t\t        // Preverimo, ali ukaz že obstaja\n\t\t\t        if (!select.querySelector('option\[value=\"' + command + '\"\]')) {\n\t\t\t            var option = document.createElement('option');\n\t\t\t            option.value = command;\n\t\t\t            option.innerText = command;\n\t\t\t            select.appendChild(option);\n\n\t\t\t            // Po želji: sortiramo option elemente\n\t\t\t            var options = Array.from(select.options);\n\t\t\t            options.sort((a, b) => a.value.localeCompare(b.value));\n\t\t\t            select.innerHTML = '';\n\t\t\t            options.forEach(opt => select.appendChild(opt));\n\t\t\t        }\n\t\t\t    }\n\t\t\t}\n            </script>\n        </head>\n        <body>\n            <div class='container'>\n                <h1 class='header'>Key Bindings</h1>\n                <div class='input-group'>\n                    <input type='text' id='category-input' class='category-input' placeholder='Enter category'>\n                    <select id='command-select' class='command-select'>\n                        <option value='' disabled selected>Select command</option>\n        "
	var/used_commands = list()
	for(var/category in categories)
		var/commands = categories[category]
		for(var/command in commands)
			used_commands[command] = 1
	for(var/cmd in available_commands)
		if(!(cmd in used_commands))
			html += "<option value='[cmd]'>[cmd]</option>"
	html += "\n                    </select>\n                    <a href='javascript:void(0);' class='btn-custom btn-add' onclick='addBinding()'>\n                        <i class='fas fa-plus'></i> Add Command\n                    </a>\n                    <a href='javascript:void(0);' class='btn-custom btn-add2' onclick='addDefault()'>\n                        <i class='fa-solid fa-download'></i> Default\n                    </a>\n\n                </div>\n                <div id='bindings-list'>\n        "
	for(var/category in categories)
		var/safe_category = replacetext(category, " ", "_")
		html += "\n\n                <div class='category-title' id='title-[safe_category]'>\n                    [category]\n                    <a href='javascript:void(0);' class='btn-custom btn-delete' onclick='showDeleteCategoryModal(\"[category]\")'>\n                        <i class='fas fa-trash'></i> Delete\n                    </a>\n                </div>\n                <div class='row'>\n            "
		var/commands = categories[category]
		for(var/command in commands)
			var/key = commands[command]
			html += "\n                    <div class='col-6 mb-1'>\n                        <div class='command-row'>\n                            <button type='button' class='btn-custom btn-delete command-close' onclick='showDeleteCommandModal(\"[category]\", \"[command]\")'>\n\t\t\t\t\t\t\t    <i class='fas fa-trash'></i>\n\t\t\t\t\t\t\t</button>\n                            <div class='row align-items-center'>\n                                <div class='col-6 command-name'>[command]</div>\n                                <div class='col-2 command-key[key ? "" : " empty"]'>[key ? uppertext(key) : "NONE"]</div>\n                                <div class='col-4'>\n                                    <a href='javascript:void(0);' class='btn-custom btn-change' onclick='showChangeModal(\"[category]\", \"[command]\", \"[key ? key : ""]\")'>\n                                        <i class='fas fa-edit'></i> Change\n                                    </a>\n                                </div>\n                            </div>\n                        </div>\n                    </div>\n                "
		html += "</div>"
	html += "\n                </div>\n            </div>\n\n            <!-- Modalni dialog za spremembo tipke, brisanje kategorije in brisanje ukaza -->\n            <div class='modal-overlay' id='change-modal'>\n                <div class='modal-content'>\n                    <div class='modal-header' id='modal-header'>Change Key</div>\n                    <div class='modal-body' id='modal-body'></div>\n                    <div class='modal-key-input'>\n                        <input type='text' id='key-input' class='key-input' readonly onclick='startKeyListen(this)' value='Click to set key'>\n                    </div>\n                    <div class='modal-footer' id='modal-footer'>\n                        <a href='javascript:void(0);' class='btn-custom btn-cancel' onclick='closeModal()'>\n                            <i class='fas fa-times'></i> Cancel\n                        </a>\n                        <a href='javascript:void(0);' class='btn-custom btn-confirm' onclick='confirmModal()'>\n                            <i class='fas fa-check'></i> Confirm\n                        </a>\n                    </div>\n                </div>\n            </div>\n        </body>\n        </html>\n        "
	src << browse(html, "window=macrosWindow.macrobrowser")
/mob/Player/proc/UpdateEnterCooldown()
	if(enter_cooldown > 0)
		enter_cooldown--
	UpdateEnterCooldownHud()
	return enter_cooldown > 0
/mob/Player/proc/UpdateEnterCooldownHud()
	if(enter_cooldown > 0)
		src << output("", "hudWindow.hudBrowser:execute([enter_cooldown])")
	else src << output("", "hudWindow.hudBrowser:execute([enter_cooldown])")
/mob/Player/proc/GetEnterCooldownSeconds()
	return enter_cooldown * (enter_cooldown_interval * world.tick_lag)
/mob/Player/proc/WarpTo(destination as turf)
	set waitfor = 0
	if(!destination)
		return
	sight |= 1
	animate(src, alpha = 50, time = 3)
	loc = destination
	sleep(2)
	if(src)
		animate(src, alpha = 255, time = 3)
		sight &= 16777214
/mob/Player/proc/SagaKills(mob/Target as mob, exp_gain)
	if(!Target || !Target.myName)
		return
	if(Target.myName in sagaKillsList)
		if(sagaKillsList[Target.myName] == "false")
			sagaKillsList[Target.myName] = "true"
			AddGameLog("<font color=lime>You defeated [Target.myName] for the saga! + bonus exp [cn_short(exp_gain * 2)]</font>")
			exp += exp_gain * 2
			UpdateHud()
			Level_Up()
/mob/Player/proc/UpdateSagaBrowser()
	var/html
	html = "\n\t<!DOCTYPE html>\n\t<html>\n\t<head>\n\t\t<meta charset='UTF-8'>\n\t\t<link href='https://fonts.googleapis.com/css2?family=Orbitron:wght@400;700&display=swap' rel='stylesheet'>\n\t\t<style>\n\t\t\tbody {\n\t\t\t\tbackground: radial-gradient(circle at center, #0a0a1f, #000015);\n\t\t\t\tcolor: #d8e0ff;\n\t\t\t\tfont-family: 'Orbitron', 'Arial', sans-serif;\n\t\t\t\tfont-size: 15px;\n\t\t\t\tpadding: 30px;\n\t\t\t\tmargin: 0;\n\t\t\t\tdisplay: flex;\n\t\t\t\tflex-direction: column;\n\t\t\t\talign-items: center;\n\t\t\t\tmin-height: 100vh;\n\t\t\t\toverflow: hidden;\n\t\t\t}\n\t\t\th2 {\n\t\t\t\tcolor: #00eaff;\n\t\t\t\ttext-transform: uppercase;\n\t\t\t\tletter-spacing: 3px;\n\t\t\t\tfont-size: 24px;\n\t\t\t\tmargin-bottom: 25px;\n\t\t\t\ttext-shadow: 0 0 15px #00eaff, 0 0 30px #00eaff;\n\t\t\t\tanimation: glow 2s ease-in-out infinite alternate;\n\t\t\t}\n\t\t\ttable {\n\t\t\t\twidth: 90%;\n\t\t\t\tmax-width: 650px;\n\t\t\t\tmax-height: 80vh; /* Set max height to enable scrolling */\n\t\t\t\tborder-collapse: collapse;\n\t\t\t\tbackground: linear-gradient(145deg, #1c1c33, #2a2a4d);\n\t\t\t\tborder: 2px solid transparent;\n\t\t\t\tborder-radius: 15px;\n\t\t\t\tbox-shadow: 0 8px 30px rgba(0, 234, 255, 0.25), inset 0 0 10px rgba(0, 234, 255, 0.3);\n\t\t\t\toverflow-y: auto; /* Enable vertical scrolling */\n\t\t\t\tdisplay: block; /* Ensure table respects max-height */\n\t\t\t\tposition: relative;\n\t\t\t}\n\t\t\ttable::before {\n\t\t\t\tcontent: '';\n\t\t\t\tposition: absolute;\n\t\t\t\ttop: 0;\n\t\t\t\tleft: 0;\n\t\t\t\twidth: 100%;\n\t\t\t\theight: 100%;\n\t\t\t\tborder-radius: 15px;\n\t\t\t\tbackground: linear-gradient(45deg, #00eaff, #ff00ff, #00eaff);\n\t\t\t\topacity: 0.1;\n\t\t\t\tz-index: -1;\n\t\t\t\tanimation: borderGlow 6s linear infinite;\n\t\t\t}\n\t\t\t/* Custom Scrollbar */\n\t\t\ttable::-webkit-scrollbar {\n\t\t\t\twidth: 10px;\n\t\t\t}\n\t\t\ttable::-webkit-scrollbar-track {\n\t\t\t\tbackground: #0a0a1f; /* Cyan-ish track */\n\t\t\t\tborder-radius: 10px;\n\t\t\t\tbox-shadow: inset 0 0 5px rgba(0, 234, 255, 0.3);\n\t\t\t}\n\t\t\ttable::-webkit-scrollbar-thumb {\n\t\t\t\tbackground: #ff00ff; /* Magenta thumb */\n\t\t\t\tborder-radius: 10px;\n\t\t\t\tbox-shadow: 0 0 10px #ff00ff, 0 0 20px #ff00ff;\n\t\t\t}\n\t\t\ttable::-webkit-scrollbar-thumb:hover {\n\t\t\t\tbackground: #ff66ff; /* Lighter magenta on hover */\n\t\t\t}\n\t\t\t/* Firefox Scrollbar */\n\t\t\ttable {\n\t\t\t\tscrollbar-width: thin;\n\t\t\t\tscrollbar-color: #ff00ff #0a0a1f; /* Thumb and track colors */\n\t\t\t}\n\t\t\tth, td {\n\t\t\t\tpadding: 14px 18px;\n\t\t\t\ttext-align: left;\n\t\t\t\tborder-bottom: 1px solid rgba(0, 234, 255, 0.15);\n\t\t\t}\n\t\t\tth {\n\t\t\t\tbackground: #12122a;\n\t\t\t\tcolor: #00eaff;\n\t\t\t\ttext-transform: uppercase;\n\t\t\t\tletter-spacing: 1.5px;\n\t\t\t\tfont-weight: 700;\n\t\t\t\tposition: sticky;\n\t\t\t\ttop: 0;\n\t\t\t\tz-index: 1;\n\t\t\t}\n\t\t\ttd {\n\t\t\t\tcolor: #d8e0ff;\n\t\t\t\ttransition: transform 0.2s ease, background-color 0.3s ease;\n\t\t\t}\n\t\t\ttr:hover td {\n\t\t\t\tbackground-color: rgba(0, 234, 255, 0.15);\n\t\t\t\ttransform: scale(1.02);\n\t\t\t}\n\t\t\t.completed {\n\t\t\t\tcolor: #00ff99;\n\t\t\t\tfont-weight: 600;\n\t\t\t\ttext-shadow: 0 0 8px #00ff99;\n\t\t\t}\n\t\t\t.incomplete {\n\t\t\t\tcolor: #ff6666;\n\t\t\t\tfont-weight: 600;\n\t\t\t\ttext-shadow: 0 0 8px #ff6666;\n\t\t\t}\n\t\t\t.completed::before {\n\t\t\t\tcontent: '✓ ';\n\t\t\t\tcolor: #00ff99;\n\t\t\t\tfont-size: 16px;\n\t\t\t\tmargin-right: 5px;\n\t\t\t}\n\t\t\t.incomplete::before {\n\t\t\t\tcontent: '✗ ';\n\t\t\t\tcolor: #ff6666;\n\t\t\t\tfont-size: 16px;\n\t\t\t\tmargin-right: 5px;\n\t\t\t}\n\t\t\t/* Animations */\n\t\t\t@keyframes glow {\n\t\t\t\t0% { text-shadow: 0 0 10px #00eaff, 0 0 20px #00eaff; }\n\t\t\t\t100% { text-shadow: 0 0 20px #00eaff, 0 0 40px #00eaff; }\n\t\t\t}\n\t\t\t@keyframes borderGlow {\n\t\t\t\t0% { background-position: 0% 50%; }\n\t\t\t\t100% { background-position: 400% 50%; }\n\t\t\t}\n\t\t\t/* Responsive Design */\n\t\t\t@media (max-width: 500px) {\n\t\t\t\ttable { width: 100%; }\n\t\t\t\tth, td { padding: 10px; font-size: 13px; }\n\t\t\t\th2 { font-size: 20px; }\n\t\t\t}\n\t\t</style>\n\t</head>\n\t<body>\n\t\t<table>\n\t\t\t<tr><th>Boss</th><th>Status</th></tr>\n\t"
	for(var/boss in sagaKillsList)
		var/status = sagaKillsList[boss]
		var/class = status == "true" ? "completed" : "incomplete"
		var/state = status == "true" ? "Completed" : "Not Yet"
		html += "<tr><td>[boss]</td><td class='[class]'>[state]</td></tr>"
	html += "</table></body></html>"
	src << browse(html, "window=sagaBrowser")
/mob/Player/proc/process_step_buffer()
	try_step_buffer()
/mob/Player/proc/ProcessMovement()
	set waitfor = 0
	if(!current_dir || Afk || resting || attacking || transforming)
		return
	switch(current_dir)
		if("North")
			client.North()
		if("South")
			client.South()
		if("East")
			client.East()
		if("West")
			client.West()
/mob/Player/proc/StartMovementLoop()
	set waitfor = 0
	movement_loop_active = 1
	while(movement_loop_active && current_dir && !Afk && !attacking && !transforming)
		ProcessMovement()
		sleep(1)
/mob/Player/proc/Add_Aura(aura_type)
	if(!aura_type)
		return
	if(active_auras[aura_type])
		AddGameLog("[aura_type] aura is already active!", "yellow")
		return
	aura_manager.AddAura(src, aura_type)
/mob/Player/proc/Remove_Aura(aura_type)
	if(!active_auras.len)
		return
	if(!aura_type)
		return
	aura_manager.RemoveAura(src, aura_type)
/mob/Player/proc/Remove_All_Auras()
	if(!active_auras.len)
		return
	aura_manager.RemoveAllAuras(src)
/mob/Player/proc/ToggleCharacterSheetWindowHUD()
	if(CharacterSheet_is_open)
		HideCharacterSheetWindowHUD()
		CharacterSheet_is_open = 0
	else
		CharacterSheetWindowHUD()
		CenterWindow("characterSheet", 280, 230)
		winshow(src, "characterSheet", 1)
		CharacterSheet_is_open = 1
/mob/Player/proc/CharacterSheetWindowHUD()
	var/html
	html = "\n        <html>\n        <head>\n            <meta charset='UTF-8'>\n            <style>\n                body {\n                    background: linear-gradient(to bottom, #0c0f17, #121b29);\n                    color: #e5e5e5;\n                    font-family: 'Orbitron', sans-serif;\n                    padding: 8px;\n                    text-align: center;\n                    margin: 0;\n                }\n                .container {\n                    max-width: 260px;\n                    margin: 0 auto;\n                    background: rgba(10, 15, 26, 0.9);\n                    border: 2px solid #00eaff;\n\n                    border-radius: 8px;\n                    box-shadow: 0 0 15px #00eaff66;\n                    padding: 8px;\n                }\n                h2 {\n                    color: #FFD700;\n                    text-shadow: 0 0 5px #00eaffaa;\n                    margin: 0 0 6px 0;\n                    font-size: 18px;\n                    text-transform: uppercase;\n                }\n                .battlepoints {\n                    display: flex;\n                    justify-content: center;\n                    align-items: center;\n                    background: rgba(26, 35, 51, 0.8);\n                    border: 1px solid  #00eaff;\n                    border-radius: 4px;\n                    padding: 2px 6px;\n                    margin-bottom: 8px;\n                }\n                .battlepoints-label {\n                    color: #ffd700;\n                    font-size: 12px;\n                    margin-right: 6px;\n                }\n                .battlepoints-value {\n                    color: #e5e5e5;\n                    font-size: 12px;\n                }\n                .stat-row {\n                    display: flex;\n                    justify-content: space-between;\n                    align-items: center;\n                    margin-bottom: 4px;\n                }\n                .stat-name {\n                    color: #00eaff;\n                    text-shadow: 0 0 3px #00eaffaa;\n                    font-size: 12px;\n                    text-align: left;\n                    width: 90px;\n                    text-transform: uppercase;\n                }\n                .stat-value {\n                    color: #e5e5e5;\n                    font-size: 12px;\n                    background: rgba(26, 35, 51, 0.8);\n                    border: 1px solid #00eaff;\n                    border-radius: 4px;\n                    padding: 2px 6px;\n\n                    width: 60px;\n                    text-align: center;\n                }\n                .stat-actions {\n                    display: flex;\n                    gap: 2px;\n                }\n\t\t\t\t\ta.button {\n\t\t\t\t\t    background: #1a1f2b;\n\t\t\t\t\t    border: 1px solid;\n\t\t\t\t\t    border-radius: 4px;\n\t\t\t\t\t    padding: 0;\n\t\t\t\t\t    font-family: monospace;\n\t\t\t\t\t    font-size: 10px;\n\t\t\t\t\t    cursor: pointer;\n\t\t\t\t\t    width: 20px;\n\t\t\t\t\t    height: 20px;\n\t\t\t\t\t    display: flex;\n\t\t\t\t\t    justify-content: center;\n\t\t\t\t\t    align-items: center;\n\t\t\t\t\t    text-decoration: none;\n\t\t\t\t\t    transition: all 0.2s ease;\n\t\t\t\t\t}\n\n\t\t\t\t\t/* Green Add Button */\n\t\t\t\t\ta.button.add {\n\t\t\t\t\t    border-color: #00ff00;\n\t\t\t\t\t    color: #00ff00;\n\t\t\t\t\t}\n\n\t\t\t\t\ta.button.add:hover:not(\[disabled\]) {\n\t\t\t\t\t    background: rgba(0, 255, 0, 0.1);\n\t\t\t\t\t    box-shadow: 0 0 5px #00ff0077;\n\t\t\t\t\t    transform: scale(1.1);\n\t\t\t\t\t}\n\n\t\t\t\t\t/* Red Remove Button */\n\t\t\t\t\ta.button.remove {\n\t\t\t\t\t    border-color: #ff3333;\n\t\t\t\t\t    color: #ff3333;\n\t\t\t\t\t}\n\n\t\t\t\t\ta.button.remove:hover:not(\[disabled\]) {\n\t\t\t\t\t    background: rgba(255, 51, 51, 0.1);\n\t\t\t\t\t    box-shadow: 0 0 5px #ff333377;\n\t\t\t\t\t    transform: scale(1.1);\n\t\t\t\t\t}\n\n\t\t\t\t\t/* Disabled State */\n\t\t\t\t\ta.button\[disabled\] {\n\t\t\t\t\t    background: #1a1f2b;\n\t\t\t\t\t    color: #666;\n\t\t\t\t\t    border: 1px solid #666;\n\t\t\t\t\t    cursor: not-allowed;\n\t\t\t\t\t    pointer-events: none;\n\t\t\t\t\t}\n\n                }\n            </style>\n            <link href='https://fonts.googleapis.com/css2?family=Orbitron:wght@400;700&display=swap' rel='stylesheet'>\n        </head>\n        <body>\n            <div class='container'>\n                <h2>Character Sheet</h2>\n                <div class='battlepoints'>\n                    <span class='battlepoints-label'>POINTS LEFT:</span>\n                    <span class='battlepoints-value' id='battlepoints'>[battlepoints]</span>\n                </div>\n                <div class='stat-row'>\n                    <div class='stat-name'>KI POWER</div>\n                    <div class='stat-value' id='kipower'>[kipower]</div>\n                    <div class='stat-actions'>\n          \t\t\t\t<a class='button add' id='add_kipower' href='byond://winset?id=;command=ButtonsControl \"AddButtonClick\" \"kipower\"'>+</a>\n                        <a class='button remove' id='remove_kipower' href='byond://winset?id=;command=ButtonsControl \"RemoveButtonClick\" \"kipower\"'>-</a>\n                    </div>\n                </div>\n                <div class='stat-row'>\n                    <div class='stat-name'>STRENGTH</div>\n                    <div class='stat-value' id='strength'>[strength]</div>\n                    <div class='stat-actions'>\n                        <a class='button add' id='add_strength' href='byond://winset?id=;command=ButtonsControl \"AddButtonClick\" \"strength\"'>+</a>\n                        <a class='button remove' id='remove_strength' href='byond://winset?id=;command=ButtonsControl \"RemoveButtonClick\" \"strength\"'>-</a>\n                    </div>\n                </div>\n                <div class='stat-row'>\n                    <div class='stat-name'>DEFENSE</div>\n                    <div class='stat-value' id='defense'>[defense]</div>\n                    <div class='stat-actions'>\n                        <a class='button add' id='add_defense' href='byond://winset?id=;command=ButtonsControl \"AddButtonClick\" \"defense\"'>+</a>\n                        <a class='button remove' id='remove_defense' href='byond://winset?id=;command=ButtonsControl \"RemoveButtonClick\" \"defense\"'>-</a>\n                    </div>\n                </div>\n                <div class='stat-row'>\n                    <div class='stat-name'>CRITICAL</div>\n                    <div class='stat-value' id='critical'>[critical] %</div>\n                    <div class='stat-actions'>\n                        <a class='button add' id='add_critical' href='byond://winset?id=;command=ButtonsControl \"AddButtonClick\" \"critical\"'>+</a>\n                        <a class='button remove' id='remove_critical' href='byond://winset?id=;command=ButtonsControl \"RemoveButtonClick\" \"critical\"'>-</a>\n                    </div>\n                </div>\n                <div class='stat-row'>\n                    <div class='stat-name'>DODGE</div>\n                    <div class='stat-value' id='dodge'>[dodge] %</div>\n                    <div class='stat-actions'>\n                        <a class='button add' id='add_dodge' href='byond://winset?id=;command=ButtonsControl \"AddButtonClick\" \"dodge\"'>+</a>\n                        <a class='button remove' id='remove_dodge' href='byond://winset?id=;command=ButtonsControl \"RemoveButtonClick\" \"dodge\"'>-</a>\n                    </div>\n                </div>\n            </div>\n\n            <script>\n                function updateButtonStates() {\n\n                    var battlepoints = [battlepoints];\n                    var stats = {\n                        'kipower': [kipower],\n                        'strength': [strength],\n                        'defense': [defense],\n                        'critical': [critical],\n                        'dodge': [dodge]\n                    };\n                    var maxValues = {\n                        'kipower': 5,\n                        'strength': 5,\n                        'defense': 5,\n                        'critical': 0,\n                        'dodge': 0\n                    };\n                    var maxCriticalDodge = 15;\n\n                    // Posodobi battlepoints\n                    document.getElementById('battlepoints').innerText = battlepoints;\n\n                    // Posodobi vrednosti statistik\n                    for (var stat in stats) {\n                        document.getElementById(stat).innerText = stats\[stat\] + (stat === 'critical' || stat === 'dodge' ? ' %' : '');\n                    }\n\n                    // Posodobi gumbe\n                    for (var stat in stats) {\n                        var addButton = document.getElementById('add_' + stat);\n                        var removeButton = document.getElementById('remove_' + stat);\n\n                        // Add gumb: onemogoči, če ni dovolj battlepoints ali če je critical/dodge >= 15\n                        if (battlepoints <= 0 || (stat === 'critical' || stat === 'dodge') && stats\[stat\] >= maxCriticalDodge) {\n                            addButton.setAttribute('disabled', 'true');\n                        } else {\n                            addButton.removeAttribute('disabled');\n                        }\n\n                        // Remove gumb: onemogoči, če je stat na minimalni vrednosti\n                        if (stats\[stat\] <= maxValues\[stat\]) {\n                            removeButton.setAttribute('disabled', 'true');\n                        } else {\n                            removeButton.removeAttribute('disabled');\n                        }\n                    }\n                }\n\n                // Ob nalaganju strani posodobi stanje gumbov\n                updateButtonStates();\n            </script>\n        </body>\n        </html>\n        "
	src << browse(html, "window=characterSheet.characterBrowser;size=280x230;title=Character Sheet")
/mob/Player/proc/HideCharacterSheetWindowHUD()
	CharacterSheet_is_open = 0
	winshow(src, "characterSheet", 0)
/mob/Player/proc/AddButtonClick(stat_var, cost, addingPower, percent, maxUpdate)
	if(battlepoints >= cost)
		var/stat_value = vars[stat_var]
		if(stat_var == "critical" || stat_var == "dodge")
			if(stat_value >= 15)
				return
		stat_value += addingPower
		battlepoints -= cost
		vars[stat_var] = stat_value
		UpdateStatsHUD()
	else UpdateStatsHUD(out_of_points = 1)
	UpdateRemoveButtons()
/mob/Player/proc/RemoveButtonClick(stat_var, cost, removingPower, percent, maxDecrease)
	if(transformedlvl != 0 || transforming)
		AddGameLog("<font color=gray> You cannot do this while transformed or transforming")
		return
	var/stat_value = vars[stat_var]
	if(stat_value >= removingPower && stat_value - removingPower >= maxDecrease)
		stat_value -= removingPower
		battlepoints += cost
		vars[stat_var] = stat_value
		UpdateStatsHUD()
	UpdateRemoveButtons()
/mob/Player/proc/UpdateRemoveButtons()
	UpdateStatsHUD()
/mob/Player/proc/GetHud()
	set waitfor = 0
	var/mob/m = src
	if(CheckForOpenQuest(m, "PolicemanQuest"))
		hud_elements["Net"] = new/obj/Hud/Net(m.client)
/mob/Player/proc/UpdateHud()
	set waitfor = 0
	var/mob/Player/m = src
	m.updateStats()
/mob/Player/proc/InfoDisplay(viewer as mob)
	var/visible
	visible = winget(viewer, "playerInfo", "is-visible")
	if(visible == "true")
		winshow(viewer, "playerInfo", 0)
	else
		viewer:CenterWindow("playerInfo", 300, 380)
		var/html = GeneratePlayerInfoHtml(src)
		viewer << browse(html, "window=playerInfo.infoBrowser")
/mob/Player/proc/Catch2()
	var/mob/Player/m = src
	if(m.bubblegumchought)
		m.AddGameLog("You have already caught Bubble Gum.")
		return
	var/obj/NPC/Bubble_Gum/C = locate() in oview(2)
	if(C)
		if(prob(20))
			m.bubblegumchought = 1
			m.AddGameLog("<font color=yellow>You have caught Bubble Gum!")
			return
		else m.AddGameLog("Almost...")
/mob/Player/proc/Catch()
	var/mob/Player/m = src
	if(m.bubblechought)
		m.AddGameLog("You have already caught Bubbles.")
		return
	var/obj/NPC/Bubbles/C = locate() in oview(1)
	if(C)
		if(prob(20))
			m.bubblechought = 1
			m.AddGameLog("<font color=yellow>You have caught Bubbles!")
			show_damage(m, "CAUGHT", "#DDA0DD", "Calibri", 3, 160, -70, 30, 15, 5, m.client, 1, 0)
			return
		else m.AddGameLog("Almost...")
/mob/Player/proc/Hammer()
	var/mob/Player/m = src
	if(m.gregoryhit)
		m.AddGameLog("You have already hit Gregory.")
		return
	var/obj/NPC/Gregory_Speed/C = locate() in oview(2)
	if(C)
		if(prob(5))
			m.gregoryhit = 1
			m.AddGameLog("<font color=yellow>You hit Gregory!")
			var/obj/Technique/Kaioken/kaioken = new()
			m.learnedTechniques["Kaioken"] = kaioken
			m.loc = locate(286, 18, 5)
			onKaiPlanet += m
			onGregoryPlanet -= m
			m.client.screen -= m.hud_elements["Hammer"]
			m.client.screen += m.hud_elements["Catch"]
			m.dead = "KaiPlanet"
			if(onKaiPlanet.len == 1)
				var/obj/NPC/Bubbles/b = locate() in locate(286, 21, 5)
				if(b)
					b.StartWandering()
			return
		else m.AddGameLog("Almost...")
/mob/Player/proc/UpdateQuestBrowser()
	set hidden = 1
	var/html
	if(active_quest_id)
		var/datum/Quest/active_Q = quests[active_quest_id]
		if(active_Q && active_Q.quest_state == "Complete")
			active_quest_id = null
	if(!active_quest_id)
		for(var/quest_id in quests)
			var/datum/Quest/Q = quests[quest_id]
			if(Q && Q.quest_state != "Complete")
				active_quest_id = quest_id
				break
	html = "\n        <html>\n        <head>\n            <link href='https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css' rel='stylesheet' integrity='sha384-T3c6CoIi6uLrA9TneNEoa7RxnatzjcDSCmG1MXxSR1GAsXEV/Dwwykc2MPK8M2HN' crossorigin='anonymous'>\n            <link href='https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css' rel='stylesheet'>\n            <link href='https://fonts.googleapis.com/css2?family=Orbitron:wght@400;700&family=Montserrat:wght@400;600;700&display=swap' rel='stylesheet'>\n        </head>\n        <style>\n            body {\n                font-family: 'Montserrat', 'Orbitron', 'Segoe UI', sans-serif;\n                background: linear-gradient(135deg, #0a0f1a 0%, #1a2333 100%);\n                color: #e6e6e6;\n                margin: 0;\n                padding: 15px;\n                overflow-x: hidden;\n                animation: subtlePulse 10s infinite ease-in-out;\n            }\n            h2 {\n                color: #FFD700;\n                text-shadow: 0 0 10px #FFD700, 0 0 20px #00eaff;\n                font-family: 'Orbitron', sans-serif;\n                font-size: 20px;\n                font-weight: 700;\n                text-transform: uppercase;\n                letter-spacing: 2px;\n                text-align: center;\n                margin: 0 0 10px;\n                background: linear-gradient(45deg, #FFD700, #00eaff);\n                -webkit-background-clip: text;\n                -webkit-text-fill-color: transparent;\n            }\n\t\t\t.npc-text::-webkit-scrollbar {\n\t\t\t    width: 6px;\n\t\t\t}\n\n\t\t\t.npc-text::-webkit-scrollbar-thumb {\n\t\t\t    background-color: #00eaff88;\n\t\t\t    border-radius: 6px;\n\t\t\t}\n\n\t\t\t.npc-text::-webkit-scrollbar-track {\n\t\t\t    background: transparent;\n\t\t\t}\n            ul {\n                list-style-type: none;\n                padding: 0;\n                margin: 0;\n            }\n            * {\n                box-sizing: border-box;\n            }\n            li {\n                display: flex;\n                align-items: flex-start;\n                width: 100%;\n               \theight : 100%\n                margin: 10px auto;\n                background: linear-gradient(145deg, rgba(15, 20, 30, 0.9), rgba(30, 40, 60, 0.7));\n                padding: 4px;\n                border-radius: 6px;\n                border: 1px solid #00eaff;\n                box-shadow: 0 0 12px rgba(0, 234, 255, 0.5), inset 0 0 4px rgba(0, 234, 255, 0.3);\n                transition: transform 0.3s ease, box-shadow 0.3s ease, background 0.3s ease;\n                cursor: pointer;\n                position: relative;\n                overflow: hidden;\n            }\n            li.hidden {\n                display: none;\n            }\n            li:hover {\n                transform: translateY(-3px) scale(1.01);\n                box-shadow: 0 0 20px rgba(0, 234, 255, 0.8), inset 0 0 6px rgba(0, 234, 255, 0.4);\n                background: linear-gradient(145deg, rgba(20, 25, 35, 0.9), rgba(40, 50, 70, 0.7));\n            }\n            li:active {\n                transform: translateY(-1px);\n                box-shadow: 0 0 15px rgba(0, 234, 255, 0.6);\n            }\n            li::before {\n                content: '';\n                position: absolute;\n                top: 0;\n                left: -100%;\n                width: 100%;\n                height: 100%;\n                background: linear-gradient(90deg, transparent, rgba(0, 234, 255, 0.2), transparent);\n                transition: left 0.5s ease;\n            }\n            li:hover::before {\n                left: 100%;\n            }\n            li.active-quest {\n                border: 1px solid #FFD700; /* ZLATA MEJA ZA AKTIVNO */\n                box-shadow: 0 0 15px rgba(255, 215, 0, 0.7);\n            }\n            img.quest-icon {\n                margin-right: 12px;\n                border-radius: 6px;\n                width: 48px;\n                height: 48px;\n                border: 1px solid #FFD700;\n                box-shadow: 0 0 8px rgba(255, 215, 0, 0.5);\n                transition: transform 0.3s ease, box-shadow 0.3s ease;\n            }\n            img.quest-icon:hover {\n                transform: scale(1.08);\n                box-shadow: 0 0 12px rgba(255, 215, 0, 0.7);\n            }\n            .active-quest img.quest-icon {\n                box-shadow: 0 0 12px rgba(255, 215, 0, 0.8); /* ZLATA SENCA ZA AKTIVNO */\n            }\n            .objective-icon {\n                margin-right: 8px;\n                font-size: 16px;\n                color: #00eaff;\n                vertical-align: middle;\n                filter: drop-shadow(0 0 2px #00eaff);\n                transition: filter 0.3s ease, transform 0.3s ease;\n            }\n            .objective-icon:hover {\n                filter: drop-shadow(0 0 4px #00eaff);\n                transform: scale(1.12);\n            }\n            .quest-details {\n                flex: 1;\n                padding-left: 8px;\n                display: flex;\n                flex-direction: column;\n                gap: 6px;\n            }\n            .quest-name {\n                font-weight: 400;\n                font-size: 11px;\n                font-family: 'Orbitron', sans-serif;\n                color: #FFD700;\n                text-shadow: 0 0 5px rgba(255, 215, 0, 0.7);\n                border-bottom: 1px solid #00eaff66;\n                padding-bottom: 4px;\n                margin-bottom: 4px;\n                background: linear-gradient(to right, #FFD700, #FFFFFF);\n                -webkit-background-clip: text;\n                -webkit-text-fill-color: transparent;\n                overflow-wrap: break-word;\n                word-break: break-all;\n                max-height: 40px;\n                overflow: hidden;\n                text-overflow: ellipsis;\n                transition: transform 0.3s ease;\n            }\n            li:hover .quest-name {\n                transform: scale(1.01);\n            }\n            .quest-status {\n                font-size: 10px;\n                font-style: italic;\n                color: #00eaff;\n                text-shadow: 0 0 4px rgba(0, 234, 255, 0.5);\n                background: rgba(0, 234, 255, 0.15);\n                padding: 3px 6px;\n                border-radius: 4px;\n                display: inline-block;\n            }\n            .quest-status.completed {\n                background: rgba(255, 215, 0, 0.2);\n                color: #FFD700;\n                text-shadow: 0 0 4px rgba(255, 215, 0, 0.5);\n            }\n            .quest-objective {\n                font-size: 10px;\n                color: #d0d0d0;\n                margin-top: 0px;\n\n                line-height: 1.4;\n                text-shadow: 0 0 2px rgba(0, 234, 255, 0.3);\n                background: rgba(26, 35, 51, 0.5);\n                padding: 2px 3px;\n                border-radius: 4px;\n                overflow-wrap: break-word;\n                word-break: break-all;\n                max-height: 60px;\n                overflow: hidden;\n                text-overflow: ellipsis;\n                transition: background 0.3s ease;\n            }\n            .quest-objective:hover {\n                background: rgba(26, 35, 51, 0.7);\n            }\n\t\t\t.quest-progress {\n\t\t\t    font-size: 12px;\n\t\t\t    color: #e6e6e6;\n\t\t\t    margin-top: 2px;\n\t\t\t    font-weight: 250;\n\t\t\t    text-align: center;\n\t\t\t    text-shadow: 0 0 6px rgba(0, 255, 255, 0.3); /* bolj glow efekt */\n\t\t\t    background: linear-gradient(45deg, #00ffff, #0088ff); /* cyan → modra */\n\t\t\t    -webkit-background-clip: text;\n\t\t\t    -webkit-text-fill-color: transparent;\n\t\t\t    padding: 3px 8px;\n\t\t\t    border-radius: 4px;\n\t\t\t    display: inline-block;\n\t\t\t}\n\n            .progress-bar-container {\n                width: 70%;\n                height: 12px;\n                background: #1a1a2e;\n                border: 1px solid #FFD700;\n                border-radius: 4px;\n                overflow: hidden;\n                margin-top: 4px;\n                box-shadow: 0 0 6px rgba(255, 215, 0, 0.3);\n            }\n            .progress-bar-fill {\n                height: 100%;\n                background: linear-gradient(45deg, #00eaff, #FFD700);\n                box-shadow: 0 0 8px rgba(0, 234, 255, 0.5);\n                transition: width 0.6s ease-in-out;\n                animation: pulseFill 2s infinite ease-in-out;\n            }\n\t\t\t.nav-buttons {\n\t\t\t    position: fixed;\n\t\t\t    top: 50px;  /* višina od vrha ekrana */\n\t\t\t    right: 0px;  /* čisto ob levi */\n\t\t\t    display: flex;\n\t\t\t    flex-direction: column;\n\t\t\t    gap: 8px;\n\t\t\t    z-index: 9999;\n\t\t\t}\n\n\t\t\t.nav-button {\n\t\t\t    width: 50px;\n\t\t\t    height: 22px;\n\t\t\t    border-radius: 6px;\n\t\t\t    display: flex;\n\t\t\t    align-items: center;\n\t\t\t    justify-content: center;\n\t\t\t    text-decoration: none;\n\t\t\t    font-size: 10px;\n\t\t\t    font-weight: 700;\n\t\t\t    color: #e5e5e5;\n\t\t\t    transition: transform 0.2s, box-shadow 0.3s, background 0.3s;\n\t\t\t    border: 1px solid #00b7eb;\n\t\t\t    background: linear-gradient(180deg, rgba(70, 130, 180, 0.25), rgba(0, 234, 255, 0.1));\n\t\t\t    opacity: 0.8; /* prosojno ko je normalno */\n\n\t\t\t}\n\n\t\t\t.nav-button:hover {\n\t\t\t\topacity: 1; /* vidno ko je hover */\n\t\t\t    border-color: #00eaff;\n\t\t\t    background: linear-gradient(180deg, rgba(0, 234, 255, 0.3), rgba(0, 234, 255, 0.15));\n\t\t\t    box-shadow: 0 0 12px rgba(0, 234, 255, 0.7);\n\t\t\t    transform: scale(1.08);\n\t\t\t}\n\n\t\t\t.nav-button.active {\n\t\t\t    background: #00eaff !important;\n\t\t\t    border-color: #00eaff !important;\n\t\t\t    color: #0c0f17 !important;\n\t\t\t    box-shadow: 0 0 15px rgba(0, 234, 255, 0.9) !important;\n\t\t\t    transform: scale(1.03);\n\t\t\t}\n\n\t\t\t/* Barve za gumbe */\n\t\t\t.nav-button.active-filter {\n\t\t\t    background: #FFD700;\n\t\t\t    border-color: #FFD700;\n\t\t\t    color: #0a0f1a;\n\t\t\t}\n\n\t\t\t.nav-button.in-progress-filter {\n\t\t\t    background: #fd7e14;\n\t\t\t    border-color: #fd7e14;\n\t\t\t    color: #0a0f1a;\n\t\t\t}\n\n\t\t\t.nav-button.complete-filter {\n\t\t\t    background: #28a745;\n\t\t\t    border-color: #28a745;\n\t\t\t    color: #0a0f1a;\n\t\t\t}\n\n\t\t\t/* Set Active Button za quest */\n\t\t\t.set-active-button {\n\t\t\t    background: rgba(253, 126, 20, 0.2);\n\t\t\t    color: #fd7e14;\n\t\t\t    font-family: 'Montserrat', sans-serif;\n\t\t\t    font-size: 14px;\n\t\t\t    padding: 3px 6px;\n\t\t\t    border: 1px solid #fd7e14;\n\t\t\t    border-radius: 4px;\n\t\t\t    cursor: pointer;\n\t\t\t    margin-top: 6px;\n\t\t\t    transition: background 0.2s ease, transform 0.2s;\n\t\t\t}\n\n\t\t\t.set-active-button:hover {\n\t\t\t    background: rgba(253, 126, 20, 0.4);\n\t\t\t    transform: scale(1.05);\n\t\t\t}\n\n\t\t\t.set-active-button.active {\n\t\t\t    background: rgba(255, 215, 0, 0.2);\n\t\t\t    color: #FFD700;\n\t\t\t    border: 1px solid #FFD700;\n\t\t\t}\n\n\t\t\t.set-active-button.active:hover {\n\t\t\t    background: rgba(255, 215, 0, 0.4);\n\t\t\t}\n\n\t\t\t.active-quest .set-active-button {\n\t\t\t    display: none;\n\t\t\t}\n\n        </style>\n        <body>\n            <ul id='quest-list'>\n        "
	html += "\n        \t<div class='nav-buttons'>\n\t\t\t    <button class='nav-button active-filter active' onclick='showActive()'>\n\t\t\t        <i class='fas fa-star'></i>\n\t\t\t    </button>\n\t\t\t    <button class='nav-button in-progress-filter' onclick='showInProgress()'>\n\t\t\t        <i class='fas fa-hourglass-half'></i>\n\t\t\t    </button>\n\t\t\t    <button class='nav-button complete-filter' onclick='showCompleted()'>\n\t\t\t        <i class='fas fa-check'></i>\n\t\t\t    </button>\n\t\t\t</div>\n\t\t\t"
	var/quest_html = list()
	for(var/quest_id in quests)
		var/datum/Quest/Q = quests[quest_id]
		if(!Q)
			continue
		var/icon_url = Q.icon ? "\ref[Q.icon]" : "data:image/gif;base64,R0lGODlhAQABAIAAAAAAAP///yH5BAEAAAAALAAAAAABAAEAAAIBRAA7"
		var/icon_url2 = Q.questIcon ? "\ref[Q.questIcon]" : "data:image/gif;base64,R0lGODlhAQABAIAAAAAAAP///yH5BAEAAAAALAAAAAABAAEAAAIBRAA7"
		var/icon_html = "<img class='quest-icon' src='[icon_url]' width='64' height='64'>"
		var/icon_html2 = "<img class='objective-icon' src='[icon_url2]' width='32' height='32'>"
		var/suffix = Q.quest_state == "Complete" ? "<font color=#34f516>[Q.completed_text ? Q.completed_text : "Completed"]" : "<font color=orange>In Progress"
		var/class = Q.quest_state == "Complete" ? "completed" : "in-progress"
		var/active_class = quest_id == active_quest_id ? "active-quest" : ""
		var/quest_card = "\n            <li class='[class] [active_class]' data-quest-id='[quest_id]' onclick='toggleDetails(this)'>\n                [icon_html]\n                <div class='quest-details'>\n                    <div class='quest-name'>[Q.name ? Q.name : "Unnamed Quest"]</div>\n\n            "
		if(Q.quest_state == "Complete")
			for(var/datum/QuestObjective/objective in Q.objectives)
				var/progress_percent = objective.target_count > 0 ? round(objective.current_count / objective.target_count * 100, 1) : 0
				quest_card += "\n\t            \t\t<div class='quest-status'>Status: [suffix]</div>\n\t                    <div class='progress-bar-container'>\n\t                        <div class='progress-bar-fill' style='width: [progress_percent]%;'></div>\n\t                    </div>\n\t                "
		else if(quest_id != active_quest_id)
			for(var/datum/QuestObjective/objective in Q.objectives)
				var/progress_percent = objective.target_count > 0 ? round(objective.current_count / objective.target_count * 100, 1) : 0
				quest_card += "\n\t            \t\t<div class='quest-status'>Status: [suffix]</div>\n\t                    <div class='progress-bar-container'>\n\t                        <div class='progress-bar-fill' style='width: [progress_percent]%;'></div>\n\t                    </div>\n\t                    "
			quest_card += "<div class='quest-objective'></div>"
			quest_card += "\n\t\t                <button class='set-active-button' onclick='setActiveQuest(\"[quest_id]\")'>Set as Active</button>\n\n\n\t\t            "
		else
			quest_card += "<div class='quest-objective'>[icon_html2] [Q.objective_text ? Q.objective_text : "No objective"]</div>"
			for(var/datum/QuestObjective/objective in Q.objectives)
				var/progress_percent = objective.target_count > 0 ? round(objective.current_count / objective.target_count * 100, 1) : 0
				quest_card += "\n\n\t                    <div class='quest-progress'>Progress: [objective.current_count] / [objective.target_count]</div>\n\t                    <div class='progress-bar-container'>\n\t                        <div class='progress-bar-fill' style='width: [progress_percent]%;'></div>\n\t                    </div>\n\t                    "
		quest_card += "\n\t\t        </div>\n\t\t    </li>\n\t\t    "
		quest_html += quest_card
	html += jointext(quest_html, "")
	html += "\n            </ul>\n\t\t\t<script>\n\t\t\tfunction updateQuestStatus(questId, status, suffix) {\n\t\t\t        var element = document.querySelector(`li\[data-quest-id=\"{questId}\"\]`);\n\t\t\t        if (!element) return;\n\n\t\t\t        // Posodobi razred li elementa (in-progress → completed)\n\t\t\t        element.classList.remove('in-progress', 'completed');\n\t\t\t        element.classList.add(status);\n\n\t\t\t        // Posodobi quest-status element\n\t\t\t        var statusElement = element.querySelector('.quest-status');\n\t\t\t        if (statusElement) {\n\t\t\t            statusElement.innerHTML = `Status: <font color=${status == \"completed\" ? \"#34f516\" : \"orange\"}>${suffix}</font>`;\n\t\t\t            statusElement.className = 'quest-status ' + status;\n\t\t\t        }\n\n\t\t\t        // Posodobi gumb \"Set as Active\", če obstaja\n\t\t\t        var setActiveButton = element.querySelector('.set-active-button');\n\t\t\t        if (setActiveButton && status == \"completed\") {\n\t\t\t            setActiveButton.style.display = 'none';\n\t\t\t        }\n\n\t\t\t        // Posodobi prikaz glede na trenutni filter\n\t\t\t        var activeFilter = document.querySelector('.nav-button.active');\n\t\t\t        if (activeFilter.classList.contains('active-filter')) showActive();\n\t\t\t        else if (activeFilter.classList.contains('in-progress-filter')) showInProgress();\n\t\t\t        else if (activeFilter.classList.contains('complete-filter')) showCompleted();\n\t\t\t    }\n\t\t\t\tfunction updateQuestProgress(questId, currentCount, targetCount) {\n\t\t\t\t    var element = document.querySelector(`li\[data-quest-id=\"${questId}\"\]`);\n\t\t\t\t    if (!element) return;\n\n\t\t\t\t    var progressText = element.querySelector('.quest-progress');\n\t\t\t\t    if (progressText)\n\t\t\t\t        progressText.innerHTML = `Progress: ${currentCount} / ${targetCount}`;\n\n\t\t\t\t    var fill = element.querySelector('.progress-bar-fill');\n\t\t\t\t    if (fill) {\n\t\t\t\t        var percent = targetCount > 0 ? (currentCount / targetCount) * 100 : 0;\n\t\t\t\t        fill.style.width = percent + '%';\n\t\t\t\t    }\n\t\t\t\t}\n                function toggleDetails(element) {\n                    element.classList.toggle('expanded');\n                    const details = element.querySelector('.quest-details');\n                    if (element.classList.contains('expanded')) {\n                        details.style.maxHeight = details.scrollHeight + 'px';\n                        details.querySelectorAll('.quest-name, .quest-objective').forEach(el => {\n                            el.style.maxHeight = 'none';\n                            el.style.overflow = 'visible';\n                            el.style.textOverflow = 'initial';\n                        });\n                    } else {\n                        details.style.maxHeight = null;\n                        details.querySelectorAll('.quest-name').forEach(el => {\n                            el.style.maxHeight = '40px';\n                            el.style.overflow = 'hidden';\n                            el.style.textOverflow = 'ellipsis';\n                        });\n                        details.querySelectorAll('.quest-objective').forEach(el => {\n                            el.style.maxHeight = '60px';\n                            el.style.overflow = 'hidden';\n                            el.style.textOverflow = 'ellipsis';\n                        });\n                    }\n                }\n                function showActive() {\n                    document.querySelectorAll('#quest-list li').forEach(el => el.classList.add('hidden'));\n                    const activeQuest = document.querySelector('#quest-list .active-quest') || document.querySelector('#quest-list .in-progress');\n                    if (activeQuest) activeQuest.classList.remove('hidden');\n                    updateButtonStyles('active');\n                }\n                function showInProgress() {\n                    document.querySelectorAll('#quest-list li').forEach(el => el.classList.add('hidden'));\n                    document.querySelectorAll('#quest-list .in-progress').forEach(el => el.classList.remove('hidden'));\n                    updateButtonStyles('in-progress');\n                }\n                function showCompleted() {\n                    document.querySelectorAll('#quest-list li').forEach(el => el.classList.add('hidden'));\n                    document.querySelectorAll('#quest-list .completed').forEach(el => el.classList.remove('hidden'));\n                    updateButtonStyles('completed');\n                }\n\t\t\t\tfunction updateButtonStyles(activeView) {\n\t\t\t\t    document.querySelectorAll('.nav-button').forEach(btn => btn.classList.remove('active'));\n\t\t\t\t    if(activeView === 'active')\n\t\t\t\t        document.querySelector('.active-filter').classList.add('active');\n\t\t\t\t    else if(activeView === 'in-progress')\n\t\t\t\t        document.querySelector('.in-progress-filter').classList.add('active');\n\t\t\t\t    else if(activeView === 'completed')\n\t\t\t\t        document.querySelector('.complete-filter').classList.add('active');\n\t\t\t\t}\n\n                function setActiveQuest(questId) {\n                    var isActive = false;\n                    var items = document.querySelectorAll(\"#quest-list li\");\n                    for (var i = 0; i < items.length; i++) {\n                        if (items\[i\].dataset.questId === questId && items\[i\].classList.contains('active-quest')) {\n                            isActive = true;\n                            break;\n                        }\n                    }\n                    var newQuestId = isActive ? 'none' : questId;\n                    window.location.href = 'byond://?src=\ref[src];action=set_active_quest;quest_id=' + newQuestId;\n                }\n                setTimeout(function() {\n                    showActive();\n                }, 50);\n            </script>\n        </body>\n        </html>\n        "
	src << browse(html, "window=QuestBook.browser1")
/mob/Player/proc/UpdateQuestBrowserProgress(quest_id, current_count, target_count)
	if(!quest_id || !current_count || !target_count)
		return
	var/params = list2params(list(quest_id, current_count, target_count))
	src << output("[params]", "QuestBook.browser1:updateQuestProgress")
/mob/Player/proc/ShowQuestCompassBrowser()
	var/html = ""
	html += "\n\n<!DOCTYPE html>\n<html>\n<head>\n    <meta charset='UTF-8'>\n    <meta name='viewport' content='width=device-width, initial-scale=1.0'>\n    <link href='https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css' rel='stylesheet'>\n    <link href='https://fonts.googleapis.com/css2?family=Orbitron:wght@400;700&family=Exo+2:wght@400;600&display=swap' rel='stylesheet'>\n    <style>\n:root {\n    --primary-color: #00b7eb; /* Vibrant cyan for primary elements */\n    --secondary-color: #ff8c00; /* Warm orange for accents */\n    --bg-color: #0d1b2a; /* Dark blue for background */\n    --compass-size: 35vw; /* Manjši kompas za majhno okno */\n    --glow-color: rgba(0, 183, 235, 0.5); /* Soft cyan glow */\n}\n\n* {\n    box-sizing: border-box;\n}\n\nbody {\n    background: linear-gradient(135deg, var(--bg-color), #1b263b);\n    color: var(--primary-color);\n    font-family: 'Exo 2', sans-serif;\n    margin: 0;\n    min-height: 100vh;\n    display: flex;\n    justify-content: center;\n    align-items: center;\n    overflow: hidden;\n\n}\n\n.container {\n    background: rgba(10, 25, 47, 0.85);\n    border-radius: 10px; /* Manjši radius za majhno okno */\n    padding: 1rem; /* Manj paddinga */\n    backdrop-filter: blur(8px);\n    width: 90vw;\n    max-width: 220px; /* Omejimo širino za majhno okno */\n    height: auto;\n    box-shadow: 0 4px 16px rgba(0, 183, 235, 0.2); /* Manjši shadow */\n    display: flex;\n    flex-direction: column;\n    align-items: center;\n    gap: 0.8rem; /* Manjši razmik */\n}\n\nh3 {\n    font-family: 'Orbitron', sans-serif;\n    font-size: clamp(0.7rem, 2.5vw, 0.9rem); /* Manjša pisava */\n    margin: 0;\n    text-shadow: 0 0 6px var(--glow-color);\n    letter-spacing: 0.5px; /* Manjši letter-spacing */\n}\n\n.btn-custom {\n    background: linear-gradient(45deg, var(--primary-color), var(--secondary-color));\n    color: #fff;\n    border: none;\n    padding: clamp(0.3rem, 0.8vw, 0.4rem) clamp(0.6rem, 1.5vw, 0.8rem); /* Manjši gumbi */\n    border-radius: 6px; /* Manjši radius */\n    font-family: 'Exo 2', sans-serif;\n    font-weight: 600;\n    font-size: clamp(0.6rem, 1.8vw, 0.7rem); /* Manjša pisava */\n    transition: all 0.3s ease;\n    position: relative;\n    overflow: hidden;\n}\n\n.btn-custom:hover {\n    transform: translateY(-1px); /* Manjši premik */\n    box-shadow: 0 2px 10px var(--glow-color); /* Manjši shadow */\n    background: linear-gradient(45deg, var(--secondary-color), var(--primary-color));\n}\n\n.btn-danger {\n    background: linear-gradient(45deg, #ff4d4d, #ff8c00);\n}\n\n.btn-danger:hover {\n    box-shadow: 0 2px 10px rgba(255, 77, 77, 0.5);\n}\n\n#quest-direction {\n    font-size: clamp(0.6rem, 1.8vw, 0.7rem); /* Manjša pisava */\n    min-height: 1.5rem; /* Manjša višina */\n    text-align: center;\n    text-shadow: 0 0 4px var(--glow-color);\n    background: rgba(0, 183, 235, 0.1);\n    padding: 0.3rem 0.6rem; /* Manj paddinga */\n    border-radius: 6px;\n    border: 1px solid rgba(0, 183, 235, 0.3);\n    width: 100%;\n    text-transform: uppercase;\n}\n\n#compass {\n    width: var(--compass-size);\n    height: var(--compass-size);\n    position: relative;\n    background: radial-gradient(circle, rgba(0, 183, 235, 0.1), transparent);\n    border: 1px solid var(--primary-color); /* Tanjša obroba */\n    border-radius: 50%;\n    box-shadow: 0 0 8px var(--glow-color), inset 0 0 6px var(--glow-color); /* Manjši shadow */\n}\n\n.arrow {\n    width: calc(var(--compass-size) * 0.5);\n    height: calc(var(--compass-size) * 0.5);\n    background: var(--primary-color);\n    clip-path: polygon(\n        0% 45%, 50% 40%, 50% 20%, 100% 50%,\n        50% 80%, 50% 60%, 0% 55%\n    );\n    position: absolute;\n    top: 50%;\n    left: 50%;\n    transform: translate(-50%, -50%) rotate(-90deg);\n    transform-origin: center;\n    transition: transform 0.5s cubic-bezier(0.25, 0.1, 0.25, 1);\n    filter: drop-shadow(0 0 4px var(--glow-color)); /* Manjši drop-shadow */\n}\n\n.cardinal {\n    position: absolute;\n    color: var(--primary-color);\n    font-family: 'Orbitron', sans-serif;\n    font-size: clamp(0.5rem, 1.2vw, 0.6rem); /* Manjša pisava */\n    font-weight: 700;\n    text-shadow: 0 0 3px var(--glow-color); /* Manjši shadow */\n}\n\n/* Glavne smeri */\n.cardinal.n { top: 3%; left: 50%; transform: translateX(-50%); }\n.cardinal.s { bottom: 3%; left: 50%; transform: translateX(-50%); }\n.cardinal.e { right: 3%; top: 50%; transform: translateY(-50%); }\n.cardinal.w { left: 3%; top: 50%; transform: translateY(-50%); }\n\n.pulse {\n    animation: pulse 2s infinite ease-in-out;\n}\n\n@keyframes pulse {\n    0% { transform: scale(1); opacity: 1; }\n    50% { transform: scale(1.05); opacity: 0.8; } /* Manjša animacija */\n    100% { transform: scale(1); opacity: 1; }\n}\n\n@media (max-width: 300px) {\n    .container {\n        padding: 0.8rem;\n        width: 95vw;\n        max-width: 200px; /* Še manjša širina */\n    }\n    :root {\n        --compass-size: 40vw; /* Manjši kompas */\n    }\n    h3 {\n        font-size: clamp(0.6rem, 2vw, 0.8rem);\n    }\n}\n\n@media (max-width: 180px) {\n    .container {\n        padding: 0.6rem;\n    }\n    :root {\n        --compass-size: 45vw;\n    }\n}\n    </style>\n\t\t\t</head>\n\n\t\t\t<body>\n\t\t\t\t<div class='container'>\n\t\t\t\t\t<h3>Compass Navigation</h3>\n\t\t\t\t\t<div id='quest-direction'> No quest</div>\n\t\t\t\t\t<div id='compass'>\n\t\t\t\t\t    <div class='arrow' id='arrow'></div>\n\t\t\t\t\t    <div class='cardinal n'>N</div>\n\t\t\t\t\t    <div class='cardinal s'>S</div>\n\t\t\t\t\t    <div class='cardinal e'>E</div>\n\t\t\t\t\t    <div class='cardinal w'>W</div>\n\n\t\t\t\t\t</div>\n\t\t\t\t</div> "
	html += "\n\t\t\t\t<script>\n\t\t\t\t\t// Set smaller window size\n\t\t\t\t\tif (window.location === window.parent.location) {\n\t\t\t\t\t\twindow.resizeTo(100, 200);\n\t\t\t\t\t}\n\n\t\t\t\t\tfunction updateDirection(text) {\n\t\t\t\t\t\tdocument.getElementById(\"quest-direction\").innerHTML = text;\n\t\t\t\t\t}\n\n\t\t\t\t\tfunction findQuest() {\n\t\t\t\t\t\twindow.location.href = \"byond://winset?command=ShowQuestDirection\";\n\t\t\t\t\t\tclearInterval(window.queryUpdateLoop);\n\t\t\t\t\t\twindow.queryUpdateLoop = setInterval(() => {\n\t\t\t\t\t\t\twindow.location.href = \"byond://winset?command=ShowQuestDirection\";\n\t\t\t\t\t\t}, 1000);\n\t\t\t\t\t}\n\n\t\t\t\t\tfunction hideDirection() {\n\t\t\t\t\t\tupdateDirection(\"\");\n\t\t\t\t\t\tupdateCompass(\"here\");\n\t\t\t\t\t\tclearInterval(window.queryUpdateLoop);\n\t\t\t\t\t}\n\n\t\t\t\t\tfunction updateCompass(direction) {\n\t\t\t\t\t\tlet angle;\n\t\t\t\t\t\tswitch (direction) {\n\t\t\t\t\t\t\tcase \"north\": angle = 0; break;\n\t\t\t\t\t\t\tcase \"northeast\": angle = 45; break;\n\t\t\t\t\t\t\tcase \"east\": angle = 90; break;\n\t\t\t\t\t\t\tcase \"southeast\": angle = 135; break;\n\t\t\t\t\t\t\tcase \"south\": angle = 180; break;\n\t\t\t\t\t\t\tcase \"southwest\": angle = 225; break;\n\t\t\t\t\t\t\tcase \"west\": angle = 270; break;\n\t\t\t\t\t\t\tcase \"northwest\": angle = 315; break;\n\t\t\t\t\t\t\tcase \"here\": angle = 0; break;\n\t\t\t\t\t\t\tdefault: angle = 0;\n\t\t\t\t\t\t}\n\t\t\t\t\t\tconst compass = document.getElementById(\"arrow\");\n\t\t\t\t\t\tif (compass) {\n\t\t\t\t\t\t\tcompass.style.transform = \"translate(-50%, -50%) rotate(\" + (angle + 270) + \"deg)\";\n\t\t\t\t\t\t}\n\t\t\t\t\t}\n\t\t\t\t\tfindQuest();\n\t\t\t\t</script>\n\t\t\t</body>\n\t\t\t</html>\n"
	// opcode 319 PushEval and its Pop - source not identified, not reproduced
	winset(src, "questFinder", "is-visible=true")
	src << browse(html, "window=questFinder.questFinderB")
/mob/Player/proc/GetQuestItemFromMap()
	for(var/q in quest_npc_data)
		var/quest_id = q["id"]
		if(quest_id in quests)
			var/datum/Quest/Q = quests[quest_id]
			if(Q.quest_state == "InProgress")
				continue
			if(Q.quest_state != "Complete")
				continue
			continue
		return q
	return null
/mob/Player/proc/HasQuest(quest_id)
	return quests[quest_id] != null
/mob/Player/proc/AssignQuest(datum/Quest/quest)
	if(!HasQuest(quest.id))
		quests[quest.id] = quest
		quest.quest_state = "InProgress"
		UpdateQuestBrowser()
		AddGameLog("New Quest Assigned: [quest.name]")
	else AddGameLog("You already have this quest.")
/mob/Player/proc/QuestComplete(quest_id)
	if(quests[quest_id])
		var/datum/Quest/Q = quests[quest_id]
		Q.quest_state = "Complete"
		AddGameLog("Quest [Q.name] completed!")
		var/visible = winget(src, "questBookChild", "is-visible")
		if(visible == "true")
			UpdateQuestBrowser()
/mob/Player/proc/UpdateQuestProgress()
	for(var/datum/Quest/quest in quests)
		if(quest.quest_state == "InProgress")
			quest.CheckProgress(src)
/mob/Player/proc/HasItem(item_type, amount)
	var/count = 0
	for(var/obj/item in inventory)
		if(istype(item, item_type))
			count++
	return count >= amount
/mob/Player/proc/HandleNPC(obj/Npcs/O as obj)
	set waitfor = 0
	if(winget(src, "npcWindowChild", "is-visible") == "false")
		Frozen = 1
		var/title = O.name
		var/icon = O.PortretIcon
		var/windowText = ""
		if(istype(O, /obj/QuestItem))
			windowText = GetQuestDialogue(O)
		else if(istype(O, /obj/Npcs/King_Kai))
			windowText = !bubblechought ? "Your objective is to simply catch bubbles, good luck." : "Have fun [src]. You may now return to planet Earth."
		else if(istype(O, /obj/Npcs/Gregory))
			if(level < 15)
				windowText = "I don't think you are ready for King Kai's training, come back when you are level 15."
			else if(!gregoryhit)
				windowText = "If you want to learn King Kai's secret technique you are going to have to use this mallet to hit me, good luck though there is no chance you will manage to catch me!"
				onKaiPlanet -= src
				loc = locate(217, 25, 5)
				dead = "GregoryPlanet"
				client.screen -= hud_elements["Catch"]
				HandleGregoryPlanet()
			else windowText = "I can't believe you actually caught me..."
		else if(istype(O, /obj/Npcs))
			windowText = O.npctext
		NpcWindowBrowser(title, icon, windowText)
		sleep(2)
		if(src)
			winshow(src, "npcWindowChild", 1)
	else
		Frozen = 0
		winshow(src, "npcWindowChild", 0)
		winset(src, "MainWindow.map", "focus=true")
		if(quest_ready_to_complete)
			CompleteQuestAndLevelUp()
		if(src in onKaiPlanet)
			BubblesCought()
/mob/Player/proc/GetQuestDialogue(obj/QuestItem/q as obj)
	if(!q.creationFunction)
		return "This NPC doesn't have a quest."
	if(!CheckIfQuestComplete(src, q.QuestName) && !CheckForOpenQuest(src, q.QuestName))
		if(level < q.questlvl)
			return "I don't think you will be able to help me, come back when you are level [q.questlvl]."
		AssignQuest(call(q.creationFunction)())
		if(q.QuestName == "PolicemanQuest")
			if(!hud_elements["Net"])
				hud_elements["Net"] = new/obj/Hud/Net(client)
			else client.screen += hud_elements["Net"]
		return q.text_ || "No quest text defined."
	if(CheckIfQuestComplete(src, q.QuestName))
		return q.text_questCompleted_ || "You have already completed this quest."
	var/datum/Quest/Q = quests[q.QuestName]
	if(Q && Q.quest_state == "InProgress")
		var/datum/QuestObjective/KillObjective/objective = locate() in Q.objectives
		if(objective && objective.current_count >= objective.target_count)
			quest_ready_to_complete = Q
			return "Good Job. Here is your reward!"
	return q.text_questonGoing_ || "Keep going!"
/mob/Player/proc/CloseNPCwindow()
	var/mob/Player/m = src
	if(winget(m, "npcWindowChild", "is-visible") == "false")
		return
	m.Frozen = 0
	winshow(m, "npcWindowChild", 0)
	winset(m, "MainWindow.map", "focus=true")
	if(quest_ready_to_complete)
		m.CompleteQuestAndLevelUp()
	if(m in onKaiPlanet)
		m.BubblesCought()
/mob/Player/proc/KingKaiVisit()
	var/mob/Player/m = src
	m.WarpAndSetup(locate(pick(322, 325), 141, 5), 0, 0, 0, 0)
	m.dir = 2
	m.Frozen = 0
/mob/Player/proc/GrandKaiVisit()
	var/mob/Player/m = src
	if(m.level != 200)
		m.Frozen = 0
		show_damage(m, "Require level 200!", "#FFFFFF", "Verdana", 3, 200, rand(-2, 2), 5, 15, 3, null, 0, 0)
	else
		m.WarpAndSetup(locate(216, 30, 2), 0, 0, 0, 0)
		m.dir = 2
		m.Frozen = 0
/mob/Player/proc/CompleteQuestAndLevelUp()
	if(quest_ready_to_complete == quests["PolicemanQuest"])
		client.screen -= hud_elements["Net"]
		hud_elements["Net"] = null
	quest_ready_to_complete.Complete(src)
	Level_Up()
	UpdateHud()
	quest_ready_to_complete = null
/mob/Player/proc/BubblesCought()
	var/mob/Player/m = src
	var/obj/Npcs/King_Kai/g = locate() in oview(1)
	if(g)
		if(m.bubblechought)
			onKaiPlanet -= m
			m.client.screen -= m.hud_elements["Catch"]
			m.bubblechought = 0
			m.dead = 0
			m.powerlevel = m.maxpowerlevel
			m.ki = m.maxki
			m.stamina = m.maxstamina
			m.planet = "Earth"
			m.overlays -= /obj/overlay/halo
			var/locations = list(locate(206, 42, 2), locate(210, 42, 2), locate(206, 31, 2), locate(210, 31, 2), locate(222, 42, 2), locate(226, 42, 2), locate(222, 31, 2), locate(226, 31, 2))
			m.loc = pick(locations)
			m.safezone = 1
			m.UpdateHud()
/mob/Player/proc/Save_Mob()
	set background = 1
	var/savefile/F = new("SaveFiles/players/[ckey]([slotSelected]).sav")
	Write(F)
	AddGameLog("Character has been saved!")
/mob/Player/proc/UpdateBagNew()
	var/html
	var/mob/Player/m = src
	html = "\n        <html>\n        <head>\n            <meta charset='UTF-8'>\n            <link href='https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css' rel='stylesheet' integrity='sha384-T3c6CoIi6uLrA9TneNEoa7RxnatzjcDSCmG1MXxSR1GAsXEV/Dwwykc2MPK8M2HN' crossorigin='anonymous'>\n            <link href='https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css' rel='stylesheet'>\n            <style>\n                body {\n                    background: linear-gradient(135deg, #0a0f1a, #1c2526);\n                    color: #e0e0e0;\n                    font-family: 'Orbitron', 'Segoe UI', sans-serif;\n                    margin: 0;\n                    padding: 8px;\n                    overflow: hidden;\n                }\n                body::-webkit-scrollbar {\n                    width: 6px;\n                }\n                body::-webkit-scrollbar-track {\n                    background: #1a2333;\n                    border-radius: 3px;\n                    box-shadow: inset 0 0 3px #00f0ff33;\n                }\n                body::-webkit-scrollbar-thumb {\n                    background: linear-gradient(to bottom, #00f0ff, #00b8d4);\n                    border-radius: 3px;\n                    box-shadow: 0 0 4px #00f0ffaa;\n                }\n                body::-webkit-scrollbar-thumb:hover {\n                    background: linear-gradient(to bottom, #00b8d4, #008ba3);\n                }\n                body {\n                    scrollbar-width: thin;\n                    scrollbar-color: #00f0ff #1a2333;\n                }\n                .container {\n                    max-width: 450px;\n                    margin: auto;\n                    background: rgba(10, 15, 26, 0.9);\n                    border: 2px solid #00f0ff;\n                    border-radius: 8px;\n                    box-shadow: 0 0 10px #00f0ff66;\n                    padding: 8px;\n                    height: 350px;\n                    display: flex;\n                    flex-direction: column;\n                    overflow: hidden;\n                }\n                .header {\n                    text-align: center;\n                    color: #FFD700;\n                    font-size: 18px;\n                    font-weight: bold;\n                    text-transform: uppercase;\n                    text-shadow: 0 0 5px #00f0ffaa;\n                    padding: 5px 0;\n                    border-bottom: 2px solid #00f0ff;\n                    animation: glow 2s infinite alternate;\n                }\n                .stats-bar {\n                    background: linear-gradient(to right, #1a2333, #2b3a4d);\n                    padding: 6px;\n                    border-radius: 5px;\n                    box-shadow: inset 0 0 5px #00f0ff33;\n                    margin: 6px 0;\n                    display: flex;\n                    justify-content: space-around;\n                    flex-wrap: wrap;\n                    border: 1px solid #00f0ff44;\n                }\n                .stats-bar .stat {\n                    font-size: 11px;\n                    color: #00f0ff;\n                    font-weight: bold;\n                    text-shadow: 0 0 2px #00f0ffaa;\n                    display: flex;\n                    align-items: center;\n                }\n                .stats-bar .stat i {\n                    margin-right: 4px;\n                    color: #ffd700;\n                    font-size: 12px;\n                    animation: pulse 1.5s infinite;\n                }\n                .nav-tabs {\n                    border-bottom: none;\n                    display: flex;\n                    justify-content: center;\n                    gap: 6px;\n                    margin-bottom: 8px;\n                }\n                .nav-link {\n                    background: linear-gradient(to right, #1a2333, #2b3a4d);\n                    color: #00f0ff;\n                    font-weight: bold;\n                    text-transform: uppercase;\n                    padding: 5px 10px;\n                    border: 1px solid #00f0ff;\n                    border-radius: 4px;\n                    transition: all 0.3s ease;\n                    box-shadow: 0 0 2px #00f0ff66;\n                    font-size: 10px;\n                }\n                .nav-link:hover {\n                    background: linear-gradient(to right, #2b3a4d, #3c5266);\n                    color: #ffd700;\n                    transform: translateY(-1px);\n                    box-shadow: 0 0 5px #00f0ffaa;\n                }\n                .nav-link.active {\n                    background: linear-gradient(to right, #00f0ff, #00b8d4);\n                    color: #0a0f1a;\n                    border: none;\n                    box-shadow: 0 0 8px #00f0ffcc;\n                    transform: scale(1.05);\n                }\n                .tab-content {\n                    flex-grow: 1;\n                    overflow: hidden;\n                }\n                .tab-pane {\n                    padding: 8px;\n                    background: rgba(26, 35, 51, 0.8);\n                    border-radius: 5px;\n                    box-shadow: inset 0 0 5px #00f0ff33;\n                    border: 1px solid #00f0ff44;\n                    height: 100%;\n                    overflow-y: auto;\n                }\n                .item-card {\n                    background: linear-gradient(145deg, #1f2a35, #2b3e4a);\n                    padding: 8px;\n                    border-radius: 5px;\n                    margin-bottom: 8px;\n                    border: 1px solid #00f0ff66;\n                    transition: all 0.3s ease;\n                    display: flex;\n                    align-items: center;\n                    box-shadow: 0 0 4px #00f0ff44;\n                }\n                .item-card:hover {\n                    transform: translateY(-2px);\n                    box-shadow: 0 0 8px #00f0ffaa;\n                    background: linear-gradient(145deg, #2b3a4d, #3c5266);\n                }\n                .item-card img {\n                    width: 35px;\n                    height: 35px;\n                    border: 2px solid #ffd700;\n                    border-radius: 4px;\n                    margin-right: 10px;\n                    filter: drop-shadow(0 0 2px #ffd70066);\n                }\n                .item-details {\n                    flex-grow: 1;\n                }\n                .item-name {\n                    font-size: 13px;\n                    font-weight: bold;\n                    color: #00f0ff;\n                    text-shadow: 0 0 2px #00f0ffaa;\n                    margin-bottom: 2px;\n                }\n                .item-amount, .skill-cooldown {\n                    font-size: 11px;\n                    color: #e0e0e0;\n                    margin-bottom: 4px;\n                    font-weight: bold;\n                }\n                .btn-custom {\n                    font-size: 10px;\n                    padding: 3px 6px;\n                    font-weight: bold;\n                    border-radius: 3px;\n                    transition: all 0.3s ease;\n                    text-decoration: none;\n                    margin-right: 4px;\n                    border: 1px solid #00f0ff;\n                    box-shadow: 0 0 2px #00f0ff66;\n                }\n                .btn-wear {\n                    background: linear-gradient(to right, #32CD32, #28a428);\n                    color: #ffffff;\n                }\n                .btn-wear:hover {\n                    background: linear-gradient(to right, #28a428, #1e7b1e);\n                    transform: scale(1.1);\n                    box-shadow: 0 0 5px #32CD32aa;\n                }\n                .btn-unwear {\n                    background: linear-gradient(to right, #ffd700, #e6c200);\n                    color: #0a0f1a;\n                }\n                .btn-unwear:hover {\n                    background: linear-gradient(to right, #e6c200, #ccab00);\n                    transform: scale(1.1);\n                    box-shadow: 0 0 5px #ffd700aa;\n                }\n                .btn-drop {\n                    background: linear-gradient(to right, #FF4C4C, #CC3C3C);\n                    color: #ffffff;\n                }\n                .btn-drop:hover {\n                    background: linear-gradient(to right, #CC3C3C, #A32F2F);\n                    transform: scale(1.1);\n                    box-shadow: 0 0 5px #FF4C4Caa;\n                }\n                .btn-use {\n                    background: linear-gradient(to right, #32CD32, #28a428);\n                    color: #ffffff;\n                }\n                .btn-use:hover {\n                    background: linear-gradient(to right, #28a428, #1e7b1e);\n                    transform: scale(1.1);\n                    box-shadow: 0 0 5px #32CD32aa;\n                }\n                .btn-use.hidden {\n                    visibility: hidden;\n                }\n                @keyframes glow {\n                    from { text-shadow: 0 0 2px #00f0ffaa; }\n                    to { text-shadow: 0 0 8px #00f0ffcc; }\n                }\n                @keyframes pulse {\n                    0% { transform: scale(1); }\n                    50% { transform: scale(1.4); }\n                    100% { transform: scale(1); }\n                }\n            </style>\n            <link href='https://fonts.googleapis.com/css2?family=Orbitron:wght@400;700&display=swap' rel='stylesheet'>\n            <script>\n                function toggleButton(button) {\n                    if(button.innerText === 'Wear') {\n                        button.innerText = 'Unwear';\n                        button.className = 'btn-custom btn-unwear';\n                    } else {\n                        button.innerText = 'Wear';\n                        button.className = 'btn-custom btn-wear';\n                    }\n                }\n\n                function dropItem(itemId, amountId, tabId) {\n                    var amountElem = document.getElementById(amountId);\n                    if (amountElem) {\n                        var currentAmount = parseInt(amountElem.innerText.replace('Amount: X', ''), 10);\n                        if (currentAmount > 1) {\n                            amountElem.innerText = 'Amount: X' + (currentAmount - 1);\n                        } else {\n                            var item = document.getElementById(itemId);\n                            if(item && item.parentNode) {\n                                item.parentNode.removeChild(item);\n                            }\n                        }\n                    }\n                    // Prikaži pravilen zavihek po akciji\n                    var tab = document.getElementById(tabId);\n                    if(tab) {\n                        var bsTab = new bootstrap.Tab(tab);\n                        bsTab.show();\n                    }\n                }\n\n                function updateItemAmount(itemId, amount) {\n                    var amountElem = document.getElementById('amount_' + itemId);\n                    if (amountElem) {\n                        if (amount > 0) {\n                            amountElem.innerText = 'Amount: X' + amount;\n                        } else {\n                            var item = document.getElementById('item_' + itemId);\n                            if(item && item.parentNode) {\n                                item.parentNode.removeChild(item);\n                            }\n                        }\n                    }\n                }\n\n                function updateClothingItem(itemId, name, amount, iconSrc, iconState, worn) {\n                    var tab = document.getElementById('clothes');\n                    var item = document.getElementById('item_' + itemId);\n                    var buttonText = worn ? 'Unwear' : 'Wear';\n                    var buttonClass = worn ? 'btn-custom btn-unwear' : 'btn-custom btn-wear';\n                    var html = `\n                        <div class='item-card' id='item_${itemId}'>\n                            <img src='${iconSrc}?state=${iconState}'>\n                            <div class='item-details'>\n                                <div class='item-name'>${name}</div>\n                                <div id='amount_${itemId}' class='item-amount'>Amount: X${amount}</div>\n                                <a href='byond://winset?id=;command=ItemVerb ${itemId} Wear' class='${buttonClass}' onclick='toggleButton(this)'>${buttonText}</a>\n                                <a href='byond://winset?id=;command=ItemVerb ${itemId} Drop' class='btn-custom btn-drop' onclick='dropItem(\"item_${itemId}\", \"amount_${itemId}\", \"clothes-tab\")'>Drop</a>\n                            </div>\n                        </div>`;\n                    if (item) {\n                        item.outerHTML = html;\n                    } else {\n                        tab.innerHTML += html;\n                    }\n                }\n\n                function updateSkillItem(itemId, name, iconSrc, iconState, cooldown) {\n                    var tab = document.getElementById('skills');\n                    var item = document.getElementById('item_' + itemId);\n                    var html = `\n                        <div class='item-card' id='item_${itemId}'>\n                            <img src='${iconSrc}?state=${iconState}'>\n                            <div class='item-details'>\n                                <div class='item-name'>${name}</div>\n                                <div class='skill-cooldown'>Cooldown: ${cooldown} seconds</div>\n                            </div>\n                        </div>`;\n                    if (item) {\n                        item.outerHTML = html;\n                    } else {\n                        tab.innerHTML += html;\n                    }\n                }\n\n                function updateItem(itemId, name, amount, iconSrc, iconState, usable) {\n                    var tab = document.getElementById('items');\n                    var item = document.getElementById('item_' + itemId);\n                    var buttonClass = usable == 1 ? 'btn-custom btn-use' : 'btn-custom btn-use hidden';\n                    var html = `\n                        <div class='item-card' id='item_${itemId}'>\n                            <img src='${iconSrc}?state=${iconState}'>\n                            <div class='item-details'>\n                                <div class='item-name'>${name}</div>\n                                <div id='amount_${itemId}' class='item-amount'>Amount: X${amount}</div>\n                                <a href='byond://winset?id=;command=ItemVerb ${itemId} Use' class='${buttonClass}'>Use</a>\n                            </div>\n                        </div>`;\n                    if (item) {\n                        item.outerHTML = html;\n                    } else {\n                        tab.innerHTML += html;\n                    }\n                }\n\n                function saveTab(tabId) {\n                    window.location = 'byond://?src=\ref[src]&action=SaveBagTab&tab=' + tabId;\n                }\n\n                window.onload = function() {\n                    var tabs = document.querySelectorAll('.nav-link');\n                    tabs.forEach(function(tab) {\n                        tab.addEventListener('click', function() {\n                            saveTab(tab.id);\n                        });\n                    });\n                };\n            </script>\n        </head>\n        <body>\n            <div class='container'>\n                <h1 class='header'>Inventory</h1>\n                <div class='stats-bar'>\n                    <div class='stat'><i class='fas fa-coins'></i> Zenni: [m.zenni] $</div>\n                    <div class='stat'><i class='fas fa-piggy-bank'></i> Bank: [m.bankedzenni] $</div>\n                    <div class='stat'><i class='fas fa-gem'></i> Coins: [m.coins]</div>\n                </div>\n\n                <ul class='nav nav-tabs' id='bagTabs' role='tablist'>\n                    <li class='nav-item'>\n                        <a class='nav-link [m.lastBagTab == "clothes-tab" ? "active" : ""]' id='clothes-tab' data-bs-toggle='tab' href='#clothes' role='tab'>Clothes</a>\n                    </li>\n                    <li class='nav-item'>\n                        <a class='nav-link [m.lastBagTab == "skills-tab" ? "active" : ""]' id='skills-tab' data-bs-toggle='tab' href='#skills' role='tab'>Skills</a>\n                    </li>\n                    <li class='nav-item'>\n                        <a class='nav-link [m.lastBagTab == "items-tab" ? "active" : ""]' id='items-tab' data-bs-toggle='tab' href='#items' role='tab'>Items</a>\n                    </li>\n                </ul>\n\n                <div class='tab-content' id='bagTabContent'>\n                    <!-- Clothes Tab -->\n                    <div class='tab-pane fade [m.lastBagTab == "clothes-tab" ? "show active" : ""]' id='clothes' role='tabpanel'>\n        "
	for(var/obj/Clothing/i in m.contents)
		var/item_id = "\ref[i]"
		var/amount_id = "amount_\ref[i]"
		var/button_text = i.worn ? "Unwear" : "Wear"
		var/button_class = i.worn ? "btn-custom btn-unwear" : "btn-custom btn-wear"
		html += "<div class='item-card' id='item_[item_id]'>"
		html += "<img src='\ref[i.icon]?state=[i.icon_state]'>"
		html += "<div class='item-details'>"
		html += "<div class='item-name'>[i.name]</div>"
		html += "<div id='[amount_id]' class='item-amount'>Amount: X[i.Amount]</div>"
		html += "<a href='byond://winset?id=;command=ItemVerb \ref[i] Wear' class='[button_class]' onclick='toggleButton(this)'>[button_text]</a>"
		html += "<a href='byond://winset?id=;command=ItemVerb \ref[i] Drop' class='btn-custom btn-drop' onclick='dropItem(\"item_[item_id]\", \"[amount_id]\", \"clothes-tab\")'>Drop</a>"
		html += "</div></div>"
	html += "\n                    </div>\n\n                    <!-- Skills Tab -->\n                    <div class='tab-pane fade [m.lastBagTab == "skills-tab" ? "show active" : ""]' id='skills' role='tabpanel'>\n        "
	for(var/technique_name in m.learnedTechniques)
		var/obj/Technique/T = m.learnedTechniques[technique_name]
		if(!T.passive)
			var/item_id = "\ref[T]"
			html += "<div class='item-card' id='item_[item_id]'>"
			html += "<img src='\ref[T.icon]?state=[T.icon_state]'>"
			html += "<div class='item-details'>"
			html += "<div class='item-name'>[T.name]</div>"
			html += "<div class='skill-cooldown'>Cooldown: [T.cooldown] seconds</div>"
			html += "</div></div>"
	html += "\n                    </div>\n\n                    <!-- Items Tab -->\n                    <div class='tab-pane fade [m.lastBagTab == "items-tab" ? "show active" : ""]' id='items' role='tabpanel'>\n        "
	for(var/obj/Items/i in m.contents)
		var/item_id = "\ref[i]"
		var/amount_id = "amount_\ref[i]"
		var/button_class = i.usable == 1 ? "btn-custom btn-use" : "btn-custom btn-use hidden"
		html += "<div class='item-card' id='item_[item_id]'>"
		html += "<img src='\ref[i.icon]?state=[i.icon_state]'>"
		html += "<div class='item-details'>"
		html += "<div class='item-name'>[i.name]</div>"
		html += "<div id='[amount_id]' class='item-amount'>Amount: X[i.Amount]</div>"
		html += "<a href='byond://winset?id=;command=ItemVerb \ref[i] Use' class='[button_class]'>Use</a>"
		html += "</div></div>"
	html += "\n                    </div>\n                </div>\n            </div>\n            <script src='https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js' integrity='sha384-C6RzsynM9kWDrMNeT87bh95OGNyZPhcTNXj1NW7RuBCsyN/o0jlpcV8Qyq46cDfL' crossorigin='anonymous'></script>\n        </body>\n        </html>\n        "
	m << browse(html, "window=Bag.items")
/mob/Player/proc/UpdateClothingItem(obj/Clothing/i as obj)
	if(!i)
		return
	var/params = list2params(list("\ref[i]", i.name, i.Amount, "\ref[i.icon]", i.icon_state, i.worn ? 1 : 0))
	src << output("[params]", "Bag.items:updateClothingItem")
/mob/Player/proc/UpdateSkillItem(technique_name)
	var/obj/Technique/T = learnedTechniques[technique_name]
	if(!T || T.passive)
		return
	var/params = list2params(list("\ref[T]", T.name, "\ref[T.icon]", T.icon_state, T.cooldown))
	src << output("[params]", "Bag.items:updateSkillItem")
/mob/Player/proc/UpdateItem(obj/Items/i as obj)
	if(!i)
		return
	var/params = list2params(list("\ref[i]", i.name, i.Amount, "\ref[i.icon]", i.icon_state, i.usable))
	src << output("[params]", "Bag.items:updateItem")
/mob/Player/proc/UpdateItemAmount(item as obj)
	if(!item)
		return
	var/params = list2params(list("\ref[item]", item:Amount))
	src << output("[params]", "Bag.items:updateItemAmount")
/mob/Player/proc/CheckIfAnyClothesStored()
	for(var/category_name in myClothes)
		var/icon_list = myClothes[category_name]
		if(icon_list && icon_list:len)
			for(var/icon_path in icon_list)
				overlays += icon_path
			break
/mob/Player/proc/UpdateJunkWindow()
	var/html
	var/m = src
	html = "\n        <html>\n        <head>\n<style>\n\tbody {\n\t\tfont-family: 'Orbitron', sans-serif;\n\t\tbackground: radial-gradient(circle at center, #0d0d0d, #1a1a1a);\n\t\tcolor: #e0e0e0;\n\t\tmargin: 0;\n\t\tpadding: 12px;\n\t\tfont-size: 12px;\n\t}\n\n\th1 {\n\t\ttext-align: center;\n\t\tcolor: #ffd700;\n\t\tfont-size: 20px;\n\t\ttext-shadow: 0 0 6px rgba(255, 215, 0, 0.6);\n\t\tmargin-bottom: 16px;\n\t\tborder-bottom: 2px solid #333;\n\t\tpadding-bottom: 6px;\n\t}\n\n\t.grid-container {\n\t\tdisplay: block;\n\t\tpadding: 10px;\n\t}\n\n\t.item {\n\t\tbackground: linear-gradient(135deg, #1e2a35, #2b3a48);\n\t\tborder: 2px solid #3a4a5a;\n\t\tborder-radius: 8px;\n\t\tbox-shadow: 0 3px 10px rgba(255, 215, 0, 0.15);\n\t\tpadding: 10px;\n\t\tmargin-bottom: 12px;\n\t\ttransition: transform 0.3s ease, box-shadow 0.3s ease;\n\t\tdisplay: flex;\n\t\talign-items: center;\n\t}\n\n\t.item:hover {\n\t\ttransform: scale(1.015);\n\t\tbox-shadow: 0 5px 15px rgba(255, 215, 0, 0.3);\n\t}\n\n\t.item img.item-icon {\n\t\twidth: 44px;\n\t\theight: 44px;\n\t\tborder: 2px solid #ffd700;\n\t\tborder-radius: 6px;\n\t\tmargin-right: 12px;\n\t\tfilter: drop-shadow(0 0 4px rgba(255, 215, 0, 0.4));\n\t\tobject-fit: cover;\n\t}\n\n\t.item-details {\n\t\tflex: 1;\n\t\tdisplay: flex;\n\t\tflex-direction: column;\n\t}\n\n\t.item-name {\n\t\tfont-size: 14px;\n\t\tfont-weight: bold;\n\t\tcolor: #ffeb3b;\n\t\ttext-shadow: 0 0 4px rgba(255, 235, 59, 0.5);\n\t\tmargin-bottom: 3px;\n\t}\n\n\t.item-amount {\n\t\tfont-size: 12px;\n\t\tcolor: #b0bec5;\n\t\tfont-weight: 500;\n\t\tmargin-bottom: 5px;\n\t}\n\n\t.wear-button, .drop-button {\n\t\tfont-size: 11px;\n\t\tpadding: 4px 10px;\n\t\tfont-weight: bold;\n\t\tborder: none;\n\t\tborder-radius: 5px;\n\t\tcursor: pointer;\n\t\ttext-align: center;\n\t\ttransition: background 0.2s ease, transform 0.2s ease;\n\t}\n\n\t.wear-button {\n\t\tbackground: linear-gradient(to right, #66ff99, #33cc66);\n\t\tcolor: #0d0d0d;\n\t\tbox-shadow: 0 2px 6px rgba(51, 204, 102, 0.4);\n\t}\n\n\t.wear-button:hover {\n\t\tbackground: linear-gradient(to right, #55ff88, #2ebf66);\n\t\ttransform: scale(1.05);\n\t}\n\n\t.wear-unwear {\n\t\tbackground: linear-gradient(to right, #ffea00, #ffc400);\n\t\tcolor: #000;\n\t\tbox-shadow: 0 2px 6px rgba(255, 214, 0, 0.4);\n\t}\n\n\t.drop-button {\n\t\tbackground: linear-gradient(to right, #ff6b6b, #e74c3c);\n\t\tcolor: #fff;\n\t\tmargin-left: 8px;\n\t\tbox-shadow: 0 2px 6px rgba(231, 76, 60, 0.3);\n\t}\n\n\t.drop-button:hover {\n\t\tbackground: linear-gradient(to right, #ff4d4d, #c0392b);\n\t\ttransform: scale(1.05);\n\t}\n</style>\n\n\n        <script>\n\n\n            function dropItem(itemId, amountId) {\n                var amountElem = document.getElementById(amountId);\n                if (amountElem) {\n                    var currentAmount = parseInt(amountElem.innerText.replace('Amount: X', ''), 10);\n                    if (currentAmount > 1) {\n                        amountElem.innerText = 'Amount: X' + (currentAmount - 1);\n                    } else {\n                        // If only one item left, remove the item entirely\n                        var item = document.getElementById(itemId);\n                        if(item && item.parentNode) {\n                            item.parentNode.removeChild(item);\n                        }\n                    }\n                }\n            }\n        </script>\n        </head>\n        <body>\n            <h1>Clothes:</h1>\n            <div class=\"grid-container\">\n        "
	for(var/obj/Clothing/i in m:contents)
		var/item_id = "item_/ref[i]"
		var/amount_id = "amount_/ref[i]"
		html += "<div class='item' id='[item_id]'>"
		html += "<img src='\ref[i.icon]?state=[i.icon_state]' class='item-icon'>"
		html += "<div class='item-details'>"
		html += "<div class='item-name'>[i.name]</div>"
		html += "<div id='[amount_id]' class='item-amount'>Amount: X[i.Amount]</div>"
		html += "<a href='byond://winset?id=;command=ItemVerb \ref[i] Sell' class='drop-button' onclick='dropItem(\"[item_id]\", \"[amount_id]\")'>Sell</a>"
		html += "</div></div>"
	html += "</div></body></html>"
	m << browse(html, "window=ShopWindow.items")
/mob/Player/proc/UpdateAllCooldowns()
	var/has_active_cooldowns = 0
	for(var/technique_name in learnedTechniques)
		var/obj/Technique/T = learnedTechniques[technique_name]
		if(T.remaining_cooldown > 0)
			T.Get_Remaining_Cooldown()
			has_active_cooldowns = 1
	return has_active_cooldowns
/mob/Player/proc/HasPrerequisitesMelee(mob/Player/m as mob, slot_index)
	var/A = m.learnedTechniques["FocusedPunch"]
	var/B = m.learnedTechniques["Dash"]
	var/C = m.learnedTechniques["SwiftArms"]
	var/D = m.learnedTechniques["Zanzoken"]
	var/D1 = m.learnedTechniques["KiPunch"]
	var/D2 = m.learnedTechniques["DragonFist"]
	var/E = m.learnedTechniques["SwiftStrike"]
	var/F = m.learnedTechniques["PowerStrike"]
	var/G = m.learnedTechniques["FocusStrike"]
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
/mob/Player/proc/HasPrerequisitesDef(mob/Player/m as mob, slot_index)
	var/A = m.learnedTechniques["Throw"]
	var/B = m.learnedTechniques["SolarFlare"]
	var/C = m.learnedTechniques["ConfuseWave"]
	var/D = m.learnedTechniques["Illusion"]
	var/D1 = m.learnedTechniques["EnergyBarrier"]
	var/D2 = m.learnedTechniques["EnergyRings"]
	var/E = m.learnedTechniques["Deflect"]
	var/F = m.learnedTechniques["Quickness"]
	var/G = m.learnedTechniques["Fortitude"]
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
/mob/Player/proc/CloseTechTreeHUD()
	winshow(src, "techTree", 0)
	tech_tree_is_open = 0
/mob/Player/proc/ToggleTechTreeHUD()
	if(tech_tree_is_open)
		winshow(src, "techTree", 0)
		tech_tree_is_open = 0
	else
		tech_tree_is_open = 1
		CenterWindow("techTree", 176, 330)
		ShowTechTreeWindowHUD()
/mob/Player/proc/ShowTechTreeWindowHUD()
	var/list/actions
	var/html
	var/type
	var/top
	var/left
	var/ref_src = "\ref[src]"
	switch(active_tree)
		if("kiMenu")
			actions = ki_actions
		if("meleeMenu")
			actions = melee_actions
		if("defMenu")
			actions = def_actions
	if(!actions)
		actions = new/list(18)
	html = "\n\t\t\t<html>\n\t\t\t<head>\n\t\t\t    <meta charset='UTF-8'>\n\t\t\t    <!-- Bootstrap 5 CSS -->\n\t\t\t    <link href='https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css' rel='stylesheet'>\n\t\t\t    <style>\n\t\t\t        body {\n\t\t\t\t            background: linear-gradient(to bottom, #0c0f17, #121b29);\n\t\t\t\t            color: #e5e5e5;\n\t\t\t\t            font-family: 'Orbitron', sans-serif;\n\t\t\t\t            padding: 8px;\n\t\t\t\t            text-align: center;\n\t\t\t\t            margin: 0;\n\t\t\t\t            transform: scale(0.92);\n\t\t\t\t            transform-origin: top left; /* ohrani pozicijo */\n\t\t\t\t        \toverflow: hidden;\n\n\t\t\t\t        }\n\n\t\t\t\t        .container {\n\t\t\t\t            width: 190px;\n\t\t\t\t            margin: 0 auto;\n\t\t\t\t            background: rgba(10, 15, 26, 0.9);\n\t\t\t\t            border: 2px solid #00eaff;\n\t\t\t\t            border-radius: 8px;\n\t\t\t\t            box-shadow: 0 0 15px #00eaff66;\n\t\t\t\t            padding: 8px;\n\t\t\t\t            transform: scale(0.92);\n\t\t\t\t            transform-origin: top left; /* ohrani pozicijo */\n\t\t\t\t        }\n\n\t\t                h2 {\n\t\t                    color: #FFD700;\n\t\t                    text-shadow: 0 0 5px #00eaffaa;\n\t\t                    margin: 0 0 6px 0;\n\t\t                    font-size: 18px;\n\t\t                    text-transform: uppercase;\n\t\t                }\n\n\t\t\t\t        .nav-buttons {\n\t\t\t\t            display: flex;\n\t\t\t\t            justify-content: center;\n\t\t\t\t            gap: 15px; /* Wider gap for premium spacing */\n\t\t\t\t            margin-top: 10px;\n\t\t\t\t        }\n\t\t\t\t        .nav-button {\n\t\t\t\t            width: 60px; /* Larger for text */\n\t\t\t\t            height: 30px;\n\t\t\t\t            border-radius: 8px; /* Rounded corners */\n\t\t\t\t            display: flex;\n\t\t\t\t            align-items: center;\n\t\t\t\t            justify-content: center;\n\t\t\t\t            text-decoration: none;\n\t\t\t\t            font-size: 10px;\n\t\t\t\t            font-weight: 700;\n\t\t\t\t            color: #e5e5e5;\n\t\t\t\t            transition: transform 0.2s, box-shadow 0.3s, background 0.3s; /* Smooth animations */\n\t\t\t\t        }\n\t\t\t\t        .skill-grid {\n\t\t\t\t            display: grid;\n\t\t\t\t            grid-template-columns: repeat(3, 40px);\n\t\t\t\t            grid-template-rows: repeat(6, 40px);\n\t\t\t\t            gap: 10px;\n\t\t\t\t            margin-top: -10px;\n\t\t\t\t            justify-content: center;\n\t\t\t\t        }\n\t\t\t\t\t\t.skill-slot {\n\t\t\t\t\t\t\tposition: relative;\n\t\t\t\t\t\t\twidth: 40px;\n\t\t\t\t\t\t\theight: 40px;\n\t\t\t\t\t\t\tdisplay: flex;\n\t\t\t\t\t\t\tjustify-content: center;\n\t\t\t\t\t\t\talign-items: center;\n\t\t\t\t\t\t\ttext-decoration: none;\n\t\t\t\t\t\t}\n\n\t\t\t\t\t\t.skill-slot img {\n\t\t\t\t\t\t\twidth: 40px;\n\t\t\t\t\t\t\theight: 40px;\n\t\t\t\t\t\t\tz-index: 2;\n\t\t\t\t\t\t}\n\n\t\t\t\t\t\t.skill-border {\n\t\t\t\t\t\t\tposition: absolute;\n\t\t\t\t\t\t\twidth: 42px;\n\t\t\t\t\t\t\theight: 42px;\n\t\t\t\t\t\t\tborder: 2px solid #00eaff;\n\t\t\t\t\t\t\tborder-radius: 25%;\n\t\t\t\t\t\t\tz-index: 1;\n\t\t\t\t\t\t\ttransition: 0.2s;\n\n\t\t\t\t\t\t}\n\n\t\t\t\t\t\t.skill-slot:hover .skill-border {\n\t\t\t\t\t\t\ttransform: scale(1.05);\n\t\t\t\t\t\t\tbox-shadow: 0 0 8px #00eaffaa;\n\t\t\t\t\t\t}\n\n\n\t\t\t\t        .skill-slot.empty {\n\t\t\t\t        \tborder: none; /* odstrani border */\n\t\t\t\t        \tbackground: rgba(10, 15, 26, 0.9);\n\n\t\t\t\t        }\n\n\t\t\t\t\t\t/* Bootstrap custom styles */\n\t\t\t\t\t\t.nav-buttons {\n\t\t\t\t\t\t    display: flex;\n\t\t\t\t\t\t    justify-content: center;\n\t\t\t\t\t\t    gap: 3px;\n\t\t\t\t\t\t    margin-top: 10px;\n\t\t\t\t\t\t}\n\t\t\t\t\t\t.nav-button {\n\t\t\t\t\t\t    width: 45px; /* Smaller width */\n\t\t\t\t\t\t    height: 22px; /* Smaller height */\n\t\t\t\t\t\t    border-radius: 8px; /* Rounded corners */\n\t\t\t\t\t\t    display: flex;\n\t\t\t\t\t\t    align-items: center;\n\t\t\t\t\t\t    justify-content: center;\n\t\t\t\t\t\t    text-decoration: none;\n\t\t\t\t\t\t    margin-top: -5px;\n\t\t\t\t\t\t    font-size: 11px; /* Smaller font */\n\t\t\t\t\t\t    font-weight: 700;\n\t\t\t\t\t\t    color: #e5e5e5;\n\t\t\t\t\t\t    transition: transform 0.2s, box-shadow 0.3s, background 0.3s; /* Smooth animations */\n\t\t\t\t\t\t}\n\t\t\t\t\t\t/* Bootstrap custom styles */\n\t\t\t\t\t\t.nav-button.kiMenu {\n\t\t\t\t\t\t    border-color: #00b7eb; /* Green border */\n\t\t\t\t\t\t    background: linear-gradient(180deg, rgba(70, 130, 180, 0.25), rgba(0, 234, 255, 0.1)); /* Blue-cyan gradient */\n\t\t\t\t\t\t}\n\t\t\t\t\t\t.nav-button.kiMenu:hover {\n\t\t\t\t\t\t    border-color: #00eaff; /* Cyan-blue on hover */\n\t\t\t\t\t\t    background: linear-gradient(180deg, rgba(0, 234, 255, 0.3), rgba(0, 234, 255, 0.15));\n\t\t\t\t\t\t    box-shadow: 0 0 12px rgba(0, 234, 255, 0.7);\n\t\t\t\t\t\t    transform: scale(1.08);\n\t\t\t\t\t\t}\n\t\t\t\t\t\t.nav-button.kiMenu.selected {\n\t\t\t\t\t\t    background: #00eaff !important; /* Cyan-blue for selected */\n\t\t\t\t\t\t    border-color: #00eaff !important;\n\t\t\t\t\t\t    color: #0c0f17 !important;\n\t\t\t\t\t\t    box-shadow: 0 0 15px rgba(0, 234, 255, 0.9) !important; /* Vivid cyan glow */\n\t\t\t\t\t\t    transform: scale(1.03);\n\t\t\t\t\t\t}\n\t\t\t\t\t\t.nav-button.meleeMenu {\n\t\t\t\t\t\t    border-color: #ff4500; /* Orange border */\n\t\t\t\t\t\t    background: linear-gradient(180deg, rgba(255, 69, 0, 0.25), rgba(255, 69, 0, 0.1)); /* Orange gradient */\n\t\t\t\t\t\t}\n\t\t\t\t\t\t.nav-button.meleeMenu:hover {\n\t\t\t\t\t\t    border-color: #ff4500; /* Brighter orange on hover */\n\t\t\t\t\t\t    background: linear-gradient(180deg, rgba(255, 69, 0, 0.3), rgba(255, 69, 0, 0.15));\n\t\t\t\t\t\t    box-shadow: 0 0 12px rgba(255, 69, 0, 0.7);\n\t\t\t\t\t\t    transform: scale(1.08);\n\t\t\t\t\t\t}\n\t\t\t\t\t\t.nav-button.meleeMenu.selected {\n\t\t\t\t\t\t    background: #ff4500 !important; /* Orange for selected */\n\t\t\t\t\t\t    border-color: #ff4500 !important;\n\t\t\t\t\t\t    color: #0c0f17 !important;\n\t\t\t\t\t\t    box-shadow: 0 0 15px rgba(255, 69, 0, 0.9) !important; /* Fiery orange glow */\n\t\t\t\t\t\t    transform: scale(1.03);\n\t\t\t\t\t\t}\n\t\t\t\t\t\t.nav-button.defMenu {\n\t\t\t\t\t\t    border-color: #228B22; /* Forest green border */\n\t\t\t\t\t\t    background: linear-gradient(180deg, rgba(34, 139, 34, 0.25), rgba(34, 139, 34, 0.1)); /* Dark green gradient */\n\t\t\t\t\t\t}\n\t\t\t\t\t\t.nav-button.defMenu:hover {\n\t\t\t\t\t\t    border-color: #228B22; /* Dark green on hover */\n\t\t\t\t\t\t    background: linear-gradient(180deg, rgba(34, 139, 34, 0.3), rgba(34, 139, 34, 0.15));\n\t\t\t\t\t\t    box-shadow: 0 0 12px rgba(34, 139, 34, 0.7);\n\t\t\t\t\t\t    transform: scale(1.08);\n\t\t\t\t\t\t}\n\t\t\t\t\t\t.nav-button.defMenu.selected {\n\t\t\t\t\t\t    background: #228B22 !important; /* Dark green for selected */\n\t\t\t\t\t\t    border-color: #228B22 !important;\n\t\t\t\t\t\t    color: #e5e5e5 !important; /* Light text for contrast */\n\t\t\t\t\t\t    box-shadow: 0 0 15px rgba(34, 139, 34, 0.9) !important; /* Robust green glow */\n\t\t\t\t\t\t    transform: scale(1.03);\n\t\t\t\t\t\t}\n\t\t\t\t\t\t.lines {\n\t\t\t\t\t\t\tposition: absolute;\n\t\t\t\t\t\t\ttop: -11;\n\t\t\t\t\t\t\tleft: 0;\n\t\t\t\t\t\t\twidth: 100%;\n\t\t\t\t\t\t\theight: 100%;\n\t\t\t\t\t\t\tpointer-events: none; /* Da ne moti klikov */\n\t\t\t\t\t\t}\n\n\t\t\t\t\t\t.line {\n\t\t\t\t\t\t\tbackground: #00eaff;\n\t\t\t\t\t\t\tposition: absolute;\n\t\t\t\t\t\t\tbox-shadow: 0 0 8px #00eaffaa;\n\n\t\t\t\t\t\t}\n\n\t\t\t\t\t\t.line.vertical {\n\t\t\t\t\t\t\twidth: 4px;\n\t\t\t\t\t\t\theight: 8px;\n\t\t\t\t\t\t}\n\n\t\t\t\t\t\t.line.horizontal {\n\t\t\t\t\t\t\twidth: 8px;\n\t\t\t\t\t\t\theight: 4px;\n\t\t\t\t\t\t}\n\n\t\t\t\t\t}\n\t\t\t    </style>\n\t\t\t    <link href='https://fonts.googleapis.com/css2?family=Orbitron:wght@400;700&display=swap' rel='stylesheet'>\n\t\t\t</head>\n\t\t\t<body>\n\t\t\t    <div class='container'>\n\t\t\t        <h2>Tech Tree</h2>\n\t\t\t\t\t\t<link href=\"https://cdn.jsdelivr.net/npm/bootstrap-icons/font/bootstrap-icons.css\" rel=\"stylesheet\">\n\n\n\t\t\t\t\t\t<div class='nav-buttons'>\n\t\t\t\t\t\t    <a class='nav-button kiMenu btn btn-outline-success [active_tree == "kiMenu" ? "selected" : ""]' href='byond://?src=[ref_src];command=NavButtonPress;nav_id=kiMenu'>\n\t\t\t\t\t\t        <i class=\"bi bi-stars\"></i> KI\n\t\t\t\t\t\t    </a>\n\t\t\t\t\t\t    <a class='nav-button meleeMenu btn btn-outline-danger [active_tree == "meleeMenu" ? "selected" : ""]' href='byond://?src=[ref_src];command=NavButtonPress;nav_id=meleeMenu'>\n\t\t\t\t\t\t        <i class=\"bi bi-lightning-charge-fill\"></i> STR\n\t\t\t\t\t\t    </a>\n\t\t\t\t\t\t    <a class='nav-button defMenu btn btn-outline-primary [active_tree == "defMenu" ? "selected" : ""]' href='byond://?src=[ref_src];command=NavButtonPress;nav_id=defMenu'>\n\t\t\t\t\t\t        <i class=\"bi bi-shield-shaded\"></i> DEF\n\t\t\t\t\t\t    </a>\n\t\t\t\t\t\t</div>\n\t\t\t\t\t\t<br>\n\n\t\t\t        <div class='skill-grid'>\n\t\t\t"
	for(var/i = 1 to 18)
		if(i == 16 || i == 18)
			html += "<div class='skill-slot empty'></div>"
		else
			var/action = actions[i]
			var/icon_file = action ? action["icon"] : 'kitechtree.dmi'
			var/icon_state = action ? action["iconState"] : "[i]"
			html += "\n\t\t\t\t\t\t<a class='skill-slot' href='byond://?src=[ref_src];command=SkillSlotPress;slot_index=[i]'>\n\t\t\t\t\t\t\t<div class=\"skill-border\"></div>\n\t\t\t\t\t\t\t<img src='\ref[icon_file]?state=[icon_state]' alt='Slot [i]'>\n\t\t\t\t\t\t</a>\n\t\t\t\t\t"
	html += "<div class='lines'>"
	for(var/line in lines)
		type = line["type"]
		top = line["top"]
		left = line["left"]
		html += "<div class='line [type]' style='top:[top]px; left:[left]px;'></div>"
	html += "</div>"
	src << browse(html, "window=techTreeBrowser")
/mob/Player/proc/SkillSlotPress(slot_index)
	if(slot_index == 16 || slot_index == 18)
		return
	switch(active_tree)
		if("kiMenu")
			if(!HasPrerequisitesKi(src, slot_index))
				AddGameLog("You need to learn skills in order!", "gray")
				return
			var/action = ki_actions[slot_index]
			var/obj/Technique/T = learnedTechniques[action["type"]]
			if(T)
				ShowTechUpdateWindowHUD(T.name, T.icon, T.icon_state, T.learncost, T.updateTxT, T.updateLevel, action["type"])
			else ShowTechUpdateWindowHUD(action["name"], action["icon"], action["iconState"], action["cost"], action["Txt"], 0, action["type"])
			ToggleTechTreeHUD()
		if("meleeMenu")
			if(!HasPrerequisitesMelee(src, slot_index))
				AddGameLog("You need to learn skills in order!", "gray")
				return
			var/action = melee_actions[slot_index]
			var/obj/Technique/T = learnedTechniques[action["type"]]
			if(T)
				ShowTechUpdateWindowHUD(T.name, T.icon, T.icon_state, T.learncost, T.updateTxT, T.updateLevel, action["type"])
			else ShowTechUpdateWindowHUD(action["name"], action["icon"], action["iconState"], action["cost"], action["Txt"], 0, action["type"])
			ToggleTechTreeHUD()
		if("defMenu")
			if(!HasPrerequisitesDef(src, slot_index))
				AddGameLog("You need to learn skills in order!", "gray")
				return
			var/action = def_actions[slot_index]
			var/obj/Technique/T = learnedTechniques[action["type"]]
			if(T)
				ShowTechUpdateWindowHUD(T.name, T.icon, T.icon_state, T.learncost, T.updateTxT, T.updateLevel, action["type"])
			else ShowTechUpdateWindowHUD(action["name"], action["icon"], action["iconState"], action["cost"], action["Txt"], 0, action["type"])
			ToggleTechTreeHUD()
	CenterWindow("techupdate", 270, 260)
/mob/Player/proc/ShowTechUpdateWindowHUD(Tname, Ticon, TiconState, Tcost, TupdateTxT, Tlvl, Ttype)
	var/html
	tech_update_is_open = 1
	var/ref_src = "\ref[src]"
	var/is_max_level = Tlvl == 5 ? "max-level" : ""
	html = "\n<html>\n<head>\n    <meta charset='UTF-8'>\n    <link href='https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css' rel='stylesheet'>\n    <style>\n        body {\n            background: transparent;\n            color: #e5e5e5;\n            font-family: 'Orbitron', sans-serif;\n            margin: 0;\n            padding: 0;\n        }\n        .modal-overlay {\n            position: fixed;\n            top: -5px;\n            left: -23px;\n            width: 90%;\n            height: 90%;\n            background: rgba(0, 0, 0, 0.85);\n            display: flex;\n            justify-content: center;\n            align-items: center;\n        }\n        .modal-box {\n            width: 320px;\n            height: 300px;\n            background: linear-gradient(180deg, #0a0f1a, #1a2333);\n            border: 3px solid #00eaff;\n            border-radius: 12px;\n            box-shadow: 0 0 25px rgba(0, 234, 255, 0.6), inset 0 0 8px rgba(0, 234, 255, 0.4);\n            padding: 15px;\n            text-align: center;\n            transform: scale(0.85);\n    \t\ttransform-origin: center;\n        }\n        h2 {\n            color: #00eaff;\n            text-shadow: 0 0 8px #00eaffcc;\n            margin: 0 0 10px 0;\n            font-size: 16px;\n            font-weight: 700;\n            text-transform: uppercase;\n            letter-spacing: 1px;\n        }\n        .skill-header {\n            display: flex;\n            align-items: center;\n            justify-content: center;\n            gap: 20px;\n            margin: 10px 0;\n        }\n        .skill-icon {\n            width: 40px;\n            height: 40px;\n            border: 2px solid #00eaff;\n            border-radius: 10%;\n            box-shadow: 0 0 12px #00eaffaa, inset 0 0 4px #00eaff66;\n            transition: transform 0.2s;\n            object-fit: contain;\n        }\n        .skill-icon:hover {\n            transform: scale(1.1);\n        }\n        .skill-name {\n            color: #F8F596;\n            font-size: 12px;\n            font-weight: 700;\n            background: linear-gradient(90deg, #F8F596, #FFD700);\n            -webkit-background-clip: text;\n            -webkit-text-fill-color: transparent;\n            text-shadow: 0 0 6px rgba(248, 245, 150, 0.6);\n        }\n        .skill-cost {\n            color: #e5e5e5;\n            font-size: 12px;\n            margin: 6px 0;\n            text-shadow: 0 0 4px #00000066;\n        }\n        .tech-points {\n            color: #00eaff;\n            font-size: 12px;\n            margin: 6px 0;\n            text-shadow: 0 0 4px #00eaffaa;\n        }\n        .skill-desc {\n            color: #d0d0d0;\n            font-size: 12px;\n            margin: 8px 0;\n            line-height: 1.4;\n            font-size: 12px\n            text-shadow: 0 0 3px #00000066;\n        }\n        .progress-bar-container {\n            position: relative;\n            width: 100%;\n            height: 8px;\n            background: linear-gradient(90deg, #1a1a2e, #2a2a4a);\n            border: 2px solid #00CED1;\n            border-radius: 10px;\n            margin: 8px auto;\n            overflow: hidden;\n            box-shadow: 0 0 10px rgba(0, 206, 209, 0.3), inset 0 0 5px rgba(0, 206, 209, 0.2);\n        }\n        .progress-bar {\n            height: 100%;\n            background: linear-gradient(90deg, #00CED1, #00BFFF, #00CED1);\n            transition: width 0.6s ease-in-out;\n            box-shadow: 0 0 8px #00CED1aa;\n            position: relative;\n            overflow: hidden;\n            animation: pulse 1.5s infinite;\n        }\n        .progress-bar.max-level {\n            background: #0FFF50;\n            animation: sparkle 2s infinite, pulse 1.5s infinite;\n        }\n        .progress-bar.animate-fill {\n            animation: fill 0.6s ease-in-out forwards, pulse 1.5s infinite;\n        }\n        .progress-bar::after {\n            content: '';\n            position: absolute;\n            top: 0;\n            left: 0;\n            width: 100%;\n            height: 100%;\n            background: linear-gradient(90deg, transparent, rgba(255, 255, 255, 0.3), transparent);\n            animation: shine 1.2s infinite;\n        }\n        .progress-bar::before {\n            content: '';\n            position: absolute;\n            top: 0;\n            left: 0;\n            width: 100%;\n            height: 100%;\n            background: linear-gradient(90deg, rgba(0, 206, 209, 0.1), transparent, rgba(0, 206, 209, 0.1));\n            animation: glow 2s infinite;\n        }\n        .progress-levels {\n            position: absolute;\n            top: 0;\n            left: 0;\n            width: 100%;\n            height: 100%;\n            pointer-events: none;\n            background-image: linear-gradient(\n                to right,\n                transparent 19%,\n                rgba(255, 215, 0, 0.5) 20%,\n                transparent 21%,\n                transparent 39%,\n                rgba(255, 215, 0, 0.5) 40%,\n                transparent 41%,\n                transparent 59%,\n                rgba(255, 215, 0, 0.5) 60%,\n                transparent 61%,\n                transparent 79%,\n                rgba(255, 215, 0, 0.5) 80%,\n                transparent 81%\n            );\n            background-size: 100% 100%;\n            background-position-x: 0%;\n            transition: background-position-x 0.6s ease-in-out;\n        }\n        .progress-label {\n            color: #FFFFFF;\n            font-size: 12px;\n            font-weight: 700;\n            text-shadow: 0 0 6px rgba(0, 0, 0, 0.8);\n            text-align: center;\n            margin-bottom: 5px;\n        }\n        @keyframes shine {\n            0% { transform: translateX(-100%); }\n            100% { transform: translateX(100%); }\n        }\n        @keyframes pulse {\n            0% { box-shadow: 0 0 8px #00CED1aa; }\n            50% { box-shadow: 0 0 12px #00CED1cc; }\n            100% { box-shadow: 0 0 8px #00CED1aa; }\n        }\n        @keyframes glow {\n            0% { opacity: 0; }\n            50% { opacity: 1; }\n            100% { opacity: 0; }\n        }\n        @keyframes fill {\n            0% { opacity: 0.5; }\n            50% { opacity: 1; }\n            100% { opacity: 1; }\n        }\n        @keyframes sparkle {\n            0% { box-shadow: 0 0 8px #FFD700aa; }\n            20% { box-shadow: 0 0 15px #FFD700, 0 0 20px #FFFFFF; }\n            40% { box-shadow: 0 0 8px #FFD700aa; }\n            60% { box-shadow: 0 0 15px #FFD700, 0 0 20px #FFFFFF; }\n            100% { box-shadow: 0 0 8px #FFD700aa; }\n        }\n        .action-buttons {\n            display: flex;\n            justify-content: center;\n            gap: 15px;\n            margin-top: 10px;\n        }\n        .action-button {\n            width: 90px;\n            height: 32px;\n            border-radius: 8px;\n            display: flex;\n            align-items: center;\n            justify-content: center;\n            text-decoration: none;\n            font-size: 13px;\n            font-weight: 700;\n            color: #e5e5e5;\n            transition: transform 0.15s, box-shadow 0.2s, background 0.2s, border-color 0.2s;\n            border: 2px solid;\n            text-transform: uppercase;\n            box-shadow: 0 0 5px rgba(0, 0, 0, 0.5);\n        }\n        .action-button:hover {\n            transform: scale(1.1);\n            box-shadow: 0 0 15px rgba(255, 255, 255, 0.7);\n        }\n        .action-button.update {\n            border-color: #00ff00;\n            background: linear-gradient(180deg, rgba(0, 255, 0, 0.3), rgba(0, 255, 0, 0.15));\n        }\n        .action-button.update:hover {\n            border-color: #00ff00;\n            background: linear-gradient(180deg, rgba(0, 255, 0, 0.4), rgba(0, 255, 0, 0.2));\n            box-shadow: 0 0 15px rgba(0, 255, 0, 0.9);\n        }\n        .action-button.close {\n            border-color: #ff4500;\n            background: linear-gradient(180deg, rgba(255, 69, 0, 0.3), rgba(255, 69, 0, 0.15));\n        }\n        .action-button.close:hover {\n            border-color: #ff4500;\n            background: linear-gradient(180deg, rgba(255, 69, 0, 0.4), rgba(255, 69, 0, 0.2));\n            box-shadow: 0 0 15px rgba(255, 69, 0, 0.9);\n        }\n        .skill-info {\n            display: flex;\n            flex-direction: column;\n            align-items: center;\n            margin-top: 4px;\n        }\n        .action-button.update:disabled {\n            opacity: 0.5;\n            cursor: not-allowed;\n            transform: none;\n            box-shadow: 0 0 5px rgba(0, 0, 0, 0.5);\n        }\n    </style>\n    <link href='https://fonts.googleapis.com/css2?family=Orbitron:wght@400;700&display=swap' rel='stylesheet'>\n</head>\n<body>\n    <div class='modal-overlay'>\n        <div class='modal-box'>\n            <h2>Tech Update</h2>\n            <div class='skill-header'>\n                <img class='skill-icon' src='\ref[Ticon]?state=[TiconState]' alt='Skill Icon'>\n                <div class='skill-info'>\n                    <div class='skill-name'>[Tname]</div>\n                    <div class='skill-cost'>Update Cost: [Tcost]</div>\n                </div>\n            </div>\n            <div class='tech-points'>POINTS LEFT: [techniquePoints]</div>\n            <div class='skill-desc'>[TupdateTxT]</div>\n            <div class='progress-bar-container' data-current-level='[Tlvl]'>\n                <div class='progress-bar [is_max_level]' id='progressBar' style='width: 0%;'></div>\n                <div class='progress-label'>Level [Tlvl]/5</div>\n                <div class='progress-levels'>\n                    <div></div>\n                    <div></div>\n                    <div></div>\n                </div>\n            </div>\n            <div class='action-buttons'>\n                <button class='action-button update btn btn-outline-success' id='updateButton'>Update</button>\n                <a class='action-button close btn btn-outline-danger' href='byond://?src=[ref_src];command=CloseTechUpdate'>Close</a>\n            </div>\n        </div>\n    </div>\n<script>\ndocument.addEventListener('DOMContentLoaded', function() {\n    const progressBar = document.querySelector('.progress-bar');\n    const updateButton = document.querySelector('.action-button.update');\n    const progressContainer = document.querySelector('.progress-bar-container');\n    const currentLevel = parseInt(progressContainer.getAttribute('data-current-level'));\n\n    // Initialize sessionStorage keys if not set\n    if (!sessionStorage.getItem('previousLevel')) {\n        sessionStorage.setItem('previousLevel', '0');\n    }\n    if (!sessionStorage.getItem('isUpdate')) {\n        sessionStorage.setItem('isUpdate', 'false');\n    }\n\n    // Get previous level and update flag\n    let previousLevel = parseInt(sessionStorage.getItem('previousLevel'));\n    const isUpdate = sessionStorage.getItem('isUpdate') === 'true';\n\n    // Disable button initially\n    updateButton.disabled = true;\n\n    // Calculate target width\n    const targetWidth = currentLevel * 20;\n\n    // Handle animation\n    if (isUpdate && previousLevel < currentLevel && currentLevel <= 5) {\n        // Update animation: from previous level to current level\n        progressBar.style.width = `${previousLevel * 20}%`;\n        progressBar.offsetWidth; // Trigger reflow\n        progressBar.style.width = `${targetWidth}%`;\n        progressBar.classList.add('animate-fill');\n        // Reset isUpdate flag for next load\n        sessionStorage.setItem('isUpdate', 'false');\n    } else {\n        // Initial or refresh animation: from 0% to current level\n        progressBar.style.width = '0%';\n        progressBar.offsetWidth; // Trigger reflow\n        progressBar.style.width = `${targetWidth}%`;\n        progressBar.classList.add('animate-fill');\n    }\n\n    // Update previousLevel for next load\n    sessionStorage.setItem('previousLevel', currentLevel);\n\n    // Re-enable button after animation\n    progressBar.addEventListener('animationend', function(event) {\n        if (event.animationName === 'fill') {\n            updateButton.disabled = false;\n            progressBar.classList.remove('animate-fill');\n        }\n    });\n\n    // Set update flag and trigger BYOND command\n    updateButton.addEventListener('click', function() {\n        sessionStorage.setItem('isUpdate', 'true');\n        window.location.href = \"byond://?src=[ref_src];command=UpdateTech;type=[Ttype];cost=[Tcost]\";\n    });\n});\n</script>\n</body>\n</html>\n            "
	src << browse(html, "window=techupdate.techupateBrowser")
/mob/Player/proc/HideTechUpdateWindowHUD()
	ToggleTechTreeHUD()
	winshow(src, "techupdate", 0)
/mob/Player/proc/CanUseTenXKamehameha(T as obj)
	var/mob/Player/m = src
	if(!T)
		m.AddGameLog("You haven't learned Ten X Kamehameha yet.", "red")
		return 0
	if(m.transforming || m.Afk || m.Frozen || m.dazed || m.resting || m.ringed || m.poweruping || m.meditating || m.confused || m.flying)
		m.AddGameLog("<font color=gray>You cannot Ten X Kamehameha in your current state.")
		return 0
	if(m.inspace || m.safezone || m.dead)
		m.AddGameLog("<font color=gray>You cannot Ten X Kamehameha here.")
		return 0
	if(T:cost && m.ki < T:cost)
		m.AddGameLog("<font color=gray>You don't have enough ki.", "gray")
		return 0
	return 1
/mob/Player/proc/CanUseBeamCannon(T as obj)
	var/mob/Player/m = src
	if(!T)
		m.AddGameLog("You haven't learned Beam Cannon yet.", "red")
		return 0
	if(m.transforming || m.Afk || m.Frozen || m.dazed || m.resting || m.ringed || m.poweruping || m.meditating || m.confused || m.flying)
		m.AddGameLog("<font color=gray>You cannot Beam Cannon in your current state.")
		return 0
	if(m.inspace || m.safezone || m.dead)
		m.AddGameLog("<font color=gray>You cannot Beam Cannon here.")
		return 0
	if(T:cost && m.ki < T:cost)
		m.AddGameLog("<font color=gray>You don't have enough ki.", "gray")
		return 0
	return 1
/mob/Player/proc/CanUseBigBang(T as obj)
	var/mob/Player/m = src
	if(!T)
		m.AddGameLog("You haven't learned Big Bang yet.", "red")
		return 0
	if(m.transforming || m.Afk || m.Frozen || m.dazed || m.resting || m.ringed || m.poweruping || m.meditating || m.confused || m.flying)
		m.AddGameLog("<font color=gray>You cannot Big Bang in your current state.")
		return 0
	if(m.inspace || m.safezone || m.dead)
		m.AddGameLog("<font color=gray>You cannot Big Bang here.")
		return 0
	if(T:cost && m.ki < T:cost)
		m.AddGameLog("<font color=gray>You don't have enough ki.", "gray")
		return 0
	return 1
/mob/Player/proc/CanUseBusterCannon(T as obj)
	var/mob/Player/m = src
	if(!T)
		m.AddGameLog("You haven't learned Buster Cannon yet.", "red")
		return 0
	if(m.transforming || m.Afk || m.Frozen || m.dazed || m.resting || m.ringed || m.poweruping || m.meditating || m.confused || m.flying)
		m.AddGameLog("<font color=gray>You cannot Buster Cannon in your current state.")
		return 0
	if(m.inspace || m.safezone || m.dead)
		m.AddGameLog("<font color=gray>You cannot Buster Cannon here.")
		return 0
	if(T:cost && m.ki < T:cost)
		m.AddGameLog("<font color=gray>You don't have enough ki.", "gray")
		return 0
	return 1
/mob/Player/proc/CanUseConfuseWave(T as obj)
	var/mob/Player/m = src
	if(!T)
		m.AddGameLog("You haven't learned Confuse Wave yet.", "red")
		return 0
	if(m.transforming || m.Afk || m.Frozen || m.dazed || m.resting || m.ringed || m.poweruping || m.meditating || m.confused || m.flying)
		m.AddGameLog("<font color=gray>You cannot Confuse Wave in your current state.")
		return 0
	if(m.inspace || m.safezone || m.dead)
		m.AddGameLog("<font color=gray>You cannot Confuse Wave here.")
		return 0
	if(T:cost && m.ki < T:cost)
		m.AddGameLog("<font color=gray>You don't have enough ki.", "gray")
		return 0
	return 1
/mob/Player/proc/CanUseCrusherBall(T as obj)
	var/mob/Player/m = src
	if(!T)
		m.AddGameLog("You haven't learned Crusher Ball yet.", "red")
		return 0
	if(m.transforming || m.Afk || m.Frozen || m.dazed || m.resting || m.ringed || m.poweruping || m.meditating || m.confused || m.flying)
		m.AddGameLog("<font color=gray>You cannot Crusher Ball in your current state.")
		return 0
	if(m.inspace || m.safezone || m.dead)
		m.AddGameLog("<font color=gray>You cannot Crusher Ball here.")
		return 0
	if(T:cost && m.ki < T:cost)
		m.AddGameLog("<font color=gray>You don't have enough ki.", "gray")
		return 0
	return 1
/mob/Player/proc/CanUseDragonFist(T as obj)
	var/mob/Player/m = src
	if(!T)
		m.AddGameLog("You haven't learned Dragon Fist yet.", "red")
		return 0
	if(m.transforming || m.Afk || m.Frozen || m.dazed || m.resting || m.ringed || m.poweruping || m.meditating || m.confused || m.flying)
		m.AddGameLog("<font color=gray>You cannot Dragon Fist in your current state.")
		return 0
	if(m.inspace || m.safezone || m.dead)
		m.AddGameLog("<font color=gray>You cannot Dragon Fist here.")
		return 0
	if(T:cost && m.stamina < T:cost)
		m.AddGameLog("<font color=gray>You don't have enough stamina.", "gray")
		return 0
	return 1
/mob/Player/proc/CanUseDynamite_Punch(T as obj)
	var/mob/Player/m = src
	if(!T)
		m.AddGameLog("You haven't learned Dynamite Punch yet.", "red")
		return 0
	if(m.transforming || m.Afk || m.Frozen || m.dazed || m.resting || m.ringed || m.poweruping || m.meditating || m.confused || m.flying)
		m.AddGameLog("<font color=gray>You cannot Dynamite Punch in your current state.")
		return 0
	if(m.inspace || m.safezone || m.dead)
		m.AddGameLog("<font color=gray>You cannot Dynamite Punch here.")
		return 0
	if(T:cost && m.stamina < T:cost)
		m.AddGameLog("<font color=gray>You don't have enough stamina.", "gray")
		return 0
	return 1
/mob/Player/proc/Perform_CloseDynamite_Punch(mob/target as mob, obj/Technique/T as obj)
	set waitfor = 0
	attacking = 1
	flick("Attack", src)
	var/damage = calculate_damage(round(T.updateLevel * 1.5) + strength, target.defense)
	damage(src, target, damage)
	sleep(T.attackSpeed)
	if(istype(src, /mob/Player))
		attacking = 0
/mob/Player/proc/Perform_LongDynamite_Punch(obj/Technique/T as obj)
	set waitfor = 0
	flick("Shoot 1", src)
	var/obj/beams/projectile = get_beam(/obj/beams/Dynamite_Punch)
	projectile.owner = src
	projectile.dir = dir
	projectile.speed = 8
	projectile.power = round(T.updateLevel * 105)
	projectile.statspower = strength
	projectile.length = T.Length
	projectile.loc = get_step(src, dir)
	walk(projectile, dir, 1)
	sleep(T.attackSpeed)
	if(istype(src, /mob/Player))
		attacking = 0
/mob/Player/proc/CanUseEnergyShield(T as obj)
	var/mob/Player/m = src
	if(!T)
		m.AddGameLog("You haven't learned Energy Shield yet.", "red")
		return 0
	if(m.transforming || m.Afk || m.Frozen || m.dazed || m.resting || m.ringed || m.poweruping || m.meditating || m.confused || m.flying)
		m.AddGameLog("<font color=gray>You cannot Energy Shield in your current state.")
		return 0
	if(m.inspace || m.safezone || m.dead)
		m.AddGameLog("<font color=gray>You cannot Energy Shield here.")
		return 0
	if(T:cost && m.ki < T:cost)
		m.AddGameLog("<font color=gray>You don't have enough ki.", "gray")
		return 0
	return 1
/mob/Player/proc/CanUseEnergyBarrier(T as obj)
	var/mob/Player/m = src
	if(!T)
		m.AddGameLog("You haven't learned Energy Barrier yet.", "red")
		return 0
	if(m.transforming || m.Afk || m.Frozen || m.dazed || m.resting || m.ringed || m.poweruping || m.meditating || m.confused || m.flying)
		m.AddGameLog("<font color=gray>You cannot Energy Barrier in your current state.")
		return 0
	if(m.inspace || m.safezone || m.dead)
		m.AddGameLog("<font color=gray>You cannot Energy Barrier here.")
		return 0
	if(T:cost && m.ki < T:cost)
		m.AddGameLog("<font color=gray>You don't have enough ki.", "gray")
		return 0
	return 1
/mob/Player/proc/CanUseEnergyDan(T as obj)
	var/mob/Player/m = src
	if(!T)
		m.AddGameLog("You haven't learned Energy Dan yet.", "red")
		return 0
	if(m.transforming || m.Afk || m.Frozen || m.dazed || m.resting || m.ringed || m.poweruping || m.meditating || m.confused || m.flying)
		m.AddGameLog("<font color=gray>You cannot Energy Dan in your current state.")
		return 0
	if(m.inspace || m.safezone || m.dead)
		m.AddGameLog("<font color=gray>You cannot Energy Dan here.")
		return 0
	if(T:cost && m.ki < T:cost)
		m.AddGameLog("<font color=gray>You don't have enough ki.", "gray")
		return 0
	return 1
/mob/Player/proc/CanUseEnergyRings(T as obj)
	var/mob/Player/m = src
	if(!T)
		m.AddGameLog("You haven't learned Energy Rings yet.", "red")
		return 0
	if(m.transforming || m.Afk || m.Frozen || m.dazed || m.resting || m.ringed || m.poweruping || m.meditating || m.confused || m.flying)
		m.AddGameLog("<font color=gray>You cannot Energy Rings in your current state.")
		return 0
	if(m.inspace || m.safezone || m.dead)
		m.AddGameLog("<font color=gray>You cannot Energy Rings here.")
		return 0
	if(T:cost && m.ki < T:cost)
		m.AddGameLog("<font color=gray>You don't have enough ki.", "gray")
		return 0
	return 1
/mob/Player/proc/CanUseFocused_Punch(T as obj)
	var/mob/Player/m = src
	if(!T)
		m.AddGameLog("You haven't learned Focused Punch yet.", "red")
		return 0
	if(m.transforming || m.Afk || m.Frozen || m.dazed || m.resting || m.ringed || m.poweruping || m.meditating || m.confused || m.flying)
		m.AddGameLog("<font color=gray>You cannot Focused Punch in your current state.")
		return 0
	if(m.inspace || m.safezone || m.dead)
		m.AddGameLog("<font color=gray>You cannot Focused Punch here.")
		return 0
	if(T:cost && m.stamina < T:cost)
		m.AddGameLog("<font color=gray>You don't have enough stamina.", "gray")
		return 0
	return 1
/mob/Player/proc/Perform_CloseRangePunch(mob/target as mob, obj/Technique/T as obj)
	set waitfor = 0
	attacking = 1
	flick("Attack", src)
	var/obj/Technique/B = learnedTechniques["SwiftArms"]
	var/obj/Technique/C = learnedTechniques["SwiftStrike"]
	var/cMultiplier = C ? C.updateLevel : 1
	var/damage = calculate_damage(round(T.updateLevel * 1.5 * (B ? B.updateLevel : 1) * cMultiplier) + strength, target.defense)
	damage(src, target, damage)
	sleep(T.attackSpeed)
	if(istype(src, /mob/Player))
		attacking = 0
/mob/Player/proc/Perform_LongRangePunch(obj/Technique/T as obj)
	set waitfor = 0
	flick("Shoot 1", src)
	var/obj/beams/projectile = get_beam(/obj/beams/Focused_Punch)
	projectile.owner = src
	projectile.dir = dir
	projectile.speed = 8
	var/obj/Technique/B = learnedTechniques["SwiftArms"]
	projectile.power = round(T.updateLevel * 1.5 * (B ? B.updateLevel : 1))
	projectile.statspower = strength
	projectile.length = T.Length
	projectile.loc = get_step(src, dir)
	walk(projectile, dir, 1)
	sleep(T.attackSpeed)
	if(istype(src, /mob/Player))
		attacking = 0
/mob/Player/proc/CanUseGoldenDragonFist(T as obj)
	var/mob/Player/m = src
	if(!T)
		m.AddGameLog("You haven't learned Golden Dragon Fist yet.", "red")
		return 0
	if(m.transforming || m.Afk || m.Frozen || m.dazed || m.resting || m.ringed || m.poweruping || m.meditating || m.confused || m.flying)
		m.AddGameLog("<font color=gray>You cannot Golden Dragon Fist in your current state.")
		return 0
	if(m.inspace || m.safezone || m.dead)
		m.AddGameLog("<font color=gray>You cannot Golden Dragon Fist here.")
		return 0
	if(T:cost && m.stamina < T:cost)
		m.AddGameLog("<font color=gray>You don't have enough stamina.", "gray")
		return 0
	return 1
/mob/Player/proc/CanUseHanaGaeshi(T as obj)
	var/mob/Player/m = src
	if(!T)
		m.AddGameLog("You haven't learned Hana Gaeshi yet.", "red")
		return 0
	if(m.transforming || m.Afk || m.Frozen || m.dazed || m.resting || m.ringed || m.poweruping || m.meditating || m.confused || m.flying)
		m.AddGameLog("<font color=gray>You cannot Hana Gaeshi in your current state.")
		return 0
	if(m.inspace || m.safezone || m.dead)
		m.AddGameLog("<font color=gray>You cannot Hana Gaeshi here.")
		return 0
	return 1
/mob/Player/proc/CanUseIllusion(T as obj)
	var/mob/Player/m = src
	if(!T)
		m.AddGameLog("You haven't learned Illusion yet.", "red")
		return 0
	if(m.transforming || m.Afk || m.Frozen || m.dazed || m.resting || m.ringed || m.poweruping || m.meditating || m.confused || m.flying)
		m.AddGameLog("<font color=gray>You cannot Illusion in your current state.")
		return 0
	if(m.inspace || m.safezone || m.dead)
		m.AddGameLog("<font color=gray>You cannot Illusion here.")
		return 0
	if(T:cost && m.ki < T:cost)
		m.AddGameLog("<font color=gray>You don't have enough ki.", "gray")
		return 0
	return 1
/mob/Player/proc/CanUseIT(T as obj)
	var/mob/Player/m = src
	if(!T)
		m.AddGameLog("You haven't learned Instant Transmission yet.", "red")
		return 0
	if(m.arena || m.transforming || m.Afk || m.Frozen || m.dazed || m.resting || m.ringed || m.poweruping || m.meditating || m.confused || m.flying)
		m.AddGameLog("<font color=gray>You cannot Instant Transmission in your current state.")
		return 0
	if(m.inspace || m.questzone || m.safezone || m.dead)
		m.AddGameLog("<font color=gray>You cannot Instant Transmission here.")
		return 0
	if(T:cost && m.ki < T:cost)
		m.AddGameLog("<font color=gray>You don't have enough ki.", "gray")
		return 0
	return 1
/mob/Player/proc/CanUseKaioken(T as obj)
	var/mob/Player/m = src
	if(!T)
		m.AddGameLog("You haven't learned Kaioken yet.", "red")
		return 0
	if(m.transforming || m.Afk || m.Frozen || m.dazed || m.resting || m.ringed || m.poweruping || m.meditating || m.confused || m.flying)
		m.AddGameLog("<font color=gray>You cannot Kaioken in your current state.")
		return 0
	if(m.inspace || m.safezone || m.dead)
		m.AddGameLog("<font color=gray>You cannot Kaioken here.")
		return 0
	return 1
/mob/Player/proc/CanUseKamehameha(T as obj)
	var/mob/Player/m = src
	if(!T)
		m.AddGameLog("You haven't learned Kamehameha yet.", "red")
		return 0
	if(m.transforming || m.Afk || m.Frozen || m.dazed || m.resting || m.ringed || m.poweruping || m.meditating || m.confused || m.flying)
		m.AddGameLog("<font color=gray>You cannot Kamehameha in your current state.")
		return 0
	if(m.inspace || m.safezone || m.dead)
		m.AddGameLog("<font color=gray>You cannot Kamehameha here.")
		return 0
	if(T:cost && m.ki < T:cost)
		m.AddGameLog("<font color=gray>You don't have enough ki.", "gray")
		return 0
	return 1
/mob/Player/proc/CanUseKi_Punch(T as obj)
	var/mob/Player/m = src
	if(!T)
		m.AddGameLog("You haven't learned Ki Punch yet.", "red")
		return 0
	if(m.transforming || m.Afk || m.Frozen || m.dazed || m.resting || m.ringed || m.poweruping || m.meditating || m.confused || m.flying)
		m.AddGameLog("<font color=gray>You cannot Ki Punch in your current state.")
		return 0
	if(m.inspace || m.safezone || m.dead)
		m.AddGameLog("<font color=gray>You cannot Ki Punch here.")
		return 0
	if(T:cost && m.stamina < T:cost)
		m.AddGameLog("<font color=gray>You don't have enough stamina.", "gray")
		return 0
	return 1
/mob/Player/proc/Perform_CloseRangeKiPunch(mob/target as mob, obj/Technique/T as obj)
	set waitfor = 0
	attacking = 1
	flick("Attack", src)
	var/damage = calculate_damage(round(T.updateLevel * 1.5) + strength, target.defense)
	damage(src, target, damage)
	sleep(T.attackSpeed)
	if(istype(src, /mob/Player))
		attacking = 0
/mob/Player/proc/Perform_LongRangeKiPunch(obj/Technique/T as obj)
	set waitfor = 0
	flick("Shoot 1", src)
	var/obj/beams/projectile = get_beam(/obj/beams/Ki_Punch)
	projectile.owner = src
	projectile.dir = dir
	projectile.speed = 8
	projectile.power = round(T.updateLevel * 65)
	projectile.statspower = strength
	projectile.length = T.Length
	projectile.loc = get_step(src, dir)
	walk(projectile, dir, 1)
	sleep(T.attackSpeed)
	if(istype(src, /mob/Player))
		attacking = 0
/mob/Player/proc/CanUseKiBlast(T as obj)
	var/mob/Player/m = src
	if(!T)
		m.AddGameLog("You haven't learned Ki Blast yet.", "red")
		return 0
	if(m.transforming || m.Afk || m.Frozen || m.dazed || m.resting || m.ringed || m.poweruping || m.meditating || m.confused || m.flying)
		m.AddGameLog("<font color=gray>You cannot Ki Blast in your current state.")
		return 0
	if(m.inspace || m.safezone || m.dead)
		m.AddGameLog("<font color=white>You cannot Ki Blast here.")
		return 0
	if(T:cost && m.ki < T:cost)
		m.AddGameLog("<font color=gray>You don't have enough ki.", "gray")
		return 0
	return 1
/mob/Player/proc/CanUseKiSword(T as obj)
	var/mob/Player/m = src
	if(!T)
		m.AddGameLog("You haven't learned Ki Sword yet.", "red")
		return 0
	if(m.transforming || m.Afk || m.Frozen || m.dazed || m.resting || m.ringed || m.poweruping || m.meditating || m.confused || m.flying)
		m.AddGameLog("<font color=gray>You cannot Ki Sword in your current state.")
		return 0
	if(m.inspace || m.safezone || m.dead)
		m.AddGameLog("<font color=gray>You cannot Ki Sword here.")
		return 0
	if(T:cost && m.ki < T:cost)
		m.AddGameLog("<font color=gray>You don't have enough ki.", "gray")
		return 0
	return 1
/mob/Player/proc/CanUsePunch(T as obj)
	var/mob/Player/m = src
	if(!T)
		m.AddGameLog("You haven't learned Punch yet.", "red")
		return 0
	if(m.transforming || m.Afk || m.Frozen || m.dazed || m.resting || m.ringed || m.poweruping || m.meditating || m.confused || m.flying)
		m.AddGameLog("<font color=gray>You cannot Punch in your current state.")
		return 0
	if(m.inspace || m.safezone || m.dead)
		m.AddGameLog("<font color=gray>You cannot Punch here.")
		return 0
	if(T:cost && m.stamina < T:cost)
		m.AddGameLog("<font color=gray>You don't have enough stamina.", "gray")
		return 0
	return 1
/mob/Player/proc/Perform_Punch_Attack(obj/Technique/T as obj)
	set waitfor = 0
	var/mob/target = locate() in get_step(src, dir)
	if(target)
		if(T.cost)
			energy -= T.cost
			UpdateHud()
		AddEnterCooldown(5)
		attacking = 1
		flick("Attack", src)
		var/power = round(strength * 1.5)
		var/damage = calculate_damage(power, target.defense)
		damage(src, target, damage)
		sleep(T.attackSpeed + 1)
		if(istype(src, /mob/Player))
			attacking = 0
/mob/Player/proc/CanUseThrow(T as obj)
	var/mob/Player/m = src
	if(!T)
		m.AddGameLog("You haven't learned Throw yet.", "red")
		return 0
	if(m.transforming || m.Afk || m.Frozen || m.dazed || m.resting || m.ringed || m.poweruping || m.meditating || m.confused || m.flying)
		m.AddGameLog("<font color=gray>You cannot Throw in your current state.")
		return 0
	if(m.inspace || m.safezone || m.dead)
		m.AddGameLog("<font color=gray>You cannot Throw here.")
		return 0
	if(T:cost && m.stamina < T:cost)
		m.AddGameLog("<font color=gray>You don't have enough stamina.", "gray")
		return 0
	return 1
/mob/Player/proc/Transforming()
	var/mob/Player/m = src
	if(m.transforming)
		return
	if(!transform_config[race])
		return
	if(m.race == "Bebi" && !m.swapped)
		return
	m.transforming = 1
	m.AddGameLog("You begin to transform")
	m.AddTransformationOverlays()
	m.Add_Aura("Enrage")
	m.Transforming_Loop()
/mob/Player/proc/AddTransformationOverlays()
	var/m = src
	if(!("Transform_Rocks.dmi" in m:overlays))
		m:overlays += 'Transform_Rocks.dmi'
/mob/Player/proc/Transforming_Loop()
	set waitfor = 0
	var/mob/Player/m = src
	while(m.energy < m.maxenergy && !m.dead && m.transforming)
		var/delay = rand(3, 4)
		sleep(delay)
		if(m.dead || !m.transforming)
			break
		m.energy += round(m.maxenergy / 15)
		m.UpdateHud()
		if(m.energy >= m.maxenergy)
			m.energy = m.maxenergy
			m.EndTransforming()
			return
/mob/Player/proc/EndTransforming()
	var/mob/Player/m = src
	m.transforming = 0
	m.Remove_Aura("Enrage")
	m.overlays -= 'Transform_Rocks.dmi'
	m.ApplyTransformChanges()
/mob/Player/proc/ApplyTransformChanges()
	var/mob/Player/m = src
	if(!transform_config[race])
		return
	var/level_data = transform_config[race][transformedlvl + 1]
	if(!level_data || maxenergy != level_data["required_energy"] || level < level_data["required_level"])
		return
	RemoveCurrentTransformation()
	if(m.race == "Bebi")
		if(m.transformedlvl == 3)
			m.overlays = null
	if(level_data["hair"])
		hair = level_data["hair"][hairstyle]
	if(hair)
		overlays += hair
	if(level_data["eyes"])
		eyes = level_data["eyes"]
	if(eyes)
		overlays += eyes
	if(level_data["tail"] && tailon)
		tail = level_data["tail"]
	if(tail && tailon)
		overlays += tail
	if(level_data["features"])
		features = level_data["features"]
	if(features)
		overlays += features
	if(level_data["electricity"])
		electricity = level_data["electricity"]
	if(electricity)
		overlays += electricity
	if(m.race == "Saiyan" || m.race == "Changling")
		if(level_data["icon"])
			icon = level_data["icon"][skin]
	else if(level_data["icon"])
		icon = level_data["icon"]
	if(level_data["maxplbonus"])
		maxpowerlevel += level_data["maxplbonus"]
	if(level_data["maxkibonus"])
		maxki += level_data["maxkibonus"]
	if(level_data["kibonus"])
		kipower += level_data["kibonus"]
	if(level_data["defbonus"])
		defense += level_data["defbonus"]
	if(level_data["maxmstaminabonus"])
		maxstamina += level_data["maxmstaminabonus"]
	if(level_data["strengthbonus"])
		strength += level_data["strengthbonus"]
	if(m.race == "Android")
		if(m.hair == 'Hair_A13_S.dmi')
			m.icon = 'Android_S13.dmi'
	m.AddChatMessage("<font color=yellow>Revert: +[level_data["maxplbonus"]]</font>")
	m.AddChatMessage("<font color=yellow>Revert pl: [maxpowerlevel]</font>")
	maxenergy = level_data["new_energy"]
	transformedlvl++
	if(m.auraon)
		m.Remove_Aura("Transform2")
		m.Add_Aura("Transform2")
	m.UpdateHud()
/mob/Player/proc/RemoveCurrentTransformation()
	if(hair)
		overlays -= hair
	if(eyes)
		overlays -= eyes
	if(tail && tailon)
		overlays -= tail
	if(electricity)
		overlays -= electricity
	if(features)
		overlays -= features
	if(race == "Saiyan")
		hair = null
	eyes = null
	tail = null
	electricity = null
	features = null
/mob/Player/proc/Revert_Back()
	var/mob/Player/m = src
	if(m.transformedlvl <= 0)
		m.AddGameLog("You are already in your base form.")
		return
	for(var/i = m.transformedlvl to 1 step -1)
		var/level_data = transform_config[m.race][i]
		if(!level_data)
			continue
		if(level_data["maxplbonus"])
			maxpowerlevel -= level_data["maxplbonus"]
		if(level_data["maxkibonus"])
			maxki -= level_data["maxkibonus"]
		if(level_data["kibonus"])
			kipower -= level_data["kibonus"]
		if(level_data["maxmstaminabonus"])
			maxstamina -= level_data["maxmstaminabonus"]
		if(level_data["strengthbonus"])
			strength -= level_data["strengthbonus"]
		if(level_data["defbonus"])
			defense -= level_data["defbonus"]
		m.AddChatMessage("<font color=yellow>Revert: -[level_data["maxplbonus"]]</font>")
		m.AddChatMessage("<font color=yellow>Revert pl: [maxpowerlevel]</font>")
	m.RemoveCurrentTransformation()
	m.Remove_Aura("Transform2")
	m.transformedlvl = 0
	m.maxenergy = 50
	m.energy = 0
	switch(m.race)
		if("Saiyan")
			if(m.hairstyle == "Goku")
				m.hair = 'Hair_Goku.dmi'
			else if(m.hairstyle == "Vegeta")
				m.hair = 'Hair_Vegeta.dmi'
			else if(m.hairstyle == "Brolly")
				m.hair = 'Hair_Brolly.dmi'
			if(m.hair)
				m.overlays += m.hair
			if(m.tailon)
				m.tail = 'Saiyan_Tail_Normal.dmi'
				m.overlays += m.tail
			m.icon = m.skin
		if("Earthling")
			if(m.hairstyle == "Krillin")
				m.hair = 'Hair_Krillin.dmi'
			else if(m.hairstyle == "Uub")
				m.hair = 'Hair_Uub.dmi'
			else if(m.hairstyle == "Yamcha")
				m.hair = 'Hair_Yamcha.dmi'
			else if(m.hairstyle == "Hercule")
				m.hair = 'Hair_Hercule.dmi'
			if(m.hair)
				m.overlays += m.hair
		if("Namek")
			m.icon = 'Namek_1.dmi'
		if("Kai")
			m.icon = 'Kai_1.dmi'
			if(m.hair)
				m.overlays += m.hair
		if("Bio Android")
			m.icon = 'Bio_Android_1.dmi'
			m.features = 'Bio_Android_Features_1.dmi'
			if(m.features)
				overlays += m.features
		if("Majin")
			m.icon = 'Buu_1.dmi'
		if("Android")
			if(m.hairstyle == "Android13")
				m.hair = 'Hair_A13.dmi'
			else if(m.hairstyle == "Android16")
				m.hair = 'Hair_A16.dmi'
			else if(m.hairstyle == "Android17")
				m.hair = 'Hair_A17.dmi'
			if(m.hair)
				m.overlays += m.hair
			if(m.hairstyle == "Android13")
				m.icon = m.skin
		if("Bebi")
			m.overlays = null
			m.hair = null
			m.swapped = null
			m.icon = m.skin
		if("Changling")
			m.icon = m.skin
	m.UpdateHud()
	m.AddGameLog("You have reverted to your base form.")
/mob/Player/proc/CanUseWolfFangFist(T as obj)
	var/mob/Player/m = src
	if(!T)
		m.AddGameLog("You haven't learned Wolf Fang Fist yet.", "red")
		return 0
	if(m.transforming || m.Afk || m.Frozen || m.dazed || m.resting || m.ringed || m.poweruping || m.meditating || m.confused || m.flying)
		m.AddGameLog("<font color=gray>You cannot Wolf Fang Fist in your current state.")
		return 0
	if(m.inspace || m.safezone || m.dead)
		m.AddGameLog("<font color=gray>You cannot Wolf Fang Fist here.")
		return 0
	if(T:cost && m.stamina < T:cost)
		m.AddGameLog("<font color=gray>You don't have enough stamina.", "gray")
		return 0
	return 1
/mob/Player/proc/Dropzenni()
	set hidden = 1
	var/visible
	visible = winget(src, "dropzenni", "is-visible")
	if(visible == "true")
		winshow(src, "dropzenni", 0)
	else
		CenterWindow("dropzenni", 300, 300)
		DropzenniRefresh()
/mob/Player/verb/AdminPannel()
	set hidden = 1
	var/visible
	var/mob/Player/m = usr
	if(!m.admin)
		return
	visible = winget(m, "adminPannel", "is-visible")
	if(visible == "true")
		winshow(m, "adminPannel", 0)
	else
		winshow(m, "adminPannel", 1)
		m.RefreshAdminPannel()
/mob/Player/verb/AdminAction(cmd as text)
	set hidden = 1
	set instant = 1
	var/mob/Game_Helper/m = usr
	var/mob/Owner/o = usr
	switch(cmd)
		if("Watch")
			m.Watch()
		if("Teleport")
			o.Teleport()
		if("TeleportToDragonball")
			o.TeleportToDragonball()
		if("Summon")
			o.Summon()
		if("Mute")
			m.Mute()
		if("UnMute")
			m.UnMute()
		if("ViewMutes")
			m.ViewMutes()
		if("Jail")
			m.Jail()
		if("UnJail")
			m.UnJail()
		if("Announce")
			m.Announce()
		if("Reboot")
			m.Reboot()
		if("CheckIP")
			o.CheckIP()
		if("Make_Admin")
			o.Make_Admin()
		if("Strip_Admin")
			o.Strip_Admin()
		if("View_Reports")
			m.View_Reports()
		if("Warn_Player")
			m.Warn_Player()
		if("Icon_Options")
			o.Icon_Options()
		if("Edit")
			o.Edit()
/mob/Player/verb/SendModChat(msg as text)
	set hidden = 1
	if(!msg || !length(msg))
		return
	msg = html_decode(msg)
	var/time = "<font color=silver>([Clock()])"
	var/formatted = "[time]<b style='color:#F9D342;'> [key]:</b> [msg]"
	modchat_messages += formatted
	if(length(modchat_messages) > 100)
		modchat_messages = modchat_messages.Copy(length(modchat_messages) - 80 + 1)
	for(var/mob/Player/c in logged_in_players)
		if(c.admin)
			c << output(list2params(list("<span>" + jointext(modchat_messages, "<br>") + "</span>")), "adminPannel.adminBrowser:handleNewMessage")
	return
/mob/Player/verb/FileReport()
	set hidden = 1
	var/visible
	var/m = usr
	visible = winget(m, "reportWindow", "is-visible")
	if(visible == "true")
		winshow(m, "reportWindow", 0)
	else
		CenterWindow("reportWindow", 350, 420)
		var/html = "\n\t\t<html>\n\t\t<head>\n\t\t\t<meta charset='UTF-8'>\n\t\t\t<style>\n\t\t\t\tbody {\n\t\t\t\t\tfont-family: 'Orbitron', sans-serif;\n\t\t\t\t\tbackground: linear-gradient(to bottom, #0c0f17, #121b29);\n\t\t\t\t\tcolor: #e5e5e5;\n\t\t\t\t\tpadding: 10px;\n\t\t\t\t}\n\t\t\t\tinput, select, textarea, button {\n\t\t\t\t\tfont-family: 'Orbitron', sans-serif;\n\t\t\t\t\tbackground: #1a1f2b;\n\t\t\t\t\tcolor: #e0e0e0;\n\t\t\t\t\tborder: 1px solid #00eaff;\n\t\t\t\t\tborder-radius: 6px;\n\t\t\t\t\tpadding: 6px;\n\t\t\t\t\twidth: 100%;\n\t\t\t\t\tbox-sizing: border-box;\n\t\t\t\t\tmargin-bottom: 10px;\n\t\t\t\t}\n\t\t\t\tbutton {\n\t\t\t\t\tcursor: pointer;\n\t\t\t\t\tbackground-color: #0f293d;\n\t\t\t\t\tbox-shadow: 0 0 4px #00eaff88;\n\t\t\t\t}\n\t\t\t\tbutton:hover {\n\t\t\t\t\tbackground-color: #00eaff22;\n\t\t\t\t}\n\t\t\t\tlabel {\n\t\t\t\t\tdisplay: block;\n\t\t\t\t\tmargin-bottom: 4px;\n\t\t\t\t}\n\t\t\t\t#error {\n\t\t\t\t\tcolor: #ff5555;\n\t\t\t\t\tfont-weight: bold;\n\t\t\t\t\ttext-shadow: 0 0 3px #ff000044;\n\t\t\t\t\tmargin-top: -6px;\n\t\t\t\t\tmargin-bottom: 10px;\n\t\t\t\t}\n\t\t\t</style>\n\t\t</head>\n\t\t<body>\n\t\t\t<label>Category:</label>\n\t\t\t<select id='report_category'>\n\t\t\t\t<option value='Bug'>🐞 Bug</option>\n\t\t\t\t<option value='Map Error'>🗺️ Map Error</option>\n\t\t\t\t<option value='Grammar Mistake'>📘 Grammar Mistake</option>\n\t\t\t\t<option value='Admin Abuse'>👮 Admin Abuse</option>\n\t\t\t\t<option value='Player Abuse'>👤 Player Abuse</option>\n\t\t\t\t<option value='Other'>❓ Other</option>\n\t\t\t</select>\n\n\t\t\t<label>Report Name:</label>\n\t\t\t<input type='text' id='report_name' maxlength='50' placeholder='Short title...'>\n\n\t\t\t<label>Description:</label>\n\t\t\t<textarea id='report_desc' rows='6' placeholder='Describe your issue...'></textarea>\n\n\t\t\t<div id='error'></div>\n\n\t\t\t<button onclick='submitReport()'>📤 Submit Report</button>\n\n\t\t\t<script>\n\t\t\t\tfunction submitReport() {\n\t\t\t\t\tvar category = document.getElementById('report_category').value.trim();\n\t\t\t\t\tvar name = document.getElementById('report_name').value.trim();\n\t\t\t\t\tvar desc = document.getElementById('report_desc').value.trim();\n\t\t\t\t\tvar errorDiv = document.getElementById('error');\n\t\t\t\t\terrorDiv.innerText = '';\n\n\t\t\t\t\tif (!name || !desc) {\n\t\t\t\t\t\terrorDiv.innerText = '⚠️ All fields are required.';\n\t\t\t\t\t\treturn;\n\t\t\t\t\t}\n\t\t\t\t\tif (name.length > 50) {\n\t\t\t\t\t\terrorDiv.innerText = '⚠️ Name must be under 50 characters.';\n\t\t\t\t\t\treturn;\n\t\t\t\t\t}\n\n\t\t\t\t\t// Escape \" in text to avoid breaking the verb\n\t\t\t\t\tname = name.replace(/\"/g, \"'\");\n\t\t\t\t\tdesc = desc.replace(/\"/g, \"'\");\n\n\t\t\t\t\t// Pošlji\n\t\t\t\t\twindow.location.href = `byond://winset?id=;command=SubmitReport \"${category}\" \"${name}\" \"${desc}\"`;\n\n\t\t\t\t}\n\t\t\t</script>\n\t\t</body>\n\t\t</html>\n\t\t"
		src << browse(html, "window=reportBrowser;size=350x420;pos=default;titlebar=1;can_resize=false;statusbar=0;can_minimize=0")
/mob/Player/verb/SubmitReport(category as text, name as text, desc as text)
	set hidden = 1
	var/mob/Player/P = usr
	if(!name || !desc)
		return
	if(length(name) > 50)
		return
	reports += "[Clock()] - <b>[category]</b> [P.client.address] - [P] ([P.key])<br><b><u>[html_encode(name)]</u></b><br>[html_encode(desc)]<br>---"
	P.AddGameLog("<font color=lime>Your report has been sent, thank you.")
	winshow(P, "reportWindow", 0)
	Admin_Alert("<font color=red>Admin Alert: <font color=#0F79D0>[P] ([P.key]) - {[P.client.address || "Unknown"]} has filled out a report")
	return
/mob/Player/verb/PlayGame(num as text)
	set hidden = 1
	var/mob/Player/m = usr
	var/amount = text2num(num)
	if(!amount || amount < 10 || amount > 300 || amount > m.coins)
		show_slot_browser(m, "⚠️ Invalid input. Try again!", "", 0)
		return
	m << browse(null, "window=slotmachine")
	var/obj/Casino_Items/Slot_Machine/M = locate() in oview(m, 1)
	if(istype(M, /obj/Casino_Items/Slot_Machine))
		M.Start_Spin(m, amount, m.lucky_number)
	return
/mob/Player/verb/PlayAgain()
	set hidden = 1
	var/m = usr
	show_slot_browser(m, "", "", 0)
/mob/Player/verb/ToggleChat()
	var/visible
	var/m = usr
	visible = winget(m, "chatChild", "is-visible")
	winshow(m, "MainWindow.chatChild", 0)
	if(visible == "true")
		winshow(m, "MainWindow.chatChild", 0)
		winset(m, "MainWindow.map", "focus=true")
	else winshow(src, "MainWindow.chatChild", 1)
/mob/Player/verb/ChatSystem(cmd as text, msg as text, command as text)
	set hidden = 1
	var/mob/Player/P = usr
	if(msg)
		msg = trimtext(msg)
	if(msg && findtext(msg, "!admin") != 0)
		P.cur_chat_mode = cmd
		P.Filter_Text(msg, cmd)
		var/encoded_message = "**Admin assistance request:** [P.myName]"
		world.Export("http://mheratrudi.si/test/discord.php?message=[url_encode(encoded_message)]")
		return
	if(msg && findtext(msg, "!Guide") != 0)
		var/formatted_msg = "<span style='color:#cccccc; font-family:Poppins, Arial, sans-serif; font-size:13px;'>📘 <b style='color:#ffd700;'>Need help?</b> You can open the <span style='color:#90ee90;'>guide</span> <a href='byond://?command=BrowseGuide' style='color:#00f7ff; font-weight:bold; text-decoration:none; transition:color 0.2s;' onmouseover='this.style.color=\"#29e6ff\"' onmouseout='this.style.color=\"#00f7ff\"'>👉 here</a></span>"
		for(var/mob/Player/M in logged_in_players)
			M.AddChatMessage(formatted_msg)
		return
	if(P.admin && msg && findtext(msg, "!CPU") != 0)
		MonitorCPU()
		return
	if(cmd == "World-Say" || cmd == "Local-Say")
		if(!msg || !length(msg))
			return
		if(copytext(msg, 1, 2) == "@")
			var/space_index = findtext(msg, " ")
			if(!space_index)
				P.AddGameLog("<font color=orange>Invalid PM format. Use: @name message</font color>")
				return
			var/target_name = copytext(msg, 2, space_index)
			var/pm_msg = copytext(msg, space_index + 1)
			if(!length(pm_msg))
				P.AddGameLog("<font color=orange>Private message can't be empty.</font color>")
				return
			var/mob/Player/M = null
			for(var/mob/Player/X in logged_in_players)
				if(lowertext(X.myName) == lowertext(target_name))
					M = X
					break
			if(!M)
				P.AddGameLog("<font color=orange>Player not found.</font color>")
				return
			if(!M.PM)
				P.AddGameLog("<font color=red>[M] has PMs off</font color>")
				return
			if(P.key in M.BlockList)
				P.AddGameLog("<font color=red>[M] has blocked you</font color>")
				return
			if(M.key in P.BlockList)
				P.AddGameLog("<font color=red>You have blocked [M]</font color>")
				return
			var/msg_to = "<font color=blue><--(<a href='javascript:setPMTarget(\"[M.myName]\")'>PM</a>) To [M.myName]:</font> [pm_msg]"
			var/msg_from = "<font color=red>-->(<a href='javascript:setPMTarget(\"[P.myName]\")'>PM</a>) From [P.myName]:</font> [pm_msg]"
			P.AddChatMessage(msg_to)
			M.AddChatMessage(msg_from)
			return
		P.cur_chat_mode = cmd
		P.Filter_Text(msg, cmd)
		return
	if(cmd == "SetChatLogView")
		P.view_game_log = text2num(command)
		P.RefreshChatWindow()
		return
	if(cmd == "ButtonAction")
		var/btn = command
		var/mob/Player/Guild/g = P
		switch(btn)
			if("Who")
				P.Who()
			if("Save")
				P.Save()
			if("Drop")
				P.Dropzenni()
			if("Report")
				P.FileReport()
			if("GuildPanel")
				g.Guild_Panel()
			if("Afk")
				P.AFK()
		return
/mob/Player/verb/Rules()
	set hidden = 1
	CenterWindow("Browser", 550, 550)
	usr << browse('Rules.html')
/mob/Player/verb/Updates()
	set hidden = 1
	CenterWindow("Browser", 550, 550)
	usr << browse('Updates.html')
/mob/Player/verb/Home()
	set hidden = 1
	CenterWindow("Browser", 550, 550)
	usr << browse('About.html')
/mob/Player/verb/Guide()
	set hidden = 1
	CenterWindow("Browser", 550, 550)
	usr << browse('Guide.html')
/mob/Player/verb/ExpWish()
	HandleWish("Exp")
/mob/Player/verb/ZenniWish()
	HandleWish("Zenni")
/mob/Player/verb/CoinsWish()
	HandleWish("Coins")
/mob/Player/verb/GuildSubmit(name as text, tag as text)
	set hidden = 1
	name = trimtext(name)
	tag = trimtext(tag)
	AddChatMessage("✅  [name] [tag]")
	if(AlreadyExists(name, tag))
		src << output(list2params(list("❌ Guild name or Tag in use.")), "guildCreation.gCreationBrowser:showError")
		return
	if(length(name) < 3)
		src << output(list2params(list("Guild name must be longer (min 3)")), "guildCreation.gCreationBrowser:showError")
		return
	CreateGuildFinal(src, name, tag)
/mob/Player/verb/Cancel()
	set hidden = 1
	var/mob/Player/m = src
	winshow(m, "guildCreation", 0)
	m.AddGameLog("<font color=orange>Guild creation cancelled.")
/mob/Player/verb/GuildChat(msg as text)
	set hidden = 1
	var/mob/Player/m = usr
	if(!msg || !length(msg))
		return
	msg = html_decode(msg)
	var/formatted = "<font color=#66CD00>([Clock()]) <b>[m.name]:</b> </font>[msg]"
	for(var/obj/Items/Guild_Objects/Guild_Approved/G in guild_objects)
		if(G.name == m.guildname)
			G.guild_chat += formatted
			if(length(G.guild_chat) > 100)
				G.guild_chat = G.guild_chat.Copy(length(G.guild_chat) - 80 + 1)
			for(var/mob/Player/P in world)
				if(P.guildname == m.guildname)
					P << output(list2params(list("<span>" + jointext(G.guild_chat, "<br>") + "</span>")), "guildWindow.guildBrowser:updateGuildChat")
			break
/mob/Player/verb/Test()
	var/mob/Player/GuildAdmin/c = usr
	c.Guild_Recruit()
/mob/Player/verb/captureguild(code as text)
	set hidden = 1
	var/input_code = text2num(code)
	var/obj/GuildBase/base = locate() in view(1, src)
	if(!input_code || !base || input_code != base.code_challenge)
		return
	winshow(src, "MainWindow.terminalChild", 0)
	base.StartCapturing(src)
/mob/Player/verb/ACTS(action as text)
	set hidden = 1
	var/mob/Player/m = usr
	switch(action)
		if("AC")
			if(m.Frozen)
				return
			m.CloseTechTreeHUD()
			m.ToggleCharacterSheetWindowHUD()
			winshow(m, "techupdate", 0)
			var/visibleb = winget(m, "bagChild", "is-visible")
			if(visibleb == "true")
				winshow(m, "bagChild", 0)
			var/visible = winget(m, "questBookChild", "is-visible")
			if(visible == "true")
				winshow(m, "questBookChild", 0)
			winset(m, "MainWindow.map", "focus=true")
		if("TS")
			if(m.Frozen)
				return
			m.HideCharacterSheetWindowHUD()
			m.ToggleTechTreeHUD()
			winshow(m, "techupdate", 0)
			var/visibleb = winget(m, "bagChild", "is-visible")
			if(visibleb == "true")
				winshow(m, "bagChild", 0)
			var/visible = winget(m, "questBookChild", "is-visible")
			if(visible == "true")
				winshow(m, "questBookChild", 0)
			winset(m, "MainWindow.map", "focus=true")
/mob/Player/verb/MenuOpen(option as text)
	set hidden = 1
	set waitfor = 0
	var/mob/Player/m = usr
	switch(option)
		if("_compass")
			if(m.Frozen)
				return
			var/visible = winget(m, "compass", "is-visible")
			if(visible == "true")
				winshow(m, "compass", 0)
				winset(m, "MainWindow.map", "focus=true")
			else
				winshow(m, "compass", 1)
				m.ShowQuestCompassBrowser()
				winset(m, "MainWindow.map", "focus=true")
		if("_saga")
			if(m.Frozen)
				return
			var/visible = winget(m, "sagaWindow", "is-visible")
			if(visible == "true")
				winshow(m, "sagaWindow", 0)
				m.UpdateSagaBrowser()
				winset(m, "MainWindow.map", "focus=true")
			else
				m.CenterWindow("sagaWindow", 350, 260)
				m.UpdateSagaBrowser()
		if("_bag")
			if(m.Frozen)
				return
			if(m.CharacterSheet_is_open)
				m.HideCharacterSheetWindowHUD()
				m.CharacterSheet_is_open = 0
			var/visible = winget(m, "bagChild", "is-visible")
			var/visibleq = winget(m, "questBookChild", "is-visible")
			winshow(m, "techupdate", 0)
			m.CloseTechTreeHUD()
			if(visibleq == "true")
				winshow(m, "questBookChild", 0)
			if(visible == "true")
				winshow(m, "bagChild", 0)
				m.UpdateBag()
				winset(m, "MainWindow.map", "focus=true")
			else
				winshow(m, "bagChild", 1)
				m.UpdateBag()
		if("_quest")
			if(m.Frozen)
				return
			var/visibleb = winget(m, "bagChild", "is-visible")
			if(visibleb == "true")
				winshow(m, "bagChild", 0)
			var/visiblet = winget(m, "techTree", "is-visible")
			if(visiblet == "true")
				winshow(m, "questBookChild", 0)
			winshow(m, "techupdate", 0)
			if(m.CharacterSheet_is_open)
				m.HideCharacterSheetWindowHUD()
				m.CharacterSheet_is_open = 0
			var/visible = winget(m, "questBookChild", "is-visible")
			if(visible == "true")
				winshow(m, "questBookChild", 0)
				winset(m, "MainWindow.map", "focus=true")
			else
				winshow(m, "questBookChild", 1)
				m.UpdateQuestBrowser()
		if("_settings")
			var/visibleb = winget(m, "macrosWindow", "is-visible")
			if(visibleb == "true")
				winshow(m, "macrosWindow", 0)
			else
				m.UpdateKeybindsBrowser()
				m.CenterWindow("macrosWindow", 573, 449)
/mob/Player/verb/HealMe()
	var/mob/Player/m = usr
	m.powerlevel = m.maxpowerlevel
	m.ki = m.maxki
	m.stamina = m.maxstamina
	m.UpdateHud()
/mob/Player/verb/LevelUp()
	var/mob/Player/m = usr
	m.exp = m.maxexp + 1
	Level_Up()
	var/monster_exp = round(50 + level ** 2 * 1.3)
	var/monsters_needed = round(m.maxexp / monster_exp)
	m.AddGameLog("====== Level Info ======")
	m.AddGameLog("Player max EXP needed: [m.maxexp]")
	m.AddGameLog("Monster EXP at same level: [monster_exp]")
	m.AddGameLog("Monsters needed to level up: [monsters_needed]")
	m.AddGameLog("=========================")
/mob/Player/verb/default_setting()
	set hidden = 1
	loadDefault()
	UpdateKeybindsBrowser()
/mob/Player/verb/add_binding(category as text, command as text)
	set hidden = 1
	if(category && command)
		var/is_new_category = !(category in categories)
		if(!categories[category])
			categories[category] = list()
		if(!(command in categories[category]))
			categories[category][command] = ""
		AddBinding(category, command, is_new_category)
/mob/Player/verb/change_binding(category as text, command as text, key as text)
	set hidden = 1
	if(category && command && key && (category in categories) && (command in categories[category]))
		for(var/cat in categories)
			var/commands = categories[cat]
			for(var/cmd in commands)
				if(commands[cmd] == key && !(cat == category && cmd == command))
					categories[cat][cmd] = ""
					var/params2 = list2params(list(cmd, ""))
					src << output("[params2]", "macrosWindow.macrobrowser:updateSingleKey")
		categories[category][command] = key
		var/params = list2params(list(command, key))
		src << output("[params]", "macrosWindow.macrobrowser:updateSingleKey")
/mob/Player/verb/delete_category(category as text)
	set hidden = 1
	if(category && (category in categories))
		var/commands = categories[category]
		categories -= category
		var/params = list2params(list(category))
		src << output("[params]", "macrosWindow.macrobrowser:removeCategory")
		for(var/command in commands)
			var/params2 = list2params(list(command))
			src << output("[params2]", "macrosWindow.macrobrowser:addCommandOption")
/mob/Player/verb/delete_command(category as text, command as text)
	set hidden = 1
	if(category && command && (category in categories) && (command in categories[category]))
		categories[category] -= command
		if(!categories[category].len)
			categories -= category
			AddChatMessage("mogo bi zbrisat")
			src << output("[category]", "macrosWindow.macrobrowser:removeCategory")
		var/params = list2params(list(category, command))
		var/params2 = list2params(list(command))
		src << output("[params]", "macrosWindow.macrobrowser:removeCommandRow")
		src << output("[params2]", "macrosWindow.macrobrowser:addCommandOption")
/mob/Player/verb/North(key as text)
	set hidden = 1
	set instant = 1
	client.PushKey("North", key)
/mob/Player/verb/South(key as text)
	set hidden = 1
	set instant = 1
	client.PushKey("South", key)
/mob/Player/verb/East(key as text)
	set hidden = 1
	set instant = 1
	client.PushKey("East", key)
/mob/Player/verb/West(key as text)
	set hidden = 1
	set instant = 1
	client.PushKey("West", key)
/mob/Player/verb/ButtonsControl(cmd as text, stat as text)
	set hidden = 1
	var/mob/Player/P = usr
	if(cmd == "AddButtonClick")
		switch(stat)
			if("kipower")
				P.AddButtonClick("kipower", 1, 1, "", 0)
			if("strength")
				P.AddButtonClick("strength", 1, 1, "", 0)
			if("defense")
				P.AddButtonClick("defense", 1, 1, "", 0)
			if("critical")
				P.AddButtonClick("critical", 2, 0.5, " %", 15)
			if("dodge")
				P.AddButtonClick("dodge", 2, 0.5, " %", 15)
		return
	if(cmd == "RemoveButtonClick")
		switch(stat)
			if("kipower")
				P.RemoveButtonClick("kipower", 1, 1, "", 5)
			if("strength")
				P.RemoveButtonClick("strength", 1, 1, "", 5)
			if("defense")
				P.RemoveButtonClick("defense", 1, 1, "", 5)
			if("critical")
				P.RemoveButtonClick("critical", 2, 0.5, " %", 0)
			if("dodge")
				P.RemoveButtonClick("dodge", 2, 0.5, " %", 0)
		return
/mob/Player/verb/ShowQuestDirection()
	var/name
	var/loc
	var/info = GetQuestItemFromMap()
	if(!info)
		src << output("📍 No active quest with a known location.", "questFinder.questFinderB:updateDirection")
		return
	name = info["name"]
	loc = info["loc"]
	if(z != loc:z || planet != planet)
		last_quest_direction = null
		src << output("🌍 You are on the wrong planet.", "questFinder.questFinderB:updateDirection")
		return
	var/direction = get_direction_to_coords(src, loc)
	if(last_quest_direction == direction)
		return
	src << output("<b>[name]</b>", "questFinder.questFinderB:updateDirection")
	src << output(list2params(list(direction)), "questFinder.questFinderB:updateCompass")
/mob/Player/verb/Talk()
	set hidden = 1
	var/mob/Player/m = usr
	for(var/obj/O in oview(1, m))
		if(istype(O, /obj/QuestItem))
			return HandleNPC(O)
		if(istype(O, /obj/Npcs))
			var/obj/Npcs/N = O
			if(!N.interaction_range)
				return HandleNPC(N)
		if(istype(O, /obj/SpaceShips))
			m.UpdateSpaceshipWindow(O)
			winshow(m, "MainWindow.shopChild", 1)
			m.Frozen = 1
			return
	for(var/obj/O in oview(2, m))
		if(get_dist(m, O) > 2)
			continue
		if(istype(O, /obj/Npcs))
			var/obj/Npcs/N = O
			if(N.interaction_range)
				return HandleNPC(N)
		if(istype(O, /obj/ClothesShop/Guild_Shopkeeper))
			m.UpdateGuildWindow(O)
			winshow(m, "MainWindow.shopChild", 1)
			m.Frozen = 1
			return
		if(istype(O, /obj/ClothesShop/Junk))
			m.UpdateJunkWindow(O)
			winshow(m, "MainWindow.shopChild", 1)
			m.Frozen = 1
			return
		if(istype(O, /obj/ClothesShop))
			m.UpdateShopWindow(O)
			winshow(m, "MainWindow.shopChild", 1)
			m.Frozen = 1
			return
		if(istype(O, /obj/NPC/Banker))
			m.UpdateBankWindow(O)
			winshow(m, "MainWindow.shopChild", 1)
			m.Frozen = 1
			return
/mob/Player/verb/SaveBagTab(tab as text)
	set category = "Inventory"
	set hidden = 1
	lastBagTab = tab
/mob/Player/verb/UpdateBag()
	set category = "Inventory"
	set hidden = 1
	var/mob/Player/m = usr
	m.UpdateBagNew()
/mob/Player/verb/UpdateBankWindow(b as obj)
	set hidden = 1
	var/html
	var/m = usr
	html = "\n<html>\n<head>\n    <link href=\"https://cdn.jsdelivr.net/npm/bootstrap-icons/font/bootstrap-icons.css\" rel=\"stylesheet\">\n    <style>\n\t\tbody {\n\t\t    font-family: 'Segoe UI', sans-serif;\n\t\t    background: linear-gradient(to bottom, #1a2529, #0f171a);\n\t\t    color: #e0e0e0;\n\t\t    margin: 0;\n\t\t    padding: 12px;\n\t\t    font-size: 14px;\n\t\t    min-width: 360px; /* Changed to min-width for flexibility */\n\t\t    min-height: 296px; /* Changed to min-height for flexibility */\n\t\t    overflow: hidden;\n\t\t    display: flex;\n\t\t    flex-direction: column;\n\t\t    align-items: center;\n\t\t    justify-content: center; /* Added to vertically center content */\n\t\t}\n        h1 {\n            text-align: center;\n            color: #f9d342;\n            font-size: 20px; /* Increased from 18px */\n            margin-bottom: 12px; /* Increased from 10px */\n            text-shadow: 0 0 5px #f9d34280;\n            border-bottom: 1px solid #3a4a4c;\n            padding-bottom: 6px; /* Increased from 5px */\n        }\n        #bankedzenni {\n            text-align: center;\n            font-size: 14px; /* Increased from 13px */\n            margin-bottom: 12px; /* Increased from 10px */\n            color: #00e676;\n            font-weight: 500;\n        }\n\n\t\t.grid-container {\n\t\t    display: flex;\n\t\t    flex-direction: column;\n\t\t    gap: 10px;\n\t\t    width: 100%;\n\t\t    max-width: 320px; /* Increased from 200px to better fill space */\n\t\t    margin: 0 auto;\n\t\t}\n        .item {\n            display: flex;\n            align-items: center;\n            background: #223033;\n            border: 1px solid #3a4a4c;\n            border-radius: 6px; /* Increased from 5px */\n            padding: 8px; /* Increased from 6px */\n            cursor: pointer;\n            transition: background 0.2s ease, transform 0.1s ease;\n        }\n        .item:hover {\n            background: #2a3c3f;\n            transform: translateY(-1px);\n        }\n        .item-icon {\n            font-size: 24px; /* Size for Bootstrap Icons */\n            color: #f9d342;\n            margin-right: 14px; /* Increased from 12px */\n            border: 1px solid #f9d342;\n            border-radius: 5px; /* Increased from 4px */\n            padding: 4px;\n            width: 32px; /* Increased from 28px */\n            height: 32px; /* Increased from 28px */\n            display: flex;\n            align-items: center;\n            justify-content: center;\n        }\n        .item-name {\n            font-weight: bold;\n            color: #f1c40f;\n            font-size: 14px; /* Increased from 13px */\n            margin-bottom: 3px; /* Increased from 2px */\n        }\n        .item-suffix {\n            font-size: 12px; /* Increased from 11px */\n            color: #b0b8bc;\n        }\n        #popup {\n            display: none;\n            position: fixed;\n            top: 50%;\n            left: 50%;\n            transform: translate(-50%, -50%);\n            background: #1a2529;\n            border: 2px solid #f9d342;\n            border-radius: 12px; /* Increased from 10px */\n            padding: 18px; /* Increased from 15px */\n            width: 280px; /* Increased from 250px */\n            box-shadow: 0 0 25px #f9d34233;\n            z-index: 9999;\n        }\n        #popup h2 {\n            color: #f1c40f;\n            font-size: 18px; /* Increased from 16px */\n            margin-bottom: 12px; /* Increased from 10px */\n            text-align: center;\n        }\n        #popup input {\n            width: 100%;\n            padding: 8px; /* Increased from 6px */\n            margin-bottom: 12px; /* Increased from 10px */\n            border-radius: 6px; /* Increased from 5px */\n            border: 1px solid #4a4a4a;\n            background: #2a2a2a;\n            color: #fff;\n            text-align: center;\n            font-size: 14px; /* Increased from default */\n        }\n        #popup button {\n            padding: 8px 12px; /* Increased from 6px 10px */\n            margin: 0 6px; /* Increased from 5px */\n            border-radius: 6px; /* Increased from 5px */\n            border: none;\n            font-weight: bold;\n            cursor: pointer;\n            font-size: 13px; /* Increased from default */\n            transition: background 0.2s ease;\n        }\n        .confirm {\n            background: #32cd32;\n            color: #111;\n        }\n        .confirm:hover {\n            background: #28a428;\n        }\n        .cancel {\n            background: #f95f62;\n            color: #fff;\n        }\n        .cancel:hover {\n            background: #d94a4d;\n        }\n        #bank_message {\n            text-align: center;\n            color: #f1c40f;\n            font-size: 13px; /* Increased from 12px */\n            margin-top: 12px; /* Increased from 10px */\n            height: 16px; /* Increased from 14px */\n            transition: opacity 0.3s ease;\n        }\n    </style>\n</head>\n<body>\n    <h1>Bank Menu</h1>\n    <div id='bank_message'></div>\n    <div id=\"bankedzenni\">Your Banked Zenni: <b id=\"zenni_amount\">[bankedzenni]</b></div>\n\n    <div class='grid-container'>\n        <div class='item' onclick=\"openPopup('deposit')\">\n            <i class=\"bi bi-arrow-down-circle item-icon\"></i>\n            <div><div class='item-name'>Deposit Zenni</div><div class='item-suffix'>Deposit your Zenni to the bank</div></div>\n        </div>\n        <div class='item' onclick=\"openPopup('withdraw')\">\n            <i class=\"bi bi-arrow-up-circle item-icon\"></i>\n            <div><div class='item-name'>Withdraw Zenni</div><div class='item-suffix'>Withdraw your Zenni from the bank</div></div>\n        </div>\n    </div>\n    <div id=\"popup\">\n        <h2 id=\"popupTitle\">Deposit</h2>\n        <input type=\"number\" id=\"popupAmount\" min=\"1\" step=\"1\" placeholder=\"Enter amount...\">\n        <div style=\"text-align:center;\">\n            <button class=\"confirm\" onclick=\"submitPopup()\">Confirm</button>\n            <button class=\"cancel\" onclick=\"closePopup()\">Cancel</button>\n        </div>\n    </div>\n\n<script>\n    let currentAction = \"deposit\";\n    function openPopup(action) {\n        currentAction = action;\n        document.getElementById(\"popupTitle\").innerText = action === \"deposit\" ? \"Deposit Zenni\" : \"Withdraw Zenni\";\n        document.getElementById(\"popupAmount\").value = \"\";\n        document.getElementById(\"popup\").style.display = \"block\";\n    }\n    function closePopup() {\n        document.getElementById(\"popup\").style.display = \"none\";\n    }\n    function submitPopup() {\n        let val = parseInt(document.getElementById(\"popupAmount\").value);\n        if (!val || val < 1) return;\n        window.location.href = 'byond://winset?id=;command=BankCommand \"' + currentAction + ' ' + val + '\"';\n        closePopup();\n    }\n    function updateBankedZenni(amount) {\n        document.getElementById(\"zenni_amount\").innerText = amount;\n    }\n    function showBankMessage(msg) {\n        const el = document.getElementById(\"bank_message\");\n        el.innerHTML = msg;\n        el.style.opacity = 1;\n        setTimeout(() => el.style.opacity = 0, 3000);\n    }\n</script>\n</body>\n</html>\n\t\t\t"
	m << browse(html, "window=ShopWindow.items")
/mob/Player/verb/BankCommand(msg as text)
	set hidden = 1
	var/mob/Player/m = usr
	var/parts = splittext(msg, " ")
	if(length(parts) != 2)
		return
	var/action = lowertext(parts[1])
	var/amount = text2num(parts[2])
	if(!amount || amount <= 0)
		return
	if(action == "deposit")
		if(amount > m.zenni)
			m << output(list2params(list("❌ Not enough Zenni.")), "ShopWindow.items:showBankMessage")
			return
		m.zenni -= amount
		m.bankedzenni += amount
		m << output(list2params(list("✅ Deposited [cn(amount)] Zenni.")), "ShopWindow.items:showBankMessage")
		m << output(list2params(list(m.bankedzenni)), "ShopWindow.items:updateBankedZenni")
	else if(action == "withdraw")
		if(amount > m.bankedzenni)
			m << output(list2params(list("❌ Not enough Banked Zenni.")), "ShopWindow.items:showBankMessage")
			return
		m.zenni += amount
		m.bankedzenni -= amount
		m << output(list2params(list("✅ Withdrew [cn(amount)] Zenni.")), "ShopWindow.items:showBankMessage")
		m << output(list2params(list(m.bankedzenni)), "ShopWindow.items:updateBankedZenni")
/mob/Player/verb/UpdateCasinoWindow(b as obj)
	set hidden = 1
	var/html
	var/m = usr
	html = "\n                <html>\n                <head>\n                <style>\n                    body { font-family: Arial, sans-serif; background-color: #162625; color: #e0e0e0; }\n                    h1 { text-align: center; color: #F9D342; font-size: 22px; font-weight: bold; padding: 10px 0; border-bottom: 2px solid #264643; }\n                    .grid-container { display: block; padding: 10px; }\n                    .item {\n                        background-color: #2C3E50;\n                        padding: 10px;\n                        border-radius: 8px;\n                        box-shadow: 0 2px 8px rgba(0,0,0,0.3);\n                        margin-bottom: 10px;\n                        overflow: hidden;\n                    }\n                    .item img.item-icon {\n                        width: 50px;\n                        height: 50px;\n                        border: 2px solid #F9D342;\n                        border-radius: 4px;\n                        float: left;\n                        margin-right: 15px;\n                    }\n                    .item-details {\n                        overflow: hidden;\n                    }\n                    .item-name {\n                        font-size: 14px;\n                        font-weight: bold;\n                        color: #F1C40F;\n                        margin-bottom: 5px;\n                    }\n                    .item-suffix {\n                        font-size: 12px;\n                        color: #e0e0e0;\n                        margin-bottom: 5px;\n                    }\n                    .action-button {\n                        font-size: 12px;\n                        padding: 4px 8px;\n                        background-color: #32CD32;\n                        font-weight: bold;\n                        color: #FFFFFF;\n                        border: none;\n                        border-radius: 4px;\n                        cursor: pointer;\n                        text-decoration: none;\n                        text-align: center;\n                    }\n                </style>\n                </head>\n                <body>\n                    <h1>CASINO MENU:</h1>\n                    <div class=\"grid-container\">\n            "
	for(var/obj/Casino_Items/Casino/i in b:ShopList)
		var/item_id = "item_/ref[i]"
		html += "<div class='item' id='[item_id]'>"
		html += "<img src='\ref[i.icon]?state=[i.icon_state]' class='item-icon'>"
		html += "<div class='item-details'>"
		html += "<div class='item-name'>[i.name]</div>"
		html += "<div class='item-suffix'>Cost : [i.cost]</div>"
		html += "<a href='byond://winset?id=;command=CasinoVerb \ref[i]' class='action-button'>Select</a>"
		html += "</div></div>"
	html += "</div></body></html>"
	m << browse(html, "window=ShopWindow.items")
/mob/Player/verb/UpdateGuildWindow(c as obj)
	set hidden = 1
	var/html
	var/m = usr
	html = "\n\t\t\t\t<html>\n\t\t\t\t<head>\n<style>\n\tbody {\n\t\tfont-family: 'Orbitron', sans-serif;\n\t\tbackground: radial-gradient(circle at center, #0e1014, #1a1a1a);\n\t\tcolor: #e0e0e0;\n\t\tmargin: 0;\n\t\tpadding: 10px;\n\t\tfont-size: 12px;\n\t}\n\n\th1 {\n\t\ttext-align: center;\n\t\tcolor: #ffd700;\n\t\tfont-size: 20px;\n\t\tmargin-bottom: 15px;\n\t\ttext-shadow: 0 0 8px rgba(255, 215, 0, 0.6);\n\t\tborder-bottom: 2px solid #444;\n\t\tpadding-bottom: 5px;\n\t}\n\n\t.grid-container {\n\t\tdisplay: flex;\n\t\tflex-wrap: wrap;\n\t\tgap: 12px;\n\t\tjustify-content: center;\n\t\tmax-width: 640px;\n\t\tmargin: 0 auto;\n\t}\n\n\t.item {\n\t\tbackground: linear-gradient(135deg, #212121, #2d2d2d);\n\t\tborder: 2px solid #333;\n\t\tborder-radius: 8px;\n\t\tbox-shadow: 0 0 6px rgba(255, 215, 0, 0.1);\n\t\tpadding: 10px;\n\t\twidth: 220px;\n\t\tdisplay: flex;\n\t\talign-items: center;\n\t\ttransition: 0.3s ease;\n\t\tposition: relative;\n\t}\n\n\t.item:hover {\n\t\ttransform: translateY(-4px);\n\t\tbox-shadow: 0 0 12px rgba(255, 215, 0, 0.4);\n\t}\n\n\t.item-icon {\n\t\twidth: 40px;\n\t\theight: 40px;\n\t\tborder: 2px solid #ffd700;\n\t\tborder-radius: 6px;\n\t\tobject-fit: cover;\n\t\tmargin-right: 10px;\n\t\tbox-shadow: 0 0 4px rgba(255, 215, 0, 0.3);\n\t}\n\n\t.item-details {\n\t\tflex: 1;\n\t\tdisplay: flex;\n\t\tflex-direction: column;\n\t}\n\n\t.item-name {\n\t\tfont-weight: bold;\n\t\tcolor: #ffee58;\n\t\tmargin-bottom: 4px;\n\t\ttext-shadow: 0 0 3px rgba(255, 255, 0, 0.5);\n\t}\n\n\t.item-cost {\n\t\tfont-size: 11px;\n\t\tcolor: #b0bec5;\n\t\tmargin-bottom: 6px;\n\t}\n\n\t.buy-button {\n\t\tfont-size: 11px;\n\t\tfont-weight: bold;\n\t\tcolor: #111;\n\t\tbackground: linear-gradient(to right, #ffe082, #ffc107);\n\t\tpadding: 5px 8px;\n\t\tborder: none;\n\t\tborder-radius: 5px;\n\t\tcursor: pointer;\n\t\ttext-decoration: none;\n\t\ttext-align: center;\n\t\tbox-shadow: 0 2px 6px rgba(255, 193, 7, 0.4);\n\t\ttransition: all 0.2s ease;\n\t}\n\n\t.buy-button:hover {\n\t\tbackground: linear-gradient(to right, #ffca28, #ffb300);\n\t\ttransform: scale(1.05);\n\t}\n\n\t.confirm-message {\n\t\tposition: absolute;\n\t\ttop: 0;\n\t\tleft: 0;\n\t\twidth: 100%;\n\t\theight: 100%;\n\t\tdisplay: flex;\n\t\talign-items: center;\n\t\tjustify-content: center;\n\t\tfont-size: 12px;\n\t\tfont-weight: bold;\n\t\topacity: 0;\n\t\tpointer-events: none;\n\t\ttransition: opacity 0.3s ease;\n\t\ttext-shadow: 0 0 4px black;\n\t}\n\n\t.purchased .confirm-message.success {\n\t\tbackground: rgba(0, 255, 0, 0.1);\n\t\tcolor: #00ff00;\n\t\topacity: 1;\n\t\tanimation: fadeOut 1.5s forwards;\n\t}\n\n\t.insufficient .confirm-message.error {\n\t\tbackground: rgba(255, 0, 0, 0.1);\n\t\tcolor: #ff4444;\n\t\topacity: 1;\n\t\tanimation: fadeOut 1.5s forwards;\n\t}\n\n\t@keyframes fadeOut {\n\t\t0% { opacity: 1; }\n\t\t50% { opacity: 1; }\n\t\t100% { opacity: 0; }\n\t}\n</style>\n\n\t\t\t\t\t<script>\n\t\t\t\t\t\tfunction handlePurchase(itemId, canAfford, event) {\n\t\t\t\t\t\t\tvar item = document.getElementById(itemId);\n\t\t\t\t\t\t\tif (item) {\n\t\t\t\t\t\t\t\tif (canAfford) {\n\t\t\t\t\t\t\t\t\titem.classList.add('purchased');\n\t\t\t\t\t\t\t\t\tsetTimeout(function() {\n\t\t\t\t\t\t\t\t\t\titem.classList.remove('purchased');\n\t\t\t\t\t\t\t\t\t}, 1500);\n\t\t\t\t\t\t\t\t\t// Allow the BYOND command to execute via href\n\t\t\t\t\t\t\t\t} else {\n\t\t\t\t\t\t\t\t\titem.classList.add('insufficient');\n\t\t\t\t\t\t\t\t\tsetTimeout(function() {\n\t\t\t\t\t\t\t\t\t\titem.classList.remove('insufficient');\n\t\t\t\t\t\t\t\t\t}, 1500);\n\t\t\t\t\t\t\t\t\tevent.preventDefault(); // Block the BYOND command\n\t\t\t\t\t\t\t\t}\n\t\t\t\t\t\t\t}\n\t\t\t\t\t\t}\n\t\t\t\t\t</script>\n\t\t\t\t</head>\n\t\t\t\t<body>\n\t\t\t\t\t<h1>GUILD SHOP ITEMS:</h1>\n\t\t\t\t\t<div class='grid-container'>\n\t\t\t"
	for(var/obj/Items/Guild_Objects/Guild_Unapproved/i in c:ShopList)
		var/item_id = "item_\ref[i]"
		var/item_ref = "\ref[i]"
		var/client_ref = "\ref[c]"
		var/can_afford = m:zenni >= i.cost ? "true" : "false"
		html += "<div class='item' id='[item_id]'>"
		html += "<img src='\ref[i.icon]?state=[i.icon_state]' class='item-icon'>"
		html += "<div class='item-details'>"
		html += "<div class='item-name'>[i.name]</div>"
		html += "<div class='item-cost'>Cost: [cn(i.cost)] Zenni</div>"
		html += "<a href='byond://winset?id=;command=GuildVerb \"[item_ref]\" \"[client_ref]\"' class='buy-button' onclick='handlePurchase(\"[item_id]\", [can_afford], event)'>Buy</a>"
		html += "</div>"
		html += "<div class='confirm-message success'>Purchased!</div>"
		html += "<div class='confirm-message error'>Not Enough Zenni!</div>"
		html += "</div>"
	html += "</div></body></html>"
	m << browse(html, "window=ShopWindow.items")
/mob/Player/verb/exitShop()
	set hidden = 1
	var/mob/Player/m = usr
	winshow(m, "MainWindow.shopChild", 0)
	m.Frozen = 0
/mob/Player/verb/UpdateShopWindow(c as obj)
	set hidden = 1
	var/html
	var/m = usr
	html = "\n\t\t\t\t<html>\n\t\t\t\t<head>\n<style>\n\tbody {\n\t\tfont-family: 'Orbitron', sans-serif;\n\t\tbackground: radial-gradient(circle at center, #0e1014, #1a1a1a);\n\t\tcolor: #e0e0e0;\n\t\tmargin: 0;\n\t\tpadding: 10px;\n\t\tfont-size: 12px;\n\t}\n\n\th1 {\n\t\ttext-align: center;\n\t\tcolor: #ffd700;\n\t\tfont-size: 20px;\n\t\tmargin-bottom: 15px;\n\t\ttext-shadow: 0 0 8px rgba(255, 215, 0, 0.6);\n\t\tborder-bottom: 2px solid #444;\n\t\tpadding-bottom: 5px;\n\t}\n\n\t.grid-container {\n\t\tdisplay: flex;\n\t\tflex-wrap: wrap;\n\t\tgap: 12px;\n\t\tjustify-content: center;\n\t\tmax-width: 640px;\n\t\tmargin: 0 auto;\n\t}\n\n\t.item {\n\t\tbackground: linear-gradient(135deg, #212121, #2d2d2d);\n\t\tborder: 2px solid #333;\n\t\tborder-radius: 8px;\n\t\tbox-shadow: 0 0 6px rgba(255, 215, 0, 0.1);\n\t\tpadding: 10px;\n\t\twidth: 220px;\n\t\tdisplay: flex;\n\t\talign-items: center;\n\t\ttransition: 0.3s ease;\n\t\tposition: relative;\n\t}\n\n\t.item:hover {\n\t\ttransform: translateY(-4px);\n\t\tbox-shadow: 0 0 12px rgba(255, 215, 0, 0.4);\n\t}\n\n\t.item-icon {\n\t\twidth: 40px;\n\t\theight: 40px;\n\t\tborder: 2px solid #ffd700;\n\t\tborder-radius: 6px;\n\t\tobject-fit: cover;\n\t\tmargin-right: 10px;\n\t\tbox-shadow: 0 0 4px rgba(255, 215, 0, 0.3);\n\t}\n\n\t.item-details {\n\t\tflex: 1;\n\t\tdisplay: flex;\n\t\tflex-direction: column;\n\t}\n\n\t.item-name {\n\t\tfont-weight: bold;\n\t\tcolor: #ffee58;\n\t\tmargin-bottom: 4px;\n\t\ttext-shadow: 0 0 3px rgba(255, 255, 0, 0.5);\n\t}\n\n\t.item-cost {\n\t\tfont-size: 11px;\n\t\tcolor: #b0bec5;\n\t\tmargin-bottom: 6px;\n\t}\n\n\t.buy-button {\n\t\tfont-size: 11px;\n\t\tfont-weight: bold;\n\t\tcolor: #111;\n\t\tbackground: linear-gradient(to right, #ffe082, #ffc107);\n\t\tpadding: 5px 8px;\n\t\tborder: none;\n\t\tborder-radius: 5px;\n\t\tcursor: pointer;\n\t\ttext-decoration: none;\n\t\ttext-align: center;\n\t\tbox-shadow: 0 2px 6px rgba(255, 193, 7, 0.4);\n\t\ttransition: all 0.2s ease;\n\t}\n\n\t.buy-button:hover {\n\t\tbackground: linear-gradient(to right, #ffca28, #ffb300);\n\t\ttransform: scale(1.05);\n\t}\n\n\t.confirm-message {\n\t\tposition: absolute;\n\t\ttop: 0;\n\t\tleft: 0;\n\t\twidth: 100%;\n\t\theight: 100%;\n\t\tdisplay: flex;\n\t\talign-items: center;\n\t\tjustify-content: center;\n\t\tfont-size: 12px;\n\t\tfont-weight: bold;\n\t\topacity: 0;\n\t\tpointer-events: none;\n\t\ttransition: opacity 0.3s ease;\n\t\ttext-shadow: 0 0 4px black;\n\t}\n\n\t.purchased .confirm-message.success {\n\t\tbackground: rgba(0, 255, 0, 0.1);\n\t\tcolor: #00ff00;\n\t\topacity: 1;\n\t\tanimation: fadeOut 1.5s forwards;\n\t}\n\n\t.insufficient .confirm-message.error {\n\t\tbackground: rgba(255, 0, 0, 0.1);\n\t\tcolor: #ff4444;\n\t\topacity: 1;\n\t\tanimation: fadeOut 1.5s forwards;\n\t}\n\n\t@keyframes fadeOut {\n\t\t0% { opacity: 1; }\n\t\t50% { opacity: 1; }\n\t\t100% { opacity: 0; }\n\t}\n</style>\n\n\t\t\t\t\t<script>\n\t\t\t\t\t\tfunction handlePurchase(itemId, canAfford, event) {\n\t\t\t\t\t\t\tvar item = document.getElementById(itemId);\n\t\t\t\t\t\t\tif (item) {\n\t\t\t\t\t\t\t\tif (canAfford) {\n\t\t\t\t\t\t\t\t\titem.classList.add('purchased');\n\t\t\t\t\t\t\t\t\tsetTimeout(function() {\n\t\t\t\t\t\t\t\t\t\titem.classList.remove('purchased');\n\t\t\t\t\t\t\t\t\t}, 1500);\n\t\t\t\t\t\t\t\t\t// Allow the BYOND command to execute via href\n\t\t\t\t\t\t\t\t} else {\n\t\t\t\t\t\t\t\t\titem.classList.add('insufficient');\n\t\t\t\t\t\t\t\t\tsetTimeout(function() {\n\t\t\t\t\t\t\t\t\t\titem.classList.remove('insufficient');\n\t\t\t\t\t\t\t\t\t}, 1500);\n\t\t\t\t\t\t\t\t\tevent.preventDefault(); // Block the BYOND command\n\t\t\t\t\t\t\t\t}\n\t\t\t\t\t\t\t}\n\t\t\t\t\t\t}\n\n\t\t\t\t\t</script>\n\t\t\t\t</head>\n\t\t\t\t<body>\n\t\t\t\t\t<h1>SHOP ITEMS:</h1>\n\t\t\t\t\t<div class='grid-container'>\n\t\t\t"
	for(var/obj/Clothing/i in c:ShopList)
		var/item_id = "item_\ref[i]"
		var/item_ref = "\ref[i]"
		var/client_ref = "\ref[c]"
		var/can_afford = m:zenni >= i.cost ? "true" : "false"
		html += "<div class='item' id='[item_id]'>"
		html += "<img src='\ref[i.icon]?state=[i.icon_state]' class='item-icon'>"
		html += "<div class='item-details'>"
		html += "<div class='item-name'>[i.name]</div>"
		html += "<div class='item-cost'>Cost: [cn(i.cost)] Zenni</div>"
		html += "<a href='byond://winset?id=;command=ShopVerb \"[item_ref]\" \"[client_ref]\"' class='buy-button' onclick='handlePurchase(\"[item_id]\", [can_afford], event)'>Buy</a>"
		html += "</div>"
		html += "<div class='confirm-message success'>Purchased!</div>"
		html += "<div class='confirm-message error'>Not Enough Zenni!</div>"
		html += "</div>"
	html += "</div></body></html>"
	m << browse(html, "window=ShopWindow.items")
/mob/Player/verb/UpdateSpaceshipWindow(c as obj)
	set hidden = 1
	var/html
	var/m = usr
	html = "\n                <html>\n                <head>\n\t\t\t\t\t<style>\n\t\t\t\t\t    body {\n\t\t\t\t\t        font-family: Arial, sans-serif;\n\t\t\t\t\t        background-color: #0b0e16;\n\t\t\t\t\t        color: #d1d1d1;\n\t\t\t\t\t        padding: 10px;\n\t\t\t\t\t        margin: 0;\n\t\t\t\t\t    }\n\t\t\t\t\t\tbody::-webkit-scrollbar {\n\t\t\t\t\t\t    width: 6px;\n\t\t\t\t\t\t}\n\n\t\t\t\t\t\tbody::-webkit-scrollbar-thumb {\n\t\t\t\t\t\t    background-color: #00eaff88;\n\t\t\t\t\t\t    border-radius: 6px;\n\t\t\t\t\t\t}\n\n\t\t\t\t\t\tbody::-webkit-scrollbar-track {\n\t\t\t\t\t\t    background: transparent;\n\t\t\t\t\t\t}\n\n\t\t\t\t\t    h1 {\n\t\t\t\t\t        text-align: center;\n\t\t\t\t\t        color: #00fcd1;\n\t\t\t\t\t        font-size: 22px;\n\t\t\t\t\t        font-weight: bold;\n\t\t\t\t\t        padding: 10px;\n\t\t\t\t\t        border-bottom: 1px solid #222;\n\t\t\t\t\t        margin-bottom: 10px;\n\t\t\t\t\t        text-shadow: 0 0 6px #00fcd1aa;\n\t\t\t\t\t    }\n\n\t\t\t\t\t    .grid-container {\n\t\t\t\t\t        width: 100%;\n\t\t\t\t\t        overflow: hidden;\n\t\t\t\t\t        text-align: center;\n\n\t\t\t\t\t    .item {\n\t\t\t\t\t        background: linear-gradient(145deg, #1c2b33, #263a44);\n\t\t\t\t\t        width: 30%;\n\t\t\t\t\t        padding: 10px;\n\t\t\t\t\t        margin: 5px 1%;\n\t\t\t\t\t        border-radius: 10px;\n\t\t\t\t\t        box-shadow: 0 4px 10px rgba(0, 0, 0, 0.4);\n\t\t\t\t\t        text-align: center;\n\t\t\t\t\t        border: 1px solid #333;\n\t\t\t\t\t        color: #b0c4de;\n\t\t\t\t\t        float: left;\n\t\t\t\t\t        box-sizing: border-box;\n\t\t\t\t\t        transition: transform 0.2s ease;\n\t\t\t\t\t    }\n\n\t\t\t\t\t    .item:hover {\n\t\t\t\t\t        transform: scale(1.03);\n\t\t\t\t\t        box-shadow: 0 0 12px rgba(0, 255, 255, 0.25);\n\t\t\t\t\t    }\n\n\t\t\t\t\t    .item img.item-icon {\n\t\t\t\t\t        width: 48px;\n\t\t\t\t\t        height: 48px;\n\t\t\t\t\t        border: 1px solid #00fcd1;\n\t\t\t\t\t        border-radius: 4px;\n\t\t\t\t\t        margin-bottom: 8px;\n\t\t\t\t\t        filter: drop-shadow(0 0 4px #00fcd1aa);\n\t\t\t\t\t    }\n\n\t\t\t\t\t    .item-name {\n\t\t\t\t\t        font-size: 14px;\n\t\t\t\t\t        font-weight: bold;\n\t\t\t\t\t        color: #00fcd1;\n\t\t\t\t\t        margin-bottom: 5px;\n\t\t\t\t\t        text-shadow: 0 0 4px #00fcd1aa;\n\t\t\t\t\t    }\n\n\t\t\t\t\t    .item-cost {\n\t\t\t\t\t        font-size: 12px;\n\t\t\t\t\t        color: #a9bcd4;\n\t\t\t\t\t        margin-bottom: 10px;\n\t\t\t\t\t        font-weight: bold;\n\t\t\t\t\t    }\n\n\t\t\t\t\t\t.buy-button {\n\t\t\t\t\t\t    font-size: 12px;\n\t\t\t\t\t\t    padding: 4px 8px;\n\t\t\t\t\t\t    background-color: #00bcd4;\n\t\t\t\t\t\t    font-weight: bold;\n\t\t\t\t\t\t    color: #ffffff;\n\t\t\t\t\t\t    border: none;\n\t\t\t\t\t\t    border-radius: 4px;\n\t\t\t\t\t\t    cursor: pointer;\n\t\t\t\t\t\t    text-decoration: none;\n\t\t\t\t\t\t    display: inline-block;\n\t\t\t\t\t\t    box-shadow: 0 0 6px #00bcd4aa;\n\t\t\t\t\t\t    transition: box-shadow 0.2s ease, transform 0.2s ease;\n\t\t\t\t\t\t}\n\n\t\t\t\t\t\t.buy-button:hover {\n\t\t\t\t\t\t    box-shadow: 0 0 12px #00fcd1, 0 0 16px #00fcd199;\n\t\t\t\t\t\t    transform: scale(1.05);\n\t\t\t\t\t\t}\n\t\t\t\t\t</style>\n\n                </head>\n                <body>\n                    <h1>Spaceship Destinations</h1>\n                    <div class=\"grid-container\">\n            "
	for(var/obj/Planets/i in c:ShopList)
		var/item_id = "item_/ref[i]"
		html += "<div class='item' id='[item_id]'>"
		html += "<img src='\ref[i.icon]?state=[i.icon_state]' class='item-icon'>"
		html += "<div class='item-name'>[i.name]</div>"
		html += "<div class='item-cost'>Cost: [cn(i.cost)]</div>"
		html += "<a href='byond://winset?id=;command=SpaceShipVerb \ref[i]' class='buy-button'>Travel</a>"
		html += "</div>"
	html += "</div></body></html>"
	m << browse(html, "window=ShopWindow.items")
/mob/Player/verb/Ten_X_Kamehameha()
	set hidden = 1
	var/mob/Player/m = usr
	var/obj/Technique/T = m.learnedTechniques["TenXKamehameha"]
	if(!m.CanUseTenXKamehameha(T))
		return
	var/remaining_cd = T.remaining_cooldown
	if(remaining_cd > 0)
		show_damage(m, "[round(remaining_cd, 1)]s", "#CCCCFF", "Verdana", 3, 60, 0, -20, 15, 4, m.client, 0, 0)
		return
	if(Check_Direction(m))
		return
	if(!m.attacking)
		m.ki -= T.cost
		m.attacking = 1
		m.UpdateHud()
		T.Add_Cooldown(m)
		m.AddEnterCooldown(5)
		Perform_TenXKamehameha_Attack(m, T)
/mob/Player/verb/Beam_Cannon()
	set hidden = 1
	var/mob/Player/m = usr
	var/obj/Technique/T = m.learnedTechniques["BeamCannon"]
	if(!m.CanUseBeamCannon(T))
		return
	var/remaining_cd = T.remaining_cooldown
	if(remaining_cd > 0)
		show_damage(m, "[round(remaining_cd, 1)]s", "#CCCCFF", "Verdana", 3, 60, 0, -20, 15, 4, m.client, 0, 0)
		return
	if(Check_Direction(m))
		return
	if(!m.attacking)
		m.ki -= T.cost
		m.attacking = 1
		m.UpdateHud()
		T.Add_Cooldown(m)
		m.AddEnterCooldown(5)
		Perform_BeamCannon_Attack(m, T)
/mob/Player/verb/Big_Bang()
	set hidden = 1
	var/mob/Player/m = usr
	var/obj/Technique/T = m.learnedTechniques["BigBang"]
	if(!m.CanUseBigBang(T))
		return
	var/remaining_cd = T.remaining_cooldown
	if(remaining_cd > 0)
		show_damage(m, "[round(remaining_cd, 1)]s", "#CCCCFF", "Verdana", 3, 60, 0, -20, 15, 4, m.client, 0, 0)
		return
	if(Check_Direction(m))
		return
	if(!m.attacking)
		m.ki -= T.cost
		m.attacking = 1
		m.UpdateHud()
		T.Add_Cooldown(m)
		m.AddEnterCooldown(5)
		Perform_BigBang_Attack(m, T)
/mob/Player/verb/Body_Swap()
	set hidden = 1
	var/mob/Player/m = usr
	var/T = m.learnedTechniques["BodySwap"]
	if(!T)
		return
	var/mob/target = locate() in get_step(m, dir)
	if(target)
		if(m.swapped)
			m.AddGameLog("<font color=gray>You need to return to your original body first!")
			return
		var/more = target.maxpowerlevel / 2
		if(target.powerlevel > more)
			m.AddGameLog("<font color=gray>The enemie is too strong!")
			return
		m.overlays = null
		m.hair = target:hair
		m.hairstyle = target:hairstyle
		m.icon = target.icon
		m.overlays += target:hair
		m.overlays += target:gi
		m.overlays += target:saiyan_armor
		m.swapped = "Saiyan"
		m.AddGameLog("<font color=gray>[target:hairstyle]")
/mob/Player/verb/Body_Return()
	set hidden = 1
	var/mob/Player/m = usr
	var/T = m.learnedTechniques["BodyReturn"]
	if(!T)
		return
	m.swapped = null
	m.icon = m.skin
	m.hairstyle = null
	m.hair = null
	m.overlays = null
/mob/Player/verb/Buster_Cannon()
	set hidden = 1
	var/mob/Player/m = usr
	var/obj/Technique/T = m.learnedTechniques["BusterCannon"]
	if(!m.CanUseBusterCannon(T))
		return
	var/remaining_cd = T.remaining_cooldown
	if(remaining_cd > 0)
		show_damage(m, "[round(remaining_cd, 1)]s", "#CCCCFF", "Verdana", 3, 60, 0, -20, 15, 4, m.client, 0, 0)
		return
	if(Check_Direction(m))
		return
	if(!m.attacking)
		m.ki -= T.cost
		m.attacking = 1
		m.UpdateHud()
		T.Add_Cooldown(m)
		m.AddEnterCooldown(5)
		Perform_BusterCannon_Attack(m, T)
/mob/Player/verb/Confuse_Wave()
	set hidden = 1
	var/mob/Player/m = usr
	var/obj/Technique/T = m.learnedTechniques["ConfuseWave"]
	if(!m.CanUseConfuseWave(T))
		return
	var/remaining_cd = T.remaining_cooldown
	if(remaining_cd > 0)
		show_damage(m, "[round(remaining_cd, 1)]s", "#CCCCFF", "Verdana", 3, 60, 0, -20, 15, 4, m.client, 0, 0)
		return
	if(!m.attacking)
		m.ki -= T.cost
		m.attacking = 1
		m.UpdateHud()
		T.Add_Cooldown(m)
		m.AddEnterCooldown(5)
		Perform_ConfuseWave_Attack(m, T)
/mob/Player/verb/Crusher_Ball()
	set hidden = 1
	var/mob/Player/m = usr
	var/obj/Technique/T = m.learnedTechniques["CrusherBall"]
	if(!m.CanUseCrusherBall(T))
		return
	var/remaining_cd = T.remaining_cooldown
	if(remaining_cd > 0)
		show_damage(m, "[round(remaining_cd, 1)]s", "#CCCCFF", "Verdana", 3, 60, 0, -20, 15, 4, m.client, 0, 0)
		return
	if(Check_Direction(m))
		return
	if(!m.attacking)
		m.ki -= T.cost
		m.attacking = 1
		m.UpdateHud()
		T.Add_Cooldown(m)
		m.AddEnterCooldown(5)
		Perform_CrusherBall_Attack(m, T)
/mob/Player/verb/Dash()
	set hidden = 1
	set waitfor = 0
	var/mob/Player/m = usr
	if(m.dashing)
		return
	var/obj/Technique/T = m.learnedTechniques["Dash"]
	if(!CanUseDash(m, T))
		return
	m.dashing = 1
	m.speed = 12
	speed_delay = 0.01
	walk(m, dir)
	sleep(dash_duration)
	if(m)
		walk(m, 0)
		m.speed = 4
		speed_delay = 1
		m.dashing = 0
		T.Add_Cooldown(m)
		m.AddEnterCooldown(5)
/mob/Player/verb/Dragon_Fist()
	set hidden = 1
	var/mob/Player/m = usr
	var/obj/Technique/T = m.learnedTechniques["DragonFist"]
	if(!m.CanUseDragonFist(T))
		return
	var/remaining_cd = T.remaining_cooldown
	if(remaining_cd > 0)
		show_damage(m, "[round(remaining_cd, 1)]s", "#CCCCFF", "Verdana", 3, 60, 0, -20, 15, 4, m.client, 0, 0)
		return
	if(Check_Direction(m))
		return
	if(!m.attacking)
		m.ki -= T.cost
		m.attacking = 1
		m.UpdateHud()
		T.Add_Cooldown(m)
		m.AddEnterCooldown(5)
		Perform_Dragon_Fist_Attack(m, T)
/mob/Player/verb/Dynamite_Punch()
	set hidden = 1
	var/mob/Player/m = usr
	var/obj/Technique/T = m.learnedTechniques["DynamitePunch"]
	if(!T || m.attacking || !m.CanUseDynamite_Punch(T))
		return
	var/remaining_cd = T.remaining_cooldown
	if(remaining_cd > 0)
		show_damage(m, "[round(remaining_cd, 1)]s", "#CCCCFF", "Verdana", 3, 60, 0, -20, 15, 4, m.client, 0, 0)
		return
	if(T.cost)
		m.energy -= T.cost
	m.UpdateHud()
	T.Add_Cooldown(m)
	m.AddEnterCooldown(5)
	var/mob/target = locate() in get_step(m, m.dir)
	if(target)
		m.Perform_CloseDynamite_Punch(target, T)
	else m.Perform_LongDynamite_Punch(T)
/mob/Player/verb/Energy_Shield()
	set waitfor = 0
	var/mob/Player/m = usr
	var/obj/Technique/T = m.learnedTechniques["EnergyShield"]
	if(m.energyshield || m.energybarrier)
		return
	if(!m.CanUseEnergyShield(T))
		return
	var/remaining_cd = T.remaining_cooldown
	if(remaining_cd > 0)
		show_damage(m, "[round(remaining_cd, 1)]s", "#CCCCFF", "Verdana", 3, 60, 0, -20, 15, 4, m.client, 0, 0)
		return
	m.dodge += 50
	m.energyshield = 1
	m.overlays += 'EnergyShield.dmi'
	sleep(50 + T.updateLevel)
	if(m)
		m.dodge -= 50
		m.energyshield = 0
		m.overlays -= 'EnergyShield.dmi'
		T.Add_Cooldown(m)
		m.AddEnterCooldown(5)
/mob/Player/verb/Energy_Ball()
	set hidden = 1
	var/mob/Player/m = usr
	var/obj/Technique/T = m.learnedTechniques["EnergyBall"]
	if(!T)
		return
	if(m.ki < T.cost)
		m.AddGameLog("<font color=gray>You don't have enough ki.", "gray")
		return
	var/remaining_cd = T.remaining_cooldown
	if(remaining_cd > 0)
		show_damage(m, "[round(remaining_cd, 1)]s", "#CCCCFF", "Verdana", 3, 60, 0, -20, 15, 4, m.client, 0, 0)
		return
	if(Check_Direction(m))
		return
	if(!m.attacking)
		m.ki -= T.cost
		m.attacking = 1
		m.UpdateHud()
		T.Add_Cooldown(m)
		m.AddEnterCooldown(5)
		Perform_Energy_Ball_Attack(m, T)
/mob/Player/verb/Energy_Barrier()
	set waitfor = 0
	var/mob/Player/m = usr
	if(m.energyshield || m.energybarrier)
		return
	var/obj/Technique/T = m.learnedTechniques["EnergyBarrier"]
	if(!m.CanUseEnergyBarrier(T))
		return
	var/remaining_cd = T.remaining_cooldown
	if(remaining_cd > 0)
		show_damage(m, "[round(remaining_cd, 1)]s", "#CCCCFF", "Verdana", 3, 60, 0, -20, 15, 4, m.client, 0, 0)
		return
	m.defense += 150
	m.energybarrier = 1
	m.overlays += 'EnergyBarrier.dmi'
	sleep(50 + T.updateLevel)
	if(m)
		m.defense -= 150
		m.energybarrier = 0
		m.overlays -= 'EnergyBarrier.dmi'
		T.Add_Cooldown(m)
		m.AddEnterCooldown(5)
/mob/Player/verb/Energy_Dan()
	set hidden = 1
	var/mob/Player/m = usr
	var/obj/Technique/T = m.learnedTechniques["EnergyDan"]
	if(!m.CanUseEnergyDan(T))
		return
	var/remaining_cd = T.remaining_cooldown
	if(remaining_cd > 0)
		show_damage(m, "[round(remaining_cd, 1)]s", "#CCCCFF", "Verdana", 3, 60, 0, -20, 15, 4, m.client, 0, 0)
		return
	if(Check_Direction(m))
		return
	if(!m.attacking)
		m.ki -= T.cost
		m.attacking = 1
		m.UpdateHud()
		m.AddEnterCooldown(5)
		T.Add_Cooldown(m)
		Perform_EnergyDan_Attack(m, T)
/mob/Player/verb/Energy_Rings()
	set hidden = 1
	var/mob/Player/m = usr
	var/obj/Technique/T = m.learnedTechniques["EnergyRings"]
	if(!m.CanUseEnergyRings(T))
		return
	var/remaining_cd = T.remaining_cooldown
	if(remaining_cd > 0)
		show_damage(m, "[round(remaining_cd, 1)]s", "#CCCCFF", "Verdana", 3, 60, 0, -20, 15, 4, m.client, 0, 0)
		return
	if(Check_Direction(m))
		return
	if(!m.attacking)
		m.ki -= T.cost
		m.attacking = 1
		m.UpdateHud()
		T.Add_Cooldown(m)
		m.AddEnterCooldown(5)
		Perform_Energy_Rings_Attack(m, T)
/mob/Player/verb/Fly()
	set hidden = 1
	var/mob/Player/m = usr
	var/obj/Technique/T = m.learnedTechniques["Fly"]
	if(!CanUseFly(m, T))
		return
	if(m.flying)
		m.flying = 0
		SetFlyingState(m, 0)
		Handle_Aura(m)
		T.Add_Cooldown(m)
		m.AddGameLog("<font color=white>You slowly land to the ground")
		return
	m.AddEnterCooldown(5)
	m.AddGameLog("<font color=white>You soar up into the sky")
	m.flying = 1
	SetFlyingState(m, 1)
	Handle_Aura(m)
/mob/Player/verb/Focused_Punch()
	set hidden = 1
	var/mob/Player/m = usr
	var/obj/Technique/T = m.learnedTechniques["FocusedPunch"]
	if(m.attacking || !m.CanUseFocused_Punch(T))
		return
	var/remaining_cd = T.remaining_cooldown
	if(remaining_cd > 0)
		show_damage(m, "[round(remaining_cd, 1)]s", "#CCCCFF", "Verdana", 3, 60, 0, -20, 15, 4, m.client, 0, 0)
		return
	if(T.cost)
		m.stamina -= T.cost
	m.UpdateHud()
	m.AddEnterCooldown(5)
	T.Add_Cooldown(m)
	var/mob/target = locate() in get_step(m, m.dir)
	if(target)
		m.Perform_CloseRangePunch(target, T)
	else m.Perform_LongRangePunch(T)
/mob/Player/verb/Golden_Dragon_Fist()
	set hidden = 1
	var/mob/Player/m = usr
	var/obj/Technique/T = m.learnedTechniques["GoldenDragonFist"]
	var/remaining_cd = T.remaining_cooldown
	if(remaining_cd > 0)
		show_damage(m, "[round(remaining_cd, 1)]s", "#CCCCFF", "Verdana", 3, 60, 0, -20, 15, 4, m.client, 0, 0)
		return
	if(!m.CanUseGoldenDragonFist(T))
		return
	if(Check_Direction(m))
		return
	if(!m.attacking)
		m.ki -= T.cost
		m.attacking = 1
		m.UpdateHud()
		m.AddEnterCooldown(5)
		T.Add_Cooldown(m)
		Perform_Golden_Dragon_Fist_Attack(m, T)
/mob/Player/verb/Hana_Gaeshi()
	set waitfor = 0
	var/mob/Player/m = usr
	if(m.HanaGaeshi)
		return
	var/obj/Technique/T = m.learnedTechniques["HanaGaeshi"]
	if(!m.CanUseHanaGaeshi(T))
		return
	var/remaining_cd = T.remaining_cooldown
	if(remaining_cd > 0)
		show_damage(m, "[round(remaining_cd, 1)]s", "#CCCCFF", "Verdana", 3, 60, 0, -20, 15, 4, m.client, 0, 0)
		return
	m.HanaGaeshi = 1
	Add_Aura("HanaGaeshi")
	sleep(50)
	if(m)
		Remove_Aura("HanaGaeshi")
		m.HanaGaeshi = 0
		m.AddEnterCooldown(5)
		T.Add_Cooldown(m)
/mob/Player/verb/Illusion()
	var/mob/Player/m = usr
	var/obj/Technique/T = m.learnedTechniques["Illusion"]
	if(!m.CanUseIllusion(T))
		return
	var/remaining_cd = T.remaining_cooldown
	if(remaining_cd > 0)
		show_damage(m, "[round(remaining_cd, 1)]s", "#CCCCFF", "Verdana", 3, 60, 0, -20, 15, 4, m.client, 0, 0)
		return
	m.AddEnterCooldown(5)
	T.Add_Cooldown(m)
	Create_Player_Illusions(m)
/mob/Player/verb/Instant_Transmission()
	set hidden = 1
	var/mob/Player/m = usr
	var/obj/Technique/T = m.learnedTechniques["InstantTransmission"]
	if(!CanUseIT(T))
		return
	var/valid_targets = list()
	for(var/mob/Player/M in logged_in_players)
		if(M != m && !M.dead && !M.safezone && !M.questzone)
			valid_targets += M
	if(!valid_targets:len)
		m.AddGameLog("<font color=gray>No valid targets detected.")
		return
	var/mob/Player/M = input("Who would you like to IT to?\n- You may not IT to anybody dead or in a safezone", "Instant Transmission") as null|anything in valid_targets
	if(M && M != m && !M.dead && !M.safezone && !M.questzone && M.arena)
		return
	m.loc = M.loc
	m.planet = M.planet
	m.AddEnterCooldown(5)
	T.Add_Cooldown(m)
/mob/Player/verb/Kaioken()
	set waitfor = 0
	var/mob/Player/m = usr
	if(m.Kaioken)
		return
	var/obj/Technique/T = m.learnedTechniques["Kaioken"]
	if(!m.CanUseKaioken(T))
		return
	var/remaining_cd = T.remaining_cooldown
	if(remaining_cd > 0)
		show_damage(m, "[round(remaining_cd, 1)]s", "#CCCCFF", "Verdana", 3, 60, 0, -20, 15, 4, m.client, 0, 0)
		return
	m.Kaioken = 1
	Add_Aura("Kaioken")
	m.kipower += 25
	m.strength += 25
	m.defense -= 5
	sleep(300)
	if(m)
		m.Kaioken = 0
		m.kipower -= 25
		m.strength -= 25
		m.defense += 5
		Remove_Aura("Kaioken")
		m.AddEnterCooldown(5)
		T.Add_Cooldown(m)
/mob/Player/verb/Kamehameha()
	set hidden = 1
	var/mob/Player/m = usr
	var/obj/Technique/T = m.learnedTechniques["Kamehameha"]
	if(!m.CanUseKamehameha(T))
		return
	var/remaining_cd = T.remaining_cooldown
	if(remaining_cd > 0)
		show_damage(m, "[round(remaining_cd, 1)]s", "#CCCCFF", "Verdana", 3, 60, 0, -20, 15, 4, m.client, 0, 0)
		return
	if(Check_Direction(m))
		return
	if(!m.attacking)
		m.ki -= T.cost
		m.attacking = 1
		m.UpdateHud()
		T.Add_Cooldown(m)
		m.AddEnterCooldown(5)
		Perform_Kamehameha_Attack(m, T)
/mob/Player/verb/Ki_Punch()
	set hidden = 1
	var/mob/Player/m = usr
	var/obj/Technique/T = m.learnedTechniques["KiPunch"]
	if(!T || m.attacking || !m.CanUseKi_Punch(T))
		return
	if(T.cost)
		m.stamina -= T.cost
	m.UpdateHud()
	m.AddEnterCooldown(5)
	T.Add_Cooldown(m)
	var/mob/target = locate() in get_step(m, m.dir)
	if(target)
		m.Perform_CloseRangeKiPunch(target, T)
	else m.Perform_LongRangeKiPunch(T)
/mob/Player/verb/Ki_Blast()
	set hidden = 1
	var/mob/Player/m = usr
	var/obj/Technique/T = m.learnedTechniques["KiBlast"]
	if(!m.CanUseKiBlast(T))
		return
	var/remaining_cd = T.remaining_cooldown
	if(remaining_cd > 0)
		show_damage(m, "[round(remaining_cd, 1)]s", "#CCCCFF", "Verdana", 3, 60, 0, -20, 15, 4, m.client, 1, 0)
		return
	if(Check_Direction(m))
		return
	if(!m.attacking)
		Perform_KiBlast_Attack(m, T)
		m.ki -= T.cost
		m.attacking = 1
		m.UpdateHud()
		m.AddEnterCooldown(5)
		T.Add_Cooldown(m)
/mob/Player/verb/Ki_Sword()
	set hidden = 1
	var/mob/Player/m = usr
	var/obj/Technique/T = m.learnedTechniques["KiSword"]
	if(!m.CanUseKiSword(T))
		return
	var/remaining_cd = T.remaining_cooldown
	if(remaining_cd > 0)
		show_damage(m, "[round(remaining_cd, 1)]s", "#CCCCFF", "Verdana", 3, 60, 0, -20, 15, 4, m.client, 0, 0)
		return
	if(Check_Direction(m))
		return
	if(!m.attacking)
		m.ki -= T.cost
		m.attacking = 1
		m.UpdateHud()
		m.AddEnterCooldown(5)
		T.Add_Cooldown(m)
		Perform_KiSword_Attack(m, T)
/mob/Player/verb/Meditate()
	set hidden = 1
	var/mob/Player/m = usr
	if(!CanUseMeditate(m))
		return
	if(m.meditating)
		m.AddGameLog("You stopped meditating!", "red")
		Stop_Meditate(m, "You stopped meditating.")
		return
	m.icon_state = "Rest"
	m.meditating = 1
	m.incorrect_attempts = 0
	m.input_locked = 0
	m.AddGameLog("You begin meditating!", "green")
	Display_Random_Meditate_Arrow(m)
/mob/Player/verb/Power_Up()
	set hidden = 1
	var/mob/Player/m = usr
	if(!CanUsePowerUp(m))
		return
	m.poweruping = 1
	m.Add_Aura("PowerUp")
	m.incorrect_attempts = 0
	m.input_locked = 0
	m.AddGameLog("You begin powering up!", "green")
	Display_Random_Arrow(m)
/mob/Player/verb/Punch()
	set hidden = 1
	var/mob/Player/m = usr
	var/T = m.learnedTechniques["Punch"]
	if(m.attacking)
		return
	if(!m.CanUsePunch(T))
		return
	m.Perform_Punch_Attack(T)
/mob/Player/verb/Rest()
	set hidden = 1
	var/mob/Player/m = usr
	if(!CanUseRest(m))
		return
	if(m.resting)
		Stop_Rest(m, "You stopped resting.")
		return
	m.icon_state = "Rest"
	m.resting = 1
	m.incorrect_attempts = 0
	m.input_locked = 0
	m.AddGameLog("You begin resting!", "green")
	Display_Random_Rest_Arrow(m)
/mob/Player/verb/Sense()
	set hidden = 1
	var/mob/Player/m = usr
	var/obj/Technique/T = m.learnedTechniques["Sense"]
	if(!T)
		return
	var/result = "<br><tt>-----------------<br>Sense Scan Results:<br><tt>-----------------<br>"
	var/scans = 0
	for(var/mob/D in view(m) - m)
		scans++
		var/threat_info = get_threat_level(m, D)
		var/threat = threat_info[1]
		var/color = threat_info[2]
		var/dir = Direction(get_dir(m, D))
		result += "LvL [D.level] [D], Dir: <font color=green>[dir]</font>, Threat: <font color=[color]> [threat]</font><br>"
	if(!scans)
		result += "<font color=gray>You do not detect any nearby power levels<br>"
	result += "<tt>-----------------"
	m.AddGameLog(result)
	m.AddEnterCooldown(5)
	T.Add_Cooldown(m)
/mob/Player/verb/Shock_Wave()
	set hidden = 1
	var/mob/Player/m = usr
	var/obj/Technique/T = m.learnedTechniques["ShockWave"]
	var/remaining_cd = T.remaining_cooldown
	if(remaining_cd > 0)
		show_damage(m, "[round(remaining_cd, 1)]s", "#CCCCFF", "Verdana", 3, 60, 0, -20, 15, 4, m.client, 0, 0)
		return
	if(!m.attacking)
		m.stamina -= T.cost
		m.attacking = 1
		m.UpdateHud()
		m.AddEnterCooldown(5)
		T.Add_Cooldown(m)
		Perform_ShockWave_Attack(m, T)
/mob/Player/verb/CanUseShockWave(T as obj)
	set hidden = 1
	var/mob/Player/m = src
	if(!T)
		m.AddGameLog("You haven't learned Shock Wave yet.", "red")
		return 0
	if(m.transforming || m.Afk || m.Frozen || m.dazed || m.resting || m.ringed || m.poweruping || m.meditating || m.confused || m.flying)
		m.AddGameLog("<font color=gray>You cannot Shock Wave in your current state.")
		return 0
	if(m.inspace || m.safezone || m.dead)
		m.AddGameLog("<font color=gray>You cannot Shock Wave here.")
		return 0
	if(T:cost && m.stamina < T:cost)
		m.AddGameLog("<font color=gray>You don't have enough stamina.", "gray")
		return 0
	return 1
/mob/Player/verb/Solar_Flare()
	set hidden = 1
	set waitfor = 0
	var/m = usr
	if(!CanUseSolarFlare(m))
		return
	Apply_Solar_Flare(m)
/mob/Player/verb/Throw()
	set hidden = 1
	var/mob/Player/m = usr
	var/obj/Technique/T = m.learnedTechniques["Throw"]
	if(!m.CanUseThrow(T))
		return
	var/remaining_cd = T.remaining_cooldown
	if(remaining_cd > 0)
		show_damage(m, "[round(remaining_cd, 1)]s", "#CCCCFF", "Verdana", 3, 60, 0, -20, 15, 4, m.client, 0, 0)
		return
	var/mob/target = locate() in get_step(m, m.dir)
	if(target && !target.is_thrown && !istype(target, /mob/Monsters/Dummy))
		if(get_dist(m, target) > 1)
			return
		var/direction = get_dir(m, target)
		target.ThrownState(direction, 3, 1)
		for(var/mob/Player/M in view())
			M.AddGameLog("[m] threw [target]!", "green")
		m.AddEnterCooldown(5)
		T.Add_Cooldown(m)
/mob/Player/verb/Transform()
	var/mob/Player/m = usr
	var/T = m.learnedTechniques["Transform"]
	if(!T)
		return
	if(!transform_config[m.race])
		return
	if(m.dead || m.flying || m.resting || m.meditating || m.poweruping || m.attacking || m.poweruping)
		m.AddGameLog("<font color=gray>You cannot Transform in your current state.")
		return
	var/next_level = m.transformedlvl + 1
	var/level_data = transform_config[m.race][next_level]
	if(!level_data || m.level < level_data["required_level"])
		m.AddGameLog("You cannot transform further yet.")
		return
	m.Transforming()
/mob/Player/verb/Revert()
	set hidden = 1
	var/mob/Player/m = usr
	var/T = m.learnedTechniques["Revert"]
	if(!T)
		return
	Revert_Back()
/mob/Player/verb/Wolf_Fang_Fist()
	set hidden = 1
	var/mob/Player/m = usr
	var/obj/Technique/T = m.learnedTechniques["WolfFangFist"]
	if(!m.CanUseWolfFangFist(T))
		return
	var/remaining_cd = T.remaining_cooldown
	if(remaining_cd > 0)
		show_damage(m, "[round(remaining_cd, 1)]s", "#CCCCFF", "Verdana", 3, 60, 0, -20, 15, 4, m.client, 0, 0)
		return
	if(Check_Direction(m))
		return
	if(!m.attacking)
		m.stamina -= T.cost
		m.attacking = 1
		m.UpdateHud()
		m.AddEnterCooldown(5)
		T.Add_Cooldown(m)
		Perform_Wolf_Fang_Fist_Attack(m, T)
/mob/Player/verb/Zanzoken()
	set hidden = 1
	var/T = learnedTechniques["Zanzoken"]
	if(!T)
		AddGameLog("You haven't learned Zanzoken yet.", "red")
		return
	zanzoken_active = !zanzoken_active
	AddGameLog("<font color=white>You are [zanzoken_active ? "now using" : "no longer using"] Zanzoken")
/mob/Player/verb/DropzenniRefresh()
	set hidden = 1
	var/html
	html = "\n\t\t\t<html>\n\t\t\t<head>\n\t\t\t<meta charset='UTF-8'>\n\t\t\t<style>\n\t\t\t\tbody {\n\t\t\t\t\tbackground: linear-gradient(to bottom, #0c0f17, #121b29);\n\t\t\t\t\tcolor: #e5e5e5;\n\t\t\t\t\tfont-family: 'Orbitron', sans-serif;\n\t\t\t\t\tfont-size: 13px;\n\t\t\t\t\tpadding: 20px;\n\t\t\t\t\ttext-align: center;\n\t\t\t\t}\n\t\t\t\th2 {\n\t\t\t\t\tcolor: #FFD700;\n\t\t\t\t\ttext-shadow: 0 0 4px #FFD70088;\n\t\t\t\t}\n\t\t\t\tinput, button {\n\t\t\t\t\tbackground: #1a1f2b;\n\t\t\t\t\tcolor: #e0e0e0;\n\t\t\t\t\tborder: 1px solid #00eaff;\n\t\t\t\t\tborder-radius: 6px;\n\t\t\t\t\tpadding: 6px 10px;\n\t\t\t\t\tfont-family: monospace;\n\t\t\t\t\tmargin: 8px 0;\n\t\t\t\t\twidth: 60%;\n\t\t\t\t}\n\t\t\t\tbutton {\n\t\t\t\t\tcursor: pointer;\n\t\t\t\t\tfont-weight: bold;\n\t\t\t\t\tbox-shadow: 0 0 6px #00eaff88;\n\t\t\t\t\ttransition: background 0.2s ease;\n\t\t\t\t}\n\t\t\t\tbutton:hover {\n\t\t\t\t\tbackground: #00eaff22;\n\t\t\t\t}\n\t\t\t\t#error {\n\t\t\t\t\tcolor: #ff5555;\n\t\t\t\t\tfont-weight: bold;\n\t\t\t\t\tmargin-top: 8px;\n\t\t\t\t\ttext-shadow: 0 0 4px #ff000044;\n\t\t\t\t}\n\t\t\t</style>\n\t\t\t</head>\n\t\t\t<body>\n\t\t\t\t<h2>💰 Drop Zenni</h2>\n\t\t\t\t<p>You currently have <b>[cn(zenni)]</b> Zenni.<br>You must drop at least <b>10</b> Zenni.</p>\n\t\t\t\t<input type='text' id='zenni_amount' placeholder='Enter amount'>\n\t\t\t\t<br>\n\t\t\t\t<button onclick='dropZenni()'>Drop</button>\n\t\t\t\t<div id='error'></div>\n\n\t\t\t\t<script>\n\t\t\t\t\tfunction dropZenni() {\n\t\t\t\t\t\tlet val = document.getElementById('zenni_amount').value;\n\t\t\t\t\t\tlet num = parseInt(val);\n\t\t\t\t\t\tlet errorDiv = document.getElementById('error');\n\t\t\t\t\t\terrorDiv.innerText = ''; // Clear previous errors\n\n\t\t\t\t\t\tif (!val || isNaN(num)) {\n\t\t\t\t\t\t\terrorDiv.innerText = '⚠️ Please enter a valid number!';\n\t\t\t\t\t\t\treturn;\n\t\t\t\t\t\t}\n\t\t\t\t\t\tif (num < 10) {\n\t\t\t\t\t\t\terrorDiv.innerText = '⚠️ Minimum drop is 10 Zenni!';\n\t\t\t\t\t\t\treturn;\n\t\t\t\t\t\t}\n\t\t\t\t\t\tlocation.href = 'byond://?src=\ref[src];action=dropzenni;amount=' + num;\n\t\t\t\t\t}\n\t\t\t\t</script>\n\t\t\t</body>\n\t\t\t</html>"
	usr << browse(html, "window=dropzenni.dzbrowser")
/mob/Player/verb/RefreshPMOptions()
	set hidden = 1
	var/html
	html = "\n\t\t\t<html>\n\t\t\t<head>\n\t\t\t<meta charset='UTF-8'>\n\t\t\t<style>\n\t\t\t\tbody {\n\t\t\t\t\tbackground: linear-gradient(to bottom, #0c0f17, #121b29);\n\t\t\t\t\tcolor: #e5e5e5;\n\t\t\t\t\tfont-family: 'Orbitron', sans-serif;\n\t\t\t\t\tfont-size: 13px;\n\t\t\t\t\tpadding: 20px;\n\t\t\t\t}\n\t\t\t\th2 {\n\t\t\t\t\tcolor: #00eaff;\n\t\t\t\t\ttext-align: center;\n\t\t\t\t\ttext-shadow: 0 0 5px #00eaffaa;\n\t\t\t\t}\n\t\t\t\t.button {\n\t\t\t\t\tbackground: #1a1f2b;\n\t\t\t\t\tborder: 1px solid #00eaff;\n\t\t\t\t\tcolor: #00eaff;\n\t\t\t\t\tfont-weight: bold;\n\t\t\t\t\tpadding: 6px 14px;\n\t\t\t\t\tmargin: 5px;\n\t\t\t\t\tborder-radius: 6px;\n\t\t\t\t\tcursor: pointer;\n\t\t\t\t\tbox-shadow: 0 0 6px #00eaff55;\n\t\t\t\t\ttransition: all 0.2s ease;\n\t\t\t\t\ttext-align: center;\n\t\t\t\t}\n\t\t\t\t.button:hover {\n\t\t\t\t\tbackground: #00eaff22;\n\t\t\t\t}\n\t\t\t\tselect {\n\t\t\t\t\tbackground: #1a1f2b;\n\t\t\t\t\tcolor: #e5e5e5;\n\t\t\t\t\tborder: 1px solid #00eaff;\n\t\t\t\t\tborder-radius: 4px;\n\t\t\t\t\tpadding: 4px;\n\t\t\t\t\tmargin: 5px;\n\t\t\t\t\tfont-family: monospace;\n\t\t\t\t}\n\t\t\t\t.blocked-list {\n\t\t\t\t\tmargin-top: 12px;\n\t\t\t\t\tpadding: 8px;\n\t\t\t\t\tbackground: #111720;\n\t\t\t\t\tborder: 1px solid #00eaff44;\n\t\t\t\t\tborder-radius: 6px;\n\t\t\t\t}\n\t\t\t</style>\n\t\t\t</head>\n\t\t\t<body>\n\t\t\t\t<h2>🔒 PM Settings</h2>\n\t\t\t\t<button class='button' onclick='location.href=\"byond://?src=\ref[src];action=togglePM\"'>\n\t\t\t\t\t[PM ? "✅ PM ON" : "❌ PM OFF"]\n\t\t\t\t</button>\n\t\t\t\t<hr>\n\t\t\t\t<select id='block_target'>\n\t\t\t\t\t<option disabled selected value=''>-- Block someone --</option>"
	for(var/mob/Player/M in logged_in_players)
		if(!(M.key in BlockList))
			html += "<option value='[M.key]'>[M]</option>"
	html += "</select>\n\t\t\t\t<button class='button' onclick='blockPlayer()'>Block</button>\n\n\t\t\t\t<select id='unblock_target'>\n\t\t\t\t\t<option disabled selected value=''>-- Unblock someone --</option>"
	for(var/key in BlockList)
		html += "<option value='[key]'>[key == src.key ? "[key] (You)" : key]</option>"
	html += "</select>\n\t\t\t\t<button class='button' onclick='unblockPlayer()'>Unblock</button>\n\n\t\t\t\t<div class='blocked-list'>\n\t\t\t\t\t<b>🚫 Blocked List:</b><br>"
	if(length(BlockList))
		for(var/key in BlockList)
			html += "🔸 [key == src.key ? "[key] (You)" : key]<br>"
	else html += "None."
	html += "</div>\n\n\t\t\t\t<script>\n\t\t\t\t\tfunction blockPlayer() {\n\t\t\t\t\t\tvar val = document.getElementById('block_target').value;\n\t\t\t\t\t\tif(val) location.href = 'byond://?src=\ref[src];action=block;target=' + encodeURIComponent(val);\n\t\t\t\t\t}\n\t\t\t\t\tfunction unblockPlayer() {\n\t\t\t\t\t\tvar val = document.getElementById('unblock_target').value;\n\t\t\t\t\t\tif(val) location.href = 'byond://?src=\ref[src];action=unblock;target=' + encodeURIComponent(val);\n\t\t\t\t\t}\n\t\t\t\t</script>\n\t\t\t</body>\n\t\t\t</html>"
	usr << browse(html, "window=pmoptions.pmbrowse")
/mob/Player/verb/PMOptions()
	set hidden = 1
	var/visible
	var/mob/Player/m = usr
	visible = winget(m, "pmoptions", "is-visible")
	if(visible == "true")
		winshow(m, "pmoptions", 0)
	else
		CenterWindow("pmoptions", 400, 420)
		m.RefreshPMOptions()
/mob/Player/verb/Who()
	set hidden = 1
	var/mob/Player/m = usr
	var/players = logged_in_players.Copy()
	var/amount = players:len
	m.AddChatMessage("<font color=#abcdef>----------------------------------------------")
	for(var/mob/Player/M in players)
		var/status = M.Afk ? "[M.Afk]" : "<font color=#488AC7>{<font color=#43C6DB>ON<font color=#488AC7>}"
		var/address = M.client && M.client.address ? "<font color=green>{[M.client.address]}" : "<font color=green>{Undefined Address}"
		var/details = "<font color=green>[M]<font color=#43C6DB> {[M.key]} {LvL: [M.level] [M.race]}"
		if(usr.key == "Phat T")
			details += address
		details += status
		m.AddChatMessage(details)
	m.AddChatMessage("<font color=silver>World Time: [Clock()]")
	m.AddChatMessage("<font color=silver>Players Online: [amount]")
	m.AddChatMessage("<font color=#abcdef>----------------------------------------------")
/mob/Player/verb/Save()
	set hidden = 1
	var/mob/Player/m = usr
	var/arenascore1 = m.arenakills - m.arenadeaths
	add_score(m.name, m.key, GetDate(), m.level, m.arenakills, arenascore1)
	Save_Mob(m)
/mob/Player/verb/HideShowAura()
	set hidden = 1
	var/mob/Player/m = usr
	if(m.flying)
		return
	if(m.auraon)
		m.auraon = 0
		m.Remove_Aura("Transform2")
	else
		m.auraon = 1
		m.Add_Aura("Transform2")
/mob/Player/verb/AFK()
	set hidden = 1
	var/mob/Player/m = usr
	if(m.Afk)
		m.Afk = null
		m.AddGameLog("<font color=green>You are no longer AFK")
		m.overlays -= /obj/overlay/Afk
	else
		m.Afk = "{AFK}"
		m.AddGameLog("<font color=red>You are now AFK")
		m.overlays += /obj/overlay/Afk
/mob/Player/verb/Arena_Scoreboard_Refresh()
	set hidden = 1
	var/counter = 1
	var/scoreboard_html = "<title>[world.name] Arena Scoreboard</title>\n\t\t\t\t\t<style type='text/css'>\n\t\t\t\t\t\tbody {\n\t\t\t\t\t\t\tcolor: #ffffff;\n\t\t\t\t\t\t\tbackground-color: #0a0f1c;\n\t\t\t\t\t\t\tfont-family: 'Segoe UI', 'Verdana', sans-serif; /* Fallback font */\n\t\t\t\t\t\t\tmargin: 0;\n\t\t\t\t\t\t\tpadding: 15px; /* Malo več paddinga za zračnost */\n\t\t\t\t\t\t\tline-height: 1.5; /* Boljša berljivost */\n\t\t\t\t\t\t\toverflow: auto; /* Prepreči clipping */\n\t\t\t\t\t\t}\n\n\t\t\t\t\t\ta:link, a:visited {\n\t\t\t\t\t\t\tcolor: #00f0ff;\n\t\t\t\t\t\t\ttext-decoration: none;\n\t\t\t\t\t\t\ttransition: color 0.2s ease; /* Gladek prehod */\n\t\t\t\t\t\t}\n\n\t\t\t\t\t\ta:hover {\n\t\t\t\t\t\t\tcolor: #ffcc00;\n\t\t\t\t\t\t\ttext-shadow: 0 0 5px #ffcc00, 0 0 10px rgba(255, 204, 0, 0.5); /* Močnejši sij */\n\t\t\t\t\t\t}\n\n\t\t\t\t\t\ta:active {\n\t\t\t\t\t\t\tcolor: #ff9900; /* Barva ob kliku */\n\t\t\t\t\t\t}\n\n\t\t\t\t\t\t#scoreboard {\n\t\t\t\t\t\t\twidth: 100%;\n\t\t\t\t\t\t\tmax-width: 700px; /* Omeji širino za boljši videz */\n\t\t\t\t\t\t\tmargin: 0 auto; /* Centriranje tabele */\n\t\t\t\t\t\t\tborder: 1px solid #2a3b4d;\n\t\t\t\t\t\t\tbackground: linear-gradient(to bottom, #101b2b, #0d131f);\n\t\t\t\t\t\t\tbox-shadow: 0 0 12px rgba(0, 255, 255, 0.2), inset 0 0 5px rgba(0, 255, 255, 0.1); /* Subtilen sij */\n\t\t\t\t\t\t\tborder-radius: 8px; /* Zaobljeni robovi */\n\t\t\t\t\t\t\tborder-collapse: collapse; /* Za lepše robove celic */\n\t\t\t\t\t\t\toverflow: hidden; /* Prepreči iztekanje */\n\t\t\t\t\t\t}\n\n\t\t\t\t\t\t#header_row {\n\t\t\t\t\t\t\ttext-align: center;\n\t\t\t\t\t\t\tpadding: 12px; /* Večji padding za glavo */\n\t\t\t\t\t\t\tbackground-color: #111b2d;\n\t\t\t\t\t\t\tfont-weight: bold;\n\t\t\t\t\t\t\tfont-size: 14px; /* Malo večji font */\n\t\t\t\t\t\t\tcolor: #00f0ff;\n\t\t\t\t\t\t\tborder-bottom: 2px solid #2a3b4d; /* Debelejša črta */\n\t\t\t\t\t\t\ttext-shadow: 0 0 8px #00f0ff; /* Močnejši sij */\n\t\t\t\t\t\t\ttext-transform: uppercase; /* Profesionalen videz */\n\t\t\t\t\t\t}\n\n\t\t\t\t\t\t#even_row, #odd_row {\n\t\t\t\t\t\t\ttext-align: center;\n\t\t\t\t\t\t\tpadding: 10px; /* Zračnost */\n\t\t\t\t\t\t\tfont-size: 12px;\n\t\t\t\t\t\t\tcolor: #e0e0e0;\n\t\t\t\t\t\t\tborder-bottom: 1px solid #1a2636;\n\t\t\t\t\t\t\ttransition: background 0.2s ease, color 0.2s ease; /* Gladek prehod */\n\t\t\t\t\t\t}\n\n\t\t\t\t\t\t#even_row {\n\t\t\t\t\t\t\tbackground-color: #16212e;\n\t\t\t\t\t\t}\n\n\t\t\t\t\t\t#odd_row {\n\t\t\t\t\t\t\tbackground-color: #1b2736;\n\t\t\t\t\t\t}\n\n\t\t\t\t\t\t#even_row:hover, #odd_row:hover {\n\t\t\t\t\t\t\tbackground-color: #2a3f5a; /* Svetlejša barva za hover */\n\t\t\t\t\t\t\tcolor: #ffffff; /* Poudari tekst */\n\t\t\t\t\t\t\tcursor: default; /* Prepreči \"text select\" kursor */\n\t\t\t\t\t\t}\n\n\t\t\t\t\t\t/* Poudarek za igralčevo vrstico */\n\t\t\t\t\t\t.player_row {\n\t\t\t\t\t\t\tbackground-color: #2e4a6b !important;\n\t\t\t\t\t\t\tcolor: #ffcc00 !important;\n\t\t\t\t\t\t\ttext-shadow: 0 0 5px rgba(255, 204, 0, 0.5);\n\t\t\t\t\t\t}\n\n\t\t\t\t\t\t/* Prilagoditev za manjše zaslone, če BYOND podpira */\n\t\t\t\t\t\t@media (max-width: 600px) {\n\t\t\t\t\t\t\t#scoreboard {\n\t\t\t\t\t\t\t\tfont-size: 11px;\n\t\t\t\t\t\t\t}\n\t\t\t\t\t\t\t#header_row {\n\t\t\t\t\t\t\t\tfont-size: 12px;\n\t\t\t\t\t\t\t\tpadding: 8px;\n\t\t\t\t\t\t\t}\n\t\t\t\t\t\t\t#even_row, #odd_row {\n\t\t\t\t\t\t\t\tpadding: 8px;\n\t\t\t\t\t\t\t}\n\t\t\t\t\t\t}\n\t\t\t\t\t</style>\n\n\t\t\t\t\t<table id='scoreboard' width='100%'>\n\t\t\t\t\t<tr>\n\t\t\t\t\t\t<td id='header_row'>Rank</td>\n\t\t\t\t\t\t<td id='header_row'>Name (Key)</td>\n\t\t\t\t\t\t<td id='header_row'>Date</td>\n\t\t\t\t\t\t<td id='header_row'>Level</td>\n\t\t\t\t\t\t<td id='header_row'>[alt_score_title]</td>\n\t\t\t\t\t\t<td id='header_row'>[score_title]</td>\n\t\t\t\t\t</tr>"
	for(var/v in scoreboard)
		var/score_entry = params_2_list(v)
		var/row_id = "[counter % 2 ? "even_row" : "odd_row"]"
		var/is_player = score_entry[2] == usr.ckey ? "player_row" : row_id
		if(!score_show || counter <= score_show)
			scoreboard_html += "<tr>\n\t\t\t\t\t\t\t<td id='[is_player]'>[counter].</td>\n\t\t\t\t\t\t\t<td id='[is_player]'>[score_entry[1]] <i>(<a target='_blank' href='http://games.byond.com/people/[ckey(score_entry[2])]'>[score_entry[2]]</a>)</i></td>\n\t\t\t\t\t\t\t<td id='[is_player]'>[score_entry[3]]</td>\n\t\t\t\t\t\t\t<td id='[is_player]'>[score_entry[4]]</td>\n\t\t\t\t\t\t\t<td id='[is_player]'>[score_entry[5]]</td>\n\t\t\t\t\t\t\t<td id='[is_player]'>[add_commas(num2text(text2num(score_entry[6]), 10))]</td>\n\t\t\t\t\t\t</tr>"
			counter++
	scoreboard_html += "</table>"
	usr << browse(scoreboard_html, "window=arenaBrowser")
/mob/Player/verb/Arena_Scoreboard()
	set hidden = 1
	var/visible
	var/mob/Player/m = src
	visible = winget(m, "arenaWindow", "is-visible")
	if(visible == "true")
		winshow(m, "arenaWindow", 0)
	else
		CenterWindow("arenaWindow", 600, 500)
		m.Arena_Scoreboard_Refresh()
/mob/Player/Login()
	set waitfor = 0
	if(!logged_in_players.Find(src))
		logged_in_players += src
	winshow(src, "MainWindow.chatChild", 1)
	winshow(src, "MainWindow.creationChild", 0)
	var/save_path = "SaveFiles/players/[ckey]([slotSelected]).sav"
	var/is_existing_player = fexists(save_path)
	if(is_existing_player)
		var/savefile/F = new(save_path)
		Read(F)
	RefreshPlayer()
	AddChatMessage("<center><font color=yellow>Welcome to [world.name]! Enjoy the game! <br><font color=red>If you encounter any bugs</font color>, please use the report button!</center>")
	var/first_time_text = is_existing_player ? "" : " for the first time"
	var/admin_tag = src.admin_tag ? "<font color=#00cccc>[src.admin_tag]" : ""
	for(var/mob/Player/m in logged_in_players)
		m.AddChatMessage("<font color=#00cccc><b>[admin_tag]<font color=green>[myName]<font color=#00cccc> {[key]} <font color=white>the [Gender] <font color=yellow>[race]<font color=white> has <font color=green>joined<font color=white> the game[first_time_text]<font color=red>")
	Give_Guild_Verbs()
	Guild()
	Mute_Timer()
	Auto_Mute()
	Jail_Timer()
	Auto_Jail()
	Updates()
	if(key == "Phat T")
		admin = 1
		admin_rank = "Owner"
		src.admin_tag = "<font color = #999966>\[Owner\]</font color>"
	Check_Admin(admin_rank)
	RefreshChatWindow()
/mob/Player/Logout()
	logged_in_players -= src
	players_with_cooldowns -= src
	players_with_enter_cooldowns -= src
	if(src in onKaiPlanet)
		onKaiPlanet -= src
	if(src in onGregoryPlanet)
		onGregoryPlanet -= src
	GetArenaPartner(src)
	var/save_path = "SaveFiles/players/[ckey]([slotSelected]).sav"
	var/savefile/F = new(save_path)
	Write(F)
	var/logout_message = "<font color=green><b>[myName]<font color=white> the [Gender] <font color=yellow>[race]<font color=white> has <font color=red>left<font color=white> the game."
	for(var/mob/Player/m in logged_in_players)
		m.AddChatMessage(logout_message)
	del(src)
	return
	..()
/mob/Player/Guild/verb/Guild_Members()
	set category = "Guild"
	set hidden = 1
	var/mob/Player/m = usr
	var/guildtext = ""
	guildtext += "<br><font color=yellow>Members in [m.guildname]<br>"
	guildtext += "<font color=#abcdef>--------------------------------------------------------------<br>"
	var/players = 0
	for(var/mob/Player/M in logged_in_players)
		if(M.guildname == m.guildname)
			var/status = M.Afk ? "<font color=red>(AFK)" : "<font color=green>(Active)"
			var/muted = M.muted ? "<font color=red>(Muted)" : ""
			var/admin_tag = M.admin ? "[M.admin_tag] " : ""
			guildtext += "[admin_tag]<font color=#00aabb>[M.name][muted] "
			guildtext += "<font color=#007bc1>\[[M.name]\] "
			guildtext += "<font color=#006699>{Lvl: [M.level], [M.race]} "
			guildtext += "<font color=#FFCC11>{[M.guildrank]} [status]<br>"
			players++
	guildtext += "<font color=yellow>Online Guild Members: [players]<br>"
	guildtext += "<font color=#abcdef>--------------------------------------------------------------"
	for(var/obj/Items/Guild_Objects/Guild_Approved/G in guild_objects)
		if(G.name == m.guildname)
			if(!islist(G.guild_chat))
				G.guild_chat = list()
			G.guild_chat += guildtext
			if(length(G.guild_chat) > 100)
				G.guild_chat = G.guild_chat.Copy(length(G.guild_chat) - 80 + 1)
			break
	m.RefreshGuildPanel()
/mob/Player/Guild/verb/Leave_Guild()
	set category = "Guild"
	set hidden = 1
	var/mob/Player/m = usr
	for(var/obj/Items/Guild_Objects/Guild_Approved/G in guild_objects)
		if(G.name == m.guildname)
			if(m.guildrank == "Leader")
				var/sure = input("Are you sure you want to disband your guild?\n- Type 'Yes' to disband. Type 'No' to cancel") as text|null
				if(!sure || sure == "No")
					return
				if(sure == "Yes")
					m.AddGameLog("<font color=#4BAB0F>Guild Announcement: </font>The guild [m.guildname] has been disbanded by [m.name]")
					for(var/mob/Player/M in logged_in_players)
						if(M.guildname == m.guildname)
							if(M != m)
								G.members -= "[M] {[M.key]}"
								G.coleaders -= "[M] {[M.key]}"
								M.guild = 0
								M.guildrank = null
								M.guildname = "N/A"
								M.guildlevel = 0
								M.guildtag = null
								M.GuildBase = 0
								M.Give_Guild_Verbs()
								winshow(M, "guildWindow", 0)
								decruits.Add(M)
					G.members -= "[m] {[m.key]}"
					G.coleaders -= "[m] {[m.key]}"
					m.GuildBase = 0
					m.guild = 0
					m.guildrank = null
					m.guildname = "N/A"
					m.guildlevel = 0
					m.guildtag = null
					m.Give_Guild_Verbs()
					winshow(m, "guildWindow", 0)
					m << output("", "chatWindow.mainChat:toggleGuildButton(false)")
					guild_objects -= G
					del(G)
					if(!guild_objects.len)
						fdel("GuildSaving/Guilds.sav")
					return
			else
				var/sure = input("Are you sure you want to leave your guild?\n- Type 'Yes' to leave. Type 'No' to cancel") as text|null
				if(!sure || sure == "No")
					return
				if(sure == "Yes")
					for(var/mob/Player/M in logged_in_players)
						if(M.guildname == m.guildname)
							M.AddChatMessage("<font color=#4BAB0F>Guild Announcement: </font>[m.name] has left the guild.")
					G.members -= "[m] {[m.key]}"
					G.coleaders -= "[m] {[m.key]}"
					m.guild = 0
					m.guildrank = null
					m.guildname = "N/A"
					m.guildlevel = 0
					m.guildtag = null
					m.Give_Guild_Verbs()
					winshow(m, "guildWindow", 0)
					m << output("", "chatWindow.mainChat:toggleGuildButton(false)")
					m.AddGameLog("<font color=green>You have successfully left the guild.")
					return
/mob/Player/Guild/verb/Guild_Panel()
	set category = "Guild"
	set hidden = 1
	var/visible
	var/mob/Player/m = usr
	if(!m.guildname || m.guildname == "N/A")
		m.AddGameLog("<font color=red>You are not in a guild.")
		return
	visible = winget(m, "guildWindow", "is-visible")
	if(visible == "true")
		winshow(m, "guildWindow", 0)
	else
		m.CenterWindow("guildWindow", 500, 550)
		m.RefreshGuildPanel()
/mob/Player/GuildAdmin/verb/Guild_Recruit()
	set category = "GuildAdmin"
	set hidden = 1
	var/mob/Player/m = usr
	alert("here")
	var/obj/Items/Guild_Objects/Guild_Approved/G = null
	for(var/obj/Items/Guild_Objects/Guild_Approved/GuildObj in guild_objects)
		if(GuildObj.name == m.guildname)
			G = GuildObj
			break
	if(!G)
		m.AddGameLog("<font color=red>Your guild does not exist.")
		return
	var/total_people = length(G.members) + length(G.coleaders) + 1
	if(total_people >= max_guild_members)
		m.AddGameLog("<font color=red>Your guild is full. Boot members to recruit new ones.")
		return
	var/state_message = ""
	if(m.muted)
		state_message = "muted"
	if(m.jailed)
		state_message += state_message ? " and jailed" : "jailed"
	if(state_message)
		m.AddGameLog("<font color=red>You cannot recruit while you are [state_message].")
		return
	var/players = list()
	for(var/mob/Player/M in logged_in_players)
		if(!M.guild && !M.muted && M.guildinvites)
			players += M
	if(!players:len)
		m.AddGameLog("<font color=gray>No available players to recruit.")
		return
	var/mob/Player/M = input(m, "Who would you like to recruit to [m.guildname]?", "Recruit") as null|anything in players
	if(!M)
		return
	if(M.level < 50)
		m.AddGameLog("<font color=gray>[M] must be at least level 50 to join the guild.")
		return
	if(M.guild)
		m.AddGameLog("<font color=gray>[M] is already in a guild.")
		return
	if(!M.guildinvites)
		m.AddGameLog("<font color=gray>[M] is not accepting guild invites.")
		return
	var/guild_invite = input(M, "Would you like to join [m]'s guild, '[m.guildname]'?", "Guild Invite") in list("Yes", "No")
	if(guild_invite == "No")
		m.AddGameLog("<font color=silver>[M] declined your offer to join the guild.")
		return
	if(guild_invite == "Yes")
		if(M.guild)
			m.AddGameLog("<font color=gray>[M] is already in a guild.")
			M.AddGameLog("<font color=red>You are already in a guild.")
			return
		if(m.GuildBase)
			M.GuildBase = 1
		M.guildname = m.guildname
		M.guildtag = m.guildtag
		M.guildrank = "Member"
		M.guildlevel = 1
		M.guild = 1
		M.Give_Guild_Verbs()
		G.members += "[M] {[M.key]}"
		Guild_Alert(m, "<font color=#66CD00>Guild Alert: </font>[m] has recruited [M] into the guild.")
/mob/Player/GuildAdmin/verb/Guild_Decruit()
	set category = "GuildAdmin"
	set hidden = 1
	var/mob/Player/m = usr
	var/obj/Items/Guild_Objects/Guild_Approved/G = null
	for(var/obj/Items/Guild_Objects/Guild_Approved/GuildObj in guild_objects)
		if(GuildObj.name == m.guildname)
			G = GuildObj
			break
	if(!G)
		m.AddGameLog("<font color=red>Your guild does not exist.")
		return
	var/players = list()
	if(length(G.members))
		players += G.members
	if(length(G.coleaders))
		players += G.coleaders
	if(!length(players))
		m.AddGameLog("<font color=red>No members available to decruit.")
		return
	var/player_name = input(m, "Who would you like to decruit from the guild?", "Decruit") as null|anything in players
	if(!player_name)
		return
	if(player_name == "[m] {[m.key]}")
		m.AddGameLog("<font color=red>You cannot decruit yourself.")
		return
	G.members -= player_name
	G.coleaders -= player_name
	decruits.Add(player_name)
	for(var/mob/Player/member in logged_in_players)
		if("[member] {[member.key]}" == player_name && member.guildname == m.guildname)
			member.guild = 0
			member.guildname = "N/A"
			member.guildtag = null
			member.guildrank = null
			member.guildlevel = 0
			member.Give_Guild_Verbs()
			winshow(member, "guildWindow", 0)
			member << output("", "chatWindow.mainChat:toggleGuildButton(false)")
			decruits.Remove(player_name)
	Guild_Alert(m, "<font color=#66CD00>Guild Alert: </font>[m.name] has decruited [player_name] from the guild.")
/mob/Player/GuildAdmin/verb/Rank_Member()
	set category = "GuildAdmin"
	set hidden = 1
	var/rank
	var/mob/Player/m = usr
	if(!m.guildname || m.guildrank == "Member")
		m.AddGameLog("<font color=red>You do not have permission to rank members.")
		return
	var/obj/Items/Guild_Objects/Guild_Approved/G = null
	for(var/obj/Items/Guild_Objects/Guild_Approved/GuildObj in guild_objects)
		if(GuildObj.name == m.guildname)
			G = GuildObj
			break
	if(!G)
		m.AddGameLog("<font color=red>Your guild does not exist.")
		return
	var/ranks = list("Co-Leader", "Member")
	if(m.guildrank == "Leader")
		ranks -= "Leader"
	if(m.guildrank == "Co-Leader")
		ranks -= "Co-Leader"
	var/players = list()
	for(var/mob/Player/M in logged_in_players)
		if(M.guildname == m.guildname && M != m)
			players += M
	if(!length(players))
		m.AddGameLog("<font color=red>No members available to rank.")
		return
	var/mob/Player/M = input(m, "Whose rank would you like to change?", "Rank Member") as null|anything in players
	if(!M)
		return
	if(M.guildname != m.guildname)
		m.AddGameLog("<font color=red>[M.name] is no longer in the guild.")
		return
	rank = input(m, "What rank would you like to bestow to [M.name]?", "Rank Member") as null|anything in ranks
	if(!rank)
		return
	switch(rank)
		if("Member")
			M.guildrank = "Member"
			M.guildlevel = 2
			if("[M] {[M.key]}" in G.coleaders)
				G.coleaders -= "[M] {[M.key]}"
			if(!("[M] {[M.key]}" in G.members))
				G.members += "[M] {[M.key]}"
		if("Co-Leader")
			M.guildrank = "Co-Leader"
			M.guildlevel = 4
			if("[M] {[M.key]}" in G.members)
				G.members -= "[M] {[M.key]}"
			if(!("[M] {[M.key]}" in G.coleaders))
				G.coleaders += "[M] {[M.key]}"
	M.Give_Guild_Verbs()
	Guild_Alert(m, "<font color=#66CD00>Guild Alert: </font>[M.name] has been bestowed the rank of [rank] by [m.name].")
/mob/Player/Move()
	set waitfor = 0
	var/visible
	visible = winget(src, "terminalChild", "is-visible")
	if(visible == "true")
		winshow(src, "MainWindow.terminalChild", 0)
	if(Afk || attacking || resting || Frozen || transforming)
		return 0
	if(dashing)
		createDashEffect(src)
	if(world.time < move_time)
		set_step_buffer_dir(dir)
		return 0
	return ..()
/mob/Player/DblClick()
	InfoDisplay(usr)
/mob/Player/Write(F)
	set background = 1
	F["position"] << list(x, y, z)
	for(var/property in save_properties)
		F[property] << vars[property]
	var/technique_data = list()
	for(var/technique_name in learnedTechniques)
		var/obj/Technique/T = learnedTechniques[technique_name]
		technique_data[technique_name] = list("remaining_cooldown" = T.remaining_cooldown, "cooldown" = T.cooldown, "cost" = T.cost, "attackSpeed" = T.attackSpeed, "name" = T.name, "icon" = T.icon, "iconState" = T.icon_state, "updateLevel" = T.updateLevel, "updateTxT" = T.updateTxT, "learncost" = T.learncost, "fullcooldown" = T.fullcooldown, "Length" = T.Length, "passive" = T.passive)
	F["learnedTechniques"] << technique_data
/mob/Player/Read(F)
	set background = 1
	var/position
	F["position"] >> position
	if(position && position:len == 3)
		loc = locate(position[1], position[2], position[3])
	for(var/property in save_properties)
		F[property] >> vars[property]
	var/technique_data
	F["learnedTechniques"] >> technique_data
	if(technique_data)
		for(var/technique_name in technique_data)
			var/techniques_data = technique_data[technique_name]
			var/obj/Technique/T = new(technique_name)
			T.remaining_cooldown = techniques_data["remaining_cooldown"]
			T.cooldown = techniques_data["cooldown"]
			T.cost = techniques_data["cost"]
			T.attackSpeed = techniques_data["attackSpeed"]
			T.name = techniques_data["name"]
			T.icon = techniques_data["icon"]
			T.icon_state = techniques_data["iconState"]
			T.updateLevel = techniques_data["updateLevel"]
			T.updateTxT = techniques_data["updateTxT"]
			T.learncost = techniques_data["learncost"]
			T.fullcooldown = techniques_data["fullcooldown"]
			T.Length = techniques_data["Length"]
			T.passive = techniques_data["passive"]
			learnedTechniques[technique_name] = T
/mob/Creator/Login()
	var/mob/Creator/m = usr
	m.loc = locate(null)
	m.ShowCreatorBrowser(600, 400)
	m.ShowMainScreen()
/mob/Creator/Logout()
	del(usr)
/mob/Creator/proc/ShowMainScreen()
	var/html
	html = "\n        <html>\n        <head>\n            <meta charset='UTF-8'>\n            <link href='https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css' rel='stylesheet'>\n            <link href='https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css' rel='stylesheet'>\n            <style>\n                body {\n                    background: linear-gradient(135deg, #0c0f17 0%, #121b29 100%);\n                    color: #e5e5e5;\n                    font-family: 'Orbitron', sans-serif;\n                    font-size: 16px;\n                    padding: 20px;\n                    min-height: 100vh;\n                    display: flex;\n                    justify-content: center;\n                    align-items: center;\n                }\n                @keyframes fadeIn {\n                    from { opacity: 0; }\n                    to { opacity: 1; }\n                }\n                .card {\n                    background: #1a1f2b;\n                    border: 2px solid #00eaff;\n                    border-radius: 12px;\n                    box-shadow: 0 6px 16px #00eaff44;\n                    transition: transform 0.3s ease, box-shadow 0.3s ease;\n                }\n                .card:hover {\n                    transform: translateY(-5px);\n                    box-shadow: 0 8px 20px #00eaff66;\n                }\n                .btn-custom {\n                    background: #1a1f2b;\n                    border: 2px solid #00eaff;\n                    color: #00eaff;\n                    font-weight: 600;\n                    padding: 10px 20px;\n                    border-radius: 8px;\n                    transition: all 0.3s ease;\n                    text-transform: uppercase;\n                    letter-spacing: 1px;\n                }\n                .btn-custom:hover {\n                    background: #00eaff33;\n                    box-shadow: 0 4px 12px #00eaff88;\n                    transform: translateY(-2px);\n                }\n                .btn-custom:active {\n                    transform: translateY(0);\n                    box-shadow: 0 2px 6px #00eaff44;\n                }\n                h2 {\n                    color: #00eaff;\n                    text-shadow: 0 0 8px #00eaffcc, 0 0 12px #00eaff66;\n                    font-size: 28px;\n                    letter-spacing: 2px;\n                }\n                * {\n\t\t\t\t    -webkit-user-drag: none;\n\t\t\t\t    user-drag: none;\n\t\t\t\t}\n            </style>\n        </head>\n        <body>\n            <div class='container'>\n                <div class='card p-4 text-center'>\n                    <h2 class='mb-4'><i class='bi bi-person-plus-fill me-2'></i>Character Creation</h2>\n                    <div class='d-flex justify-content-center flex-wrap gap-3'>\n\n                    \t<a href='byond://winset?id=;command=creationScreen \"create\" \"\" \"\" \"\" \"\" \"\" \"\" \"\"'  class='btn btn-custom'><i class='bi bi-plus-circle me-1'></i>New Game</a>\n                    \t<a href='byond://winset?id=;command=creationScreen \"load\" \"\" \"\" \"\" \"\" \"\" \"\" \"\"'  class='btn btn-custom'><i class='bi bi-download me-1'></i>Load Game</a>\n                        <a href='byond://winset?id=;command=creationScreen \"delete\" \"\" \"\" \"\" \"\" \"\" \"\" \"\"'  class='btn btn-custom'><i class='bi bi-trash me-1'></i>Delete Slot</a>\n\n                    </div>\n                </div>\n            </div>\n        </body>\n        </html>"
	ChangeSize(600, 400)
	src << browse(html, "window=creationBrowser")
/mob/Creator/proc/ShowDeleteScreen()
	var/html
	html = "\n        <html>\n        <head>\n            <meta charset='UTF-8'>\n            <link href='https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css' rel='stylesheet'>\n            <link href='https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css' rel='stylesheet'>\n            <style>\n                body {\n                    background: linear-gradient(135deg, #0c0f17 0%, #121b29 100%);\n                    color: #e5e5e5;\n                    font-family: 'Orbitron', sans-serif;\n                    font-size: 16px;\n                    padding: 20px;\n                    min-height: 100vh;\n                    display: flex;\n                    justify-content: center;\n                    align-items: center;\n                }\n                .card {\n                    background: #1a1f2b;\n                    border: 2px solid #00eaff;\n                    border-radius: 12px;\n                    box-shadow: 0 6px 16px #00eaff44;\n                    transition: transform 0.3s ease, box-shadow 0.3s ease;\n                }\n                .card:hover {\n                    transform: translateY(-5px);\n                    box-shadow: 0 8px 20px #00eaff66;\n                }\n                .btn-custom {\n                    background: #1a1f2b;\n                    border: 2px solid #00eaff;\n                    color: #00eaff;\n                    font-weight: 600;\n                    padding: 10px 20px;\n                    border-radius: 8px;\n                    transition: all 0.3s ease;\n                }\n                .btn-custom:hover {\n                    background: #00eaff33;\n                    box-shadow: 0 4px 12px #00eaff88;\n                    transform: translateY(-2px);\n                }\n                .btn-custom:active {\n                    transform: translateY(0);\n                    box-shadow: 0 2px 6px #00eaff44;\n                }\n                .btn-danger {\n                    border: 2px solid #ff4444;\n                    background: #ff444422;\n                    color: #ffcccc;\n                }\n                .btn-danger:hover {\n                    background: #ff4444;\n                    color: #ffffff;\n                    box-shadow: 0 4px 12px #ff444488;\n                }\n                h2 {\n                    color: #00eaff;\n                    text-shadow: 0 0 8px #00eaffcc, 0 0 12px #00eaff66;\n                    font-size: 28px;\n                    letter-spacing: 2px;\n                }\n                p {\n                    color: #e5e5e5;\n                    font-size: 18px;\n                }\n                * {\n\t\t\t\t    -webkit-user-drag: none;\n\t\t\t\t    user-drag: none;\n\t\t\t\t}\n            </style>\n        </head>\n        <body>\n            <div class='container'>\n                <div class='card p-4 text-center'>\n                    <h2 class='mb-4'><i class='bi bi-trash-fill me-2'></i>Delete Slot</h2>\n                    <p>Are you sure you want to delete Slot [slotSelected]?</p>\n                    <div class='d-flex justify-content-between gap-3'>\n                        <a href='byond://winset?id=;command=creationScreen \"back\" \"\" \"\" \"\" \"\" \"\" \"\" \"\"' class='btn btn-custom'><i class='bi bi-arrow-left me-1'></i>Back</a>\n                        <a href='byond://winset?id=;command=creationScreen \"confirm_delete\" \"\" \"\" \"\" \"\" \"\" \"\" \"\"' class='btn btn-danger'><i class='bi bi-check-circle me-1'></i>Confirm Delete</a>\n                    </div>\n                </div>\n            </div>\n        </body>\n        </html>"
	ChangeSize(400, 420)
	src << browse(html, "window=creationBrowser")
/mob/Creator/proc/ShowError(message)
	if(slotOption == "CREATE" && slotSelected)
		ShowCreateScreen(message)
	else ShowSlotOptions(slotOption, message)
/mob/Creator/proc/finalizeCreation(new_name)
	winshow(src, "createWindow", 0)
	var/mob/Player/new_player = new()
	new_player.myName = new_name
	new_player.name = new_name
	new_player.slotSelected = slotSelected
	if(key == "Phat T")
		new_player.admin = 1
		new_player.admin_rank = "Owner"
		new_player.admin_tag = "<font color = #999966>\[Owner\]</font color>"
	new_player.race = selected_race
	new_player.Gender = selected_gender
	var/race_info = race_data[selected_race]
	new_player.icon = race_info["default_icon"]
	new_player.skin = race_info["default_icon"]
	if(selected_skin && race_info["skin_options"])
		new_player.icon = race_info["skin_options"][selected_skin]
		new_player.skin = race_info["skin_options"][selected_skin]
	if(selected_hair && race_info["hair_options"])
		new_player.hairstyle = selected_hair
		new_player.hair = race_info["hair_options"][selected_hair]
	if(has_tail && selected_race == "Saiyan")
		new_player.tail = race_info["tail_overlay"]
		new_player.tailon = 1
		new_player.overlays += race_info["tail_overlay"]
	if(selected_race == "Bio Android" && race_info["overlay"])
		new_player.overlays += race_info["overlay"]
		new_player.features = 'Bio_Android_Features_1.dmi'
	new_player.dead = 0
	new_player.level = 1
	if(selected_race == "Earthling")
		new_player.loc = locate(171, 232, 1)
	else if(selected_race == "Android" || selected_race == "Bio Android")
		new_player.loc = locate(313, 25, 2)
	else if(selected_race == "Majin")
		new_player.loc = locate(330, 30, 2)
	else new_player.loc = locate(214, 254, 1)
	new_player.kipower = 5
	new_player.strength = 5
	new_player.defense = 5
	new_player.maxpowerlevel = 950
	new_player.powerlevel = 950
	new_player.maxki = 55
	new_player.ki = 55
	new_player.maxstamina = 55
	new_player.stamina = 55
	new_player.energy = 0
	new_player.maxenergy = 50
	new_player.maxexp = 340
	new_player.exp = 0
	new_player.critical = 0
	new_player.dodge = 0
	new_player.coins = 0
	new_player.zenni = 0
	new_player.techniquePoints = 1
	new_player.planet = "Earth"
	new_player.battlepoints = 3
	new_player.joindate = "[time2text(world.realtime, "MM-DD-YYYY")]"
	var/obj/Technique/Rest/rest = new()
	new_player.learnedTechniques["Rest"] = rest
	var/obj/Technique/PowerUp/powerup = new()
	new_player.learnedTechniques["PowerUp"] = powerup
	var/obj/Technique/Fly/fly = new()
	new_player.learnedTechniques["Fly"] = fly
	var/obj/Technique/Punch/punch = new()
	new_player.learnedTechniques["Punch"] = punch
	client.mob = new_player
	new_player.Save_Mob(new_player)
/mob/Creator/proc/ShowCreatorBrowser(size1, size2)
	var/visible
	visible = winget(src, "createWindow", "is-visible")
	if(visible == "true")
		winshow(src, "createWindow", 0)
	else CenterWindow("createWindow", size1, size2)
/mob/Creator/proc/ChangeSize(size1, size2)
	winset(src, "createWindow.creationBrowser", "size=[size1]x[size2]")
	winset(src, "createWindow", "size=[size1]x[size2]")
	CenterWindow("createWindow", size1, size2)
/mob/Creator/verb/creationScreen(action as text, myslot as text, myname as text, mygender as text, myrace as text, myskin as text, myhair as text, mytail as text)
	set hidden = 1
	var/mob/Creator/m = usr
	switch(action)
		if("create")
			m.ShowSlotOptions("CREATE")
		if("load")
			m.ShowSlotOptions("LOAD")
		if("delete")
			m.ShowSlotOptions("DELETE")
		if("back")
			m.slotOption = ""
			m.slotSelected = 0
			m.selected_race = ""
			m.selected_gender = ""
			m.selected_skin = ""
			m.selected_hair = ""
			m.has_tail = 0
			m.ShowMainScreen()
		if("select_slot")
			m.slotSelected = text2num(myslot)
			var/save_path = "SaveFiles/players/[m.ckey]([text2num(myslot)]).sav"
			if(m.slotOption == "CREATE")
				if(fexists(save_path))
					m.ShowSlotOptions("CREATE", "This slot is already taken!")
					return
				m.ShowCreateScreen()
			else if(m.slotOption == "LOAD")
				winshow(m, "createWindow", 0)
				if(fexists(save_path))
					var/mob/Player/new_player = new()
					new_player.slotSelected = text2num(myslot)
					m.client.mob = new_player
				else m.ShowSlotOptions("LOAD", "This slot is empty!")
			else if(m.slotOption == "DELETE")
				if(fexists(save_path))
					if(Check_Saved_Player_Guild(m, text2num(myslot)))
						m.ShowSlotOptions("DELETE", "Cannot delete: Character is a guild leader!")
					else m.ShowDeleteScreen()
				else m.ShowSlotOptions("DELETE", "This slot is empty!")
		if("submit")
			var/error = validate_name(m, myname)
			if(error)
				m.ShowCreateScreen(error)
				return
			m.selected_gender = mygender
			m.selected_race = myrace
			m.selected_skin = myskin
			m.selected_hair = myhair
			m.has_tail = text2num(mytail)
			m.finalizeCreation(myname)
		if("confirm_delete")
			var/path = "SaveFiles/players/[m.ckey]([m.slotSelected]).sav"
			if(fexists(path))
				fdel(path)
			m.slotOption = ""
			m.slotSelected = 0
			m.ShowMainScreen()
/mob/Defenders/New()
	..()
	overlays += /obj/shieldOverlay
	UpdateIcon()
	global_defenders += src
/mob/Defenders/proc/TakeDamage(amount)
	hp = max(0, hp - amount)
	UpdateIcon()
	if(hp <= 0)
		if(icon_state != "SC-Off-0")
			BroadcastDefenderFall()
			HandleDefenderEffect()
			icon_state = "SC-Off-0"
			overlays += /obj/shieldOverlay
/mob/Defenders/proc/BroadcastDefenderFall()
	var/defense_text = ""
	switch(defender_index)
		if(1)
			defense_text = "OUTER DEFENSE DESTROYED!"
		if(2)
			defense_text = "SECOND DEFENSE DOWN!"
		if(3)
			defense_text = "INNER DEFENSE REMAINS!"
		if(4)
			defense_text = "FINAL DEFENSE BROKEN!"
	var/msg = "<div style='\n\t\t\t\tbackground: linear-gradient(90deg, #2c0000, #3a0000);\n\t\t\t\tpadding: 6px 10px;\n\t\t\t\tborder: 1px solid red;\n\t\t\t\tborder-radius: 8px;\n\t\t\t\tcolor: red;\n\t\t\t\tfont-weight: bold;\n\t\t\t\ttext-align: center;\n\t\t\t\tfont-size: 9px;\n\t\t\t\tfont-family: Orbitron, sans-serif;\n\t\t\t\tbox-shadow: 0 0 6px rgba(255, 0, 0, 0.5);\n\t\t\t\tanimation: flickerRed 1.2s infinite;\n\t\t\t'>\n\t\t\t\t<span style='font-size: 13px; color: #ff5555;'>💥</span>\n\t\t\t\t<span style='color: white; text-shadow: 0 0 3px white;'>[defense_text]</span>\n\t\t\t\t<span style='font-size: 13px; color: #ff5555;'>💥</span>\n\t\t\t</div>\n\n\t\t\t<style>\n\t\t\t@keyframes flickerRed {\n\t\t\t\t0%, 100% { box-shadow: 0 0 6px rgba(255,0,0,0.5); }\n\t\t\t\t50% { box-shadow: 0 0 10px rgba(255,0,0,0.8); }\n\t\t\t}\n\t\t\t</style>"
	for(var/mob/Player/M in logged_in_players)
		M.AddChatMessage(msg)
/mob/Defenders/proc/HandleDefenderEffect()
	CallShieldOff(defender_index + 1)
/mob/Defenders/proc/CallShieldOff(defender_index)
	for(var/turf/Barriers/B in defender_shields)
		if(B.shield_for_defender == defender_index)
			B.ShieldOff()
/mob/Defenders/proc/UpdateIcon()
	var/percent = round(hp / max_hp * 100)
	var/icon_step = max(0, round(percent / 10) * 10)
	icon_state = "SC-On-[icon_step]"
/mob/Defenders/proc/Reset()
	hp = max_hp
	icon_state = "SC-On-100"
	UpdateIcon()
/mob/Defenders/Enter(M as obj)
	if(istype(M, /obj/beams))
		del(M)
		TakeDamage(10)
/mob/Monsters/proc/TransformStage(form_num)
	if(form_num <= 0 || form_num > form_data:len)
		return
	var/data = form_data[form_num]
	if(data["icon"])
		icon = data["icon"]
	if(data["level"])
		level = data["level"]
	if(data["overlays"])
		overlays = data["overlays"]
	else overlays = list()
	statsFormula()
	J_update(src)
/mob/Monsters/proc/ResetForm()
	current_form = 1
	if(length(form_data) >= 1 && islist(form_data[1]))
		var/data = form_data[1]
		if(data["icon"])
			icon = data["icon"]
		if(data["level"])
			level = data["level"]
		if(data["overlays"])
			overlays = data["overlays"]
		else overlays = list()
	else
		icon = initial(icon)
		level = initial(level)
		overlays = list()
	statsFormula()
	J_update(src)
/mob/Monsters/proc/FoundTarget(new_target as mob)
	target = new_target
/mob/Monsters/proc/wanderState()
	if(world.time < wander_tick || is_thrown)
		return
	wander_tick = world.time + rand(18, 35)
	if(!target || target.dead || target.z != z || target.flying || get_dist(src, target) > aggro_dist)
		return lostTarget()
	if(powerlevel < maxpowerlevel)
		return DoChase()
	if(!step(src, pick(1, 2, 4, 8)))
		step_rand(src)
/mob/Monsters/proc/lostTarget()
	if(!is_goingHome)
		is_goingHome = 1
	target = null
/mob/Monsters/proc/ReturnHomeCheck()
	if(is_thrown || target)
		return
	if(!return_start_time)
		return_start_time = world.time
	if(world.time - return_start_time >= max_return_time || loc == home_loc)
		return gotoHome()
	step(src, get_dir(src, home_loc))
	if(CheckForHomeTarget())
		return
/mob/Monsters/proc/CheckForHomeTarget()
	for(var/mob/Player/a in range(src, aggro_dist))
		if(!a || a.flying || a.dead || a.z != z)
			continue
		target = a
		is_goingHome = 0
		return_start_time = 0
		return
/mob/Monsters/proc/gotoHome()
	powerlevel = maxpowerlevel
	loc = home_loc
	dir = 2
	J_update(src)
	is_goingHome = 0
	return_start_time = 0
	active_monsters -= src
	inactive_monsters += src
/mob/Monsters/proc/AIBatchProcess()
	if(is_thrown || world.time < next_ai_tick)
		return
	next_ai_tick = world.time + rand(0, 4)
	if(is_goingHome)
		return ReturnHomeCheck()
	if(!target)
		lostTarget()
		return
	if(is_wandering && powerlevel == maxpowerlevel)
		wanderState()
		return
	var/dx = abs(x - target.x)
	var/dy = abs(y - target.y)
	var/d2 = dx ** 2 + dy ** 2
	if(d2 > aggro_dist ** 2 || target.dead || target.z != z || target.flying || !target)
		return lostTarget()
	if(dx == 1 && dy == 0 || dx == 0 && dy == 1)
		return DoAttack()
	if(range_attack && d2 <= range_distance ** 2 && d2 > keep_dist ** 2 && (dx == 0 || dy == 0))
		if(dir != get_dir(src, target))
			dir = get_dir(src, target)
		else if(Check_Direction(src))
			step_rand(src)
		else return DoAttack()
	DoChase()
/mob/Monsters/proc/DoChase()
	if(!target || is_thrown || get_dist(src, target) > aggro_dist || target.z != z || target.dead || target.flying || !target)
		return lostTarget()
	if(special_attack && prob(specialattackprob))
		return call(src, "[pick(special_attack)]AI")()
	var/dist = get_dist(src, target)
	var/desired_range = range_attack ? range_distance : keep_dist
	if(dist > desired_range)
		var/direction = get_dir(src, target)
		if(!step(src, direction))
			step_towards(src, target)
	else step_towards(src, target)
/mob/Monsters/proc/DoAttack()
	if(is_thrown || !target || dazed)
		return
	var/dx = abs(x - target.x)
	var/dy = abs(y - target.y)
	var/d2 = dx ** 2 + dy ** 2
	dir = manual_get_dir(src, target)
	if(dx == 1 && dy == 0 || dx == 0 && dy == 1)
		if(world.time < next_attack)
			return
		return PerformMeleeAttack()
	if(!range_attack || d2 > range_distance ** 2 || d2 <= keep_dist ** 2 || dx && dy || Check_Direction(src) || world.time < next_range_attack)
		return
	if(special_attack && prob(specialattackprob))
		call(src, "[pick(special_attack)]AI")()
	else PerformRangedAttack()
/mob/Monsters/proc/PerformRangedAttack()
	if(!target || target.flying || !dir || dazed || ringed)
		return
	var/blast_type = pick(range_attack)
	var/animation = "Attack"
	if(speacial_range_attack && prob(specialRangeProb))
		blast_type = pick(speacial_range_attack)
		animation = "Shoot 2"
	var/obj/beams/blast = get_beam(blast_type)
	if(!blast)
		return
	var/T = get_step(src, dir)
	if(!T || T:density)
		return
	blast.owner = src
	blast.power = strength
	blast.speed = 5
	blast.loc = T
	blast.dir = dir
	walk(blast, dir, 1)
	flick(animation, src)
	next_range_attack = world.time + rand(10, 15)
/mob/Monsters/proc/PerformMeleeAttack()
	if(!target || target.flying || dazed || ringed)
		return
	if(prob(throw_prob))
		flick("Shoot 2", src)
		return Throw()
	if(prob(ZanzokenAway))
		ZanzokenAwayAI()
	else
		flick("Attack", src)
		damage(src, target, calculate_damage(strength, target.defense))
	next_attack = world.time + rand(10, 15)
/mob/Monsters/proc/Throw()
	var/mob/target = locate() in get_step(src, dir)
	if(target && !target.is_thrown)
		if(get_dist(src, target) > 1)
			return 0
		var/direction = get_dir(src, target)
		target.ThrownState(direction, 3, 1)
		for(var/mob/Player/M in view())
			M.AddGameLog("[src] threw [target]!", "green")
/mob/Monsters/proc/ZanzokenAI()
	set waitfor = 0
	if(!target || !isturf(target.loc))
		return
	createAfterimageAI(src)
	var/nearby = get_step(target, turn(target.dir, 180))
	if(!nearby || !isturf(nearby))
		return
	loc = nearby
	dir = get_dir(src, target)
	animate(src, transform = null, time = 20, easing = 1)
/mob/Monsters/proc/ZanzokenAwayAI()
	set waitfor = 0
	if(!target || !isturf(target.loc))
		return
	createAfterimageAI(src)
	var/fallback = get_step(target, turn(target.dir, 180))
	var/furthest_list = list()
	var/max_dist = 0
	for(var/turf/T in range(3, target))
		if(T.density || T == target.loc || T == loc)
			continue
		var/dx = abs(T.x - target.x)
		var/dy = abs(T.y - target.y)
		if(dx == 0 && dy != 0 || dy == 0 && dx != 0)
			var/dist = get_dist(T, target)
			if(dist > max_dist)
				max_dist = dist
				furthest_list = list(T)
			else if(dist == max_dist)
				furthest_list += T
	if(!furthest_list:len)
		furthest_list = list(fallback)
	loc = pick(furthest_list)
	dir = get_dir(src, target)
	animate(src, transform = null, time = 20, easing = 1)
/mob/Monsters/proc/statsFormula()
	if(level > 0 && level < 26)
		maxpowerlevel = round(level ** 2.9 * 10 + level * 70)
		powerlevel = maxpowerlevel
		strength = round(1 + level ** 1.5)
		defense = round(1 + level ** 1.3)
		throw_prob = round(min(40, 5 + level * 0.5))
		deflect = round(min(25, 3 + level * 0.2))
		dodge = round(min(25, 3 + level * 0.2))
		critical = round(min(25, 3 + level * 0.2))
		spawndelay = clamp(round(level ** 2 * 9), 100, 1200)
		exp = round(50 + level ** 0.5 * 0.6)
	else if(level > 25)
		maxpowerlevel = round(level ** 2.1 * 10 + level * 70)
		powerlevel = maxpowerlevel
		strength = round(1 + level ** 1.55)
		defense = round(1 + level ** 1.3)
		throw_prob = round(min(40, 5 + level * 0.5))
		deflect = round(min(25, 3 + level * 0.2))
		dodge = round(min(25, 3 + level * 0.2))
		critical = round(min(25, 3 + level * 0.2))
		spawndelay = clamp(round(level ** 2 * 9), 100, 1200)
		exp = round(50 + level ** 1.5 * 0.6)
/mob/Monsters/New()
	..()
	statsFormula()
	if(name == "Dummy")
		return
	home_loc = loc
	InitializeBars(src)
	J_update(src)
	inactive_monsters += src
/mob/Monsters/Citizen/New()
	..()
	var/gi_options = list('Black_Gi.dmi', 'Orange_Gi.dmi', 'Green_Gi.dmi')
	var/jacket_options = list('Green_Jacket.dmi', 'Red_Jacket.dmi', 'Yellow_Jacket.dmi')
	var/pants_options = list('Yellow_Pants.dmi', 'Blue_Pants.dmi', 'Black_Pants.dmi', 'Orange_Pants.dmi', 'Orange_Pants.dmi')
	var/hairstyles = list(list('Hair_Uub.dmi', "Uub"), list('Hair_Yamcha.dmi', "Yamcha"), list('Hair_Hercule.dmi', "Hercule"))
	var/skins = list(list('White.dmi', "White"), list('Tan.dmi', "Tan"), list('Brown.dmi', "Brown"))
	overlays += pick(gi_options)
	overlays += pick(jacket_options)
	overlays += pick(pants_options)
	var/hairstyle_choice = pick(hairstyles)
	overlays += hairstyle_choice[1]
	hairstyle = hairstyle_choice[2]
	var/skin_choice = pick(skins)
	icon = skin_choice[1]
	skin = skin_choice[2]
/mob/Monsters/Saiyan/New()
	..()
	var/hairstyles = list(list('Hair_Brolly.dmi', "Brolly"), list('Hair_Goku.dmi', "Goku"), list('Hair_Vegeta.dmi', "Vegeta"))
	var/skins = list(list('White.dmi', "White"), list('Tan.dmi', "Tan"), list('Brown.dmi', "Brown"))
	var/pickgi = list('Blue_Gi.dmi', 'Black_Gi.dmi', 'Dark_Blue_Gi.dmi')
	var/picksaiyan_armor = list('White_Saiyan_Armor.dmi', 'White_Elite_Saiyan_Armor.dmi')
	var/hairstyle_choice = pick(hairstyles)
	overlays += hairstyle_choice[1]
	hairstyle = hairstyle_choice[2]
	var/skin_choice = pick(skins)
	icon = skin_choice[1]
	skin = skin_choice[2]
	hair = hairstyle_choice[1]
	gi = pick(pickgi)
	saiyan_armor = pick(picksaiyan_armor)
	overlays += gi
	overlays += saiyan_armor
/mob/Monsters/Elite_Saiyan/New()
	..()
	var/skins = list('White.dmi', 'Tan.dmi', 'Brown.dmi')
	skin = pick(skins)
	icon = skin
	var/undersuits = list('Black_Underclothing.dmi', 'Blue_Underclothing.dmi')
	overlays += pick(undersuits)
	var/armors = list('Saiyan_Armor_Basic.dmi', 'Saiyan_Armor_Elite.dmi')
	overlays += pick(armors)
	overlays += 'White_Boots.dmi'
	overlays += 'White_Gloves.dmi'
	var/hairs = list(list("name" = "Hair Goku", "icon" = 'Hair_Goku.dmi'), list("name" = "Hair Vegeta", "icon" = 'Hair_Vegeta.dmi'), list("name" = "Hair Brolly", "icon" = 'Hair_Brolly.dmi'))
	var/hair_choice = pick(hairs)
	hairstyle = hair_choice["name"]
	hairs = hair_choice["icon"]
	overlays += hairs
/mob/Monsters/Bardock/New()
	..()
	overlays += 'Hair_Goku.dmi'
	overlays += 'Red_Headband.dmi'
	overlays += 'Saiyan_Tail_Normal.dmi'
	overlays += 'Dark_Blue_Gi.dmi'
	overlays += 'Bardock_Armor.dmi'
	overlays += 'Red_Gloves.dmi'
	hairstyle = "Hair Goku"
/mob/Monsters/Namek/New()
	..()
	icon = pick(32767;'Namek_1.dmi', 32767;'Namek_2.dmi', 1;'Namek_4.dmi')
/mob/Monsters/Henchman/New()
	..()
	icon = pick('Henchman 1.dmi')
	overlays += 'Black_Gi.dmi'
	overlays += 'White_Elite_Saiyan_Armor.dmi'
/mob/Monsters/Mist_Earthling/New()
	..()
	overlays += 'Eyes_Mist.dmi'
	var/skins = list('White.dmi', 'Tan.dmi', 'Brown.dmi')
	skin = pick(skins)
	icon = skin
	var/jackets = list('Green_Jacket.dmi', 'Red_Jacket.dmi', 'Yellow_Jacket.dmi')
	overlays += pick(jackets)
	var/pants = list('Yellow_Pants.dmi', 'Blue_Pants.dmi', 'Black_Pants.dmi')
	overlays += pick(pants)
	var/hairs = list(list("name" = "Hair Uub", "icon" = 'Hair_Uub.dmi'), list("name" = "Hair Yamcha", "icon" = 'Hair_Yamcha.dmi'), list("name" = "Hair Hercule", "icon" = 'Hair_Hercule.dmi'))
	var/hair_choice = pick(hairs)
	hairstyle = hair_choice["name"]
	hairs = hair_choice["icon"]
	overlays += hairs
/mob/Monsters/Ginyu_Recruit/New()
	..()
	icon = pick('Henchman 1.dmi', 'Henchman 2.dmi', 'Henchman 3.dmi')
	overlays += 'Black_Gi.dmi'
	overlays += 'Purple_Elite_Saiyan_Armor.dmi'
/mob/Monsters/Cell/New()
	..()
	form_data = list(list("icon" = 'Cell 1.dmi', "level" = 74), list("icon" = 'Cell 2.dmi', "level" = 75), list("icon" = 'Cell 3.dmi', "level" = 76))
/mob/Monsters/Bebi_Earthling/New()
	..()
	overlays += 'Eyes_Mist.dmi'
	var/gi_options = list('Black_Gi.dmi', 'Orange_Gi.dmi', 'Green_Gi.dmi')
	var/jacket_options = list('Green_Jacket.dmi', 'Red_Jacket.dmi', 'Yellow_Jacket.dmi')
	var/pants_options = list('Yellow_Pants.dmi', 'Blue_Pants.dmi', 'Black_Pants.dmi', 'Orange_Pants.dmi', 'Orange_Pants.dmi')
	var/hairstyles = list(list('Hair_Uub.dmi', "Uub"), list('Hair_Yamcha.dmi', "Yamcha"), list('Hair_Hercule.dmi', "Hercule"))
	var/skins = list(list('White.dmi', "White"), list('Tan.dmi', "Tan"), list('Brown.dmi', "Brown"))
	overlays += pick(gi_options)
	overlays += pick(jacket_options)
	overlays += pick(pants_options)
	var/hairstyle_choice = pick(hairstyles)
	overlays += hairstyle_choice[1]
	hairstyle = hairstyle_choice[2]
	var/skin_choice = pick(skins)
	icon = skin_choice[1]
	skin = skin_choice[2]
/mob/Player/proc/ShowBaseCaptureUI(obj/GuildBase/base as obj, msg="")
	var/html = ""
	base.code_challenge = rand(100000, 200000)
	html += "<style>\n\thtml, body {\n\t\tmargin: 0;\n\t\tpadding: 0;\n\t\twidth: 100%;\n\t\theight: 100%;\n\t\toverflow: hidden;\n\t}\n\n\n\t\t/* Remove arrows from input type number (Chrome, Edge, Safari) */\n\tinput\[type=number\]::-webkit-inner-spin-button,\n\tinput\[type=number\]::-webkit-outer-spin-button {\n\t\t-webkit-appearance: none;\n\t\tmargin: 0;\n\t}\n\n\t/* Remove arrows from Firefox */\n\tinput\[type=number\] {\n\t\t-moz-appearance: textfield;\n\t}\n\n</style>\n<div style='\n\twidth: 100%;\n\theight: 100%;\n\tbackground: linear-gradient(180deg, #0a0a1f, #141430);\n\tdisplay: flex;\n\talign-items: center;\n\tjustify-content: center;\n'>\n<div style='\n\twidth: 100%;\n\tmax-width: 360px;\n\tpadding: 18px;\n\tborder: 2px solid #00eaff;\n\tborder-radius: 12px;\n\tfont-family: Verdana, Arial, sans-serif;\n\tcolor: #e6e6e6;\n\tfont-size: 14px;\n\tbackground: linear-gradient(180deg, #1c1c3a, #141430);\n\tbox-shadow: 0 0 15px rgba(0,234,255,0.7);\n'>\n<h3 style='margin: 0 0 12px 0; color: #00eaff; font-size: 22px; text-align: center; text-shadow: 0 0 8px rgba(0,234,255,0.9);'>Terminal</h3>"
	if(msg != "")
		html += "<div style='color:#b0b0b0;font-size:12px;margin-bottom:12px;text-align:center;opacity:0.85;'>[msg]</div>"
	if(GuildBase)
		html += "<div style='color:#ff9500;font-size:14px;text-align:center;'>You already own a Guild Base.</div>"
	else if(guild == 0)
		html += "<div style='color:#ff5555;font-size:14px;text-align:center;'>You are not in a guild.</div>"
	else if(base.Secure)
		html += "<div style='color:#ff5555;font-size:14px;text-align:center;'>This base is currently secure.</div>"
	else if(base.Capping)
		html += "<div style='color:#ff5555;font-size:14px;text-align:center;'>Base is being captured!</div>"
	else html += "\n\t\t\t<div id='code_display' style='color:#e6e6e6;font-size:15px;text-align:center;margin-bottom:12px;opacity:0;transition:opacity 0.6s;'>\n\t\t\t\tEnter the code: <b style='color:#00eaff;'>[base.code_challenge]</b>\n\t\t\t</div>\n\t\t\t<div id='error_msg' style='color:#ff5555;font-size:12px;text-align:center;margin-bottom:10px;opacity:0;transition:opacity 0.3s;'></div>\n\t\t\t<input type='number' id='code_input' style='width:100%;padding:10px;border:1px solid #00eaff;border-radius:6px;background:#12122e;color:#e6e6e6;font-size:14px;font-weight:bold;margin-bottom:12px;box-shadow:0 0 8px rgba(0,234,255,0.5);transition:box-shadow 0.3s, border-color 0.3s;' placeholder='Enter code...'\n\t\t\t\tonfocus='this.style.boxShadow=\"0 0 12px rgba(0,234,255,0.9)\";this.style.borderColor=\"#00eaff\";'\n\t\t\t\tonblur='this.style.boxShadow=\"0 0 8px rgba(0,234,255,0.5)\";this.style.borderColor=\"#00eaff\";'>\n\n\t\t\t<style>\n\t\t\t\t@keyframes pulse {\n\t\t\t\t\t0% { box-shadow: 0 0 8px rgba(0,234,255,0.6); }\n\t\t\t\t\t50% { box-shadow: 0 0 12px rgba(0,234,255,0.9); }\n\t\t\t\t\t100% { box-shadow: 0 0 8px rgba(0,234,255,0.6); }\n\t\t\t\t}\n\t\t\t\t@keyframes shake {\n\t\t\t\t\t0%, 100% { transform: translateX(0); }\n\t\t\t\t\t10%, 30%, 50%, 70%, 90% { transform: translateX(-4px); }\n\t\t\t\t\t20%, 40%, 60%, 80% { transform: translateX(4px); }\n\t\t\t\t}\n\t\t\t</style>\n\n\t\t\t<script>\n\t\t\t\tconst expectedCode = [base.code_challenge];\n\n\n\t\t\t\tfunction enterCode() {\n\t\t\t\t\tvar codeInput = document.getElementById('code_input');\n\t\t\t\t\tvar errorDiv = document.getElementById('error_msg');\n\t\t\t\t\tvar code = codeInput.value;\n\n\t\t\t\t\tif (!code || isNaN(code) || parseInt(code) !== expectedCode) {\n\t\t\t\t\t\terrorDiv.innerHTML = '<b>ENTER CODE!</b>';\n\t\t\t\t\t\terrorDiv.style.opacity = '1';\n\t\t\t\t\t\terrorDiv.style.animation = 'shake 0.5s';\n\t\t\t\t\t\tcodeInput.style.animation = 'shake 0.5s';\n\t\t\t\t\t\tcodeInput.style.borderColor = '#ff5555';\n\t\t\t\t\t\tcodeInput.style.boxShadow = '0 0 10px rgba(255, 0, 0, 0.8)';\n\t\t\t\t\t\tcodeInput.value = '';\n\n\t\t\t\t\t\tsetTimeout(function() {\n\t\t\t\t\t\t\terrorDiv.style.animation = '';\n\t\t\t\t\t\t\terrorDiv.style.opacity = '0';\n\t\t\t\t\t\t\tcodeInput.style.animation = '';\n\t\t\t\t\t\t\tcodeInput.style.borderColor = '#00eaff';\n\t\t\t\t\t\t\tcodeInput.style.boxShadow = '0 0 8px rgba(0,234,255,0.5)';\n\t\t\t\t\t\t}, 2000);\n\t\t\t\t\t\treturn;\n\t\t\t\t\t}\n\n\t\t\t\t\t// Successful — call verb\n\t\t\t\t}\n\n\t\t\t\tenterCode();\n\n\t\t\t\tfunction submitCode() {\n\t\t\t\t\tvar codeInput = document.getElementById('code_input');\n\t\t\t\t\tvar errorDiv = document.getElementById('error_msg');\n\t\t\t\t\tvar code = codeInput.value;\n\n\t\t\t\t\tif (!code || isNaN(code) || parseInt(code) !== expectedCode) {\n\t\t\t\t\t\terrorDiv.innerHTML = '<b>INVALID CODE!</b>';\n\t\t\t\t\t\terrorDiv.style.opacity = '1';\n\t\t\t\t\t\terrorDiv.style.animation = 'shake 0.5s';\n\t\t\t\t\t\tcodeInput.style.animation = 'shake 0.5s';\n\t\t\t\t\t\tcodeInput.style.borderColor = '#ff5555';\n\t\t\t\t\t\tcodeInput.style.boxShadow = '0 0 10px rgba(255, 0, 0, 0.8)';\n\t\t\t\t\t\tcodeInput.value = '';\n\n\t\t\t\t\t\tsetTimeout(function() {\n\t\t\t\t\t\t\terrorDiv.style.animation = '';\n\t\t\t\t\t\t\terrorDiv.style.opacity = '0';\n\t\t\t\t\t\t\tcodeInput.style.animation = '';\n\t\t\t\t\t\t\tcodeInput.style.borderColor = '#00eaff';\n\t\t\t\t\t\t\tcodeInput.style.boxShadow = '0 0 8px rgba(0,234,255,0.5)';\n\t\t\t\t\t\t}, 2000);\n\t\t\t\t\t\treturn;\n\t\t\t\t\t}\n\n\t\t\t\t\t// Successful — call verb\n\n\t\t\t\t\twindow.location.href = `byond://winset?id=;command=captureguild \"${code}\"`;\n\t\t\t\t}\n\n\t\t\t\tsetTimeout(function() {\n\t\t\t\t\tdocument.getElementById('code_display').style.opacity = '1';\n\t\t\t\t}, 100);\n\n\t\t\t\tdocument.addEventListener('DOMContentLoaded', function () {\n\t\t\t\t\tvar input = document.getElementById('code_input');\n\t\t\t\t\tinput.focus();\n\t\t\t\t\tinput.addEventListener('keydown', function(e) {\n\t\t\t\t\t\tif (e.key === \"Enter\") submitCode();\n\t\t\t\t\t});\n\t\t\t\t});\n\t\t\t</script>\n\t\t"
	html += "</div>"
	src << browse(html, "window=Terminal.terminalbrowser;size=200x200")
/mob/Player/proc/AddEnterCooldown(units=1)
	enter_cooldown = min(enter_cooldown + units, 45)
	if(!(src in players_with_enter_cooldowns))
		players_with_enter_cooldowns += src
/mob/Player/proc/WarpToKai(destination as turf, death_state=null)
	if(!destination)
		return
	dead = death_state
	UpdateHud()
	if(flying)
		flying = 0
		SetFlyingState(src, 0)
		Handle_Aura(src)
		AddGameLog("<font color=white>You slowly land to the ground")
	WarpTo(destination)
/mob/Player/proc/UpdateButtonStates(out_of_points=0)
	UpdateStatsHUD()
/mob/Player/proc/UpdateStatsHUD(out_of_points=0)
	CharacterSheetWindowHUD()
/mob/Creator/proc/ShowSlotOptions(option, error_message="")
	var/html
	slotOption = option
	html = "\n        <html>\n        <head>\n            <meta charset='UTF-8'>\n            <link href='https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css' rel='stylesheet'>\n            <link href='https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css' rel='stylesheet'>\n            <style>\n                body {\n                    background: linear-gradient(135deg, #0c0f17 0%, #121b29 100%);\n                    color: #e5e5e5;\n                    font-family: 'Orbitron', sans-serif;\n                    font-size: 16px;\n                    padding: 20px;\n                    min-height: 100vh;\n                    display: flex;\n                    justify-content: center;\n                    align-items: center;\n                }\n                .card {\n                    background: #1a1f2b;\n                    border: 3px solid #00eaff;\n                    border-radius: 15px;\n                    padding: 25px;\n                    box-shadow: 0 0 20px #00eaff33;\n                }\n                .btn-custom {\n                    background: #1a1f2b;\n                    border: 3px solid #00eaff;\n                    color: #00eaff;\n                    font-weight: 700;\n                    padding: 15px;\n                    border-radius: 12px;\n                    width: 120px;\n                    height: 120px;\n                    display: flex;\n                    flex-direction: column;\n                    align-items: center;\n                    justify-content: center;\n                    text-align: center;\n                    font-size: 20px;\n                    transition: all 0.2s ease;\n                    position: relative;\n                    overflow: hidden;\n                }\n                .btn-custom:hover {\n                    background: #00eaff22;\n                    transform: scale(1.05);\n                }\n                .btn-custom:active {\n                    transform: scale(0.95);\n                }\n                .slot-taken {\n                    background: #ff4444;\n                    border-color: #ff6666;\n                    color: #ffffff;\n                }\n                .slot-taken:hover {\n                    background: #ff6666;\n                }\n                .slot-empty {\n                    background: #44ff44;\n                    border-color: #66ff66;\n                    color: #1a1f2b;\n                }\n                .slot-empty:hover {\n                    background: #66ff66;\n                }\n                .btn-custom i {\n                    font-size: 30px;\n                    margin-bottom: 5px;\n                }\n                .btn-back {\n                    background: #1a1f2b;\n                    border: 2px solid #00eaff;\n                    color: #00eaff;\n                    padding: 10px 20px;\n                    border-radius: 8px;\n                    font-weight: 600;\n                    transition: all 0.2s ease;\n                }\n                .btn-back:hover {\n                    background: #00eaff33;\n                }\n                h2 {\n                    color: #00eaff;\n                    text-shadow: 0 0 10px #00eaffaa, 0 0 15px #00eaff66;\n                    font-size: 32px;\n                    letter-spacing: 3px;\n                    margin-bottom: 20px;\n                }\n                .slot-label {\n                    font-size: 14px;\n                    opacity: 0.8;\n                }\n                .error-message {\n                    background: #ff444422;\n                    border: 1px solid #ff4444;\n                    border-radius: 6px;\n                    padding: 10px;\n                    color: #ffcccc;\n                    text-align: center;\n                    margin-bottom: 20px;\n                }\n                * {\n\t\t\t\t    -webkit-user-drag: none;\n\t\t\t\t    user-drag: none;\n\t\t\t\t}\n            </style>\n        </head>\n        <body>\n            <div class='container'>\n                <div class='card text-center'>\n                    <h2><i class='bi bi-grid-3x3-gap-fill me-2'></i>Select Slot</h2>"
	if(error_message)
		html += "<div class='error-message'>[error_message]</div>"
	html += "\n                    <div class='d-flex justify-content-center gap-4 mb-4'>"
	for(var/slot_num = 1 to 3)
		var/save_path = "SaveFiles/players/[ckey]([slot_num]).sav"
		var/class = fexists(save_path) ? "slot-taken" : "slot-empty"
		var/icon = fexists(save_path) ? "bi-person-fill" : "bi-plus-circle"
		html += "<a href='byond://winset?id=;command=creationScreen \"select_slot\" \"[slot_num]\" \"\" \"\" \"\" \"\" \"\" \"\"' class='btn btn-custom [class]'><i class='bi [icon]'></i><span>Slot [slot_num]</span><span class='slot-label'>[fexists(save_path) ? "Taken" : "Empty"]</span></a>"
	html += "</div>\n                    <a href='byond://winset?id=;command=creationScreen \"back\" \"\" \"\" \"\" \"\" \"\" \"\" \"\"' class='btn btn-back'><i class='bi bi-arrow-left me-1'></i>Back</a>\n                </div>\n            </div>\n        </body>\n        </html>"
	ChangeSize(400, 420)
	src << browse(html, "window=creationBrowser")
/mob/Creator/proc/ShowCreateScreen(error_message="")
	var/html
	html = "\n        <html>\n        <head>\n            <meta charset='UTF-8'>\n            <link href='https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css' rel='stylesheet'>\n            <link href='https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css' rel='stylesheet'>\n            <style>\n                body {\n                    background: linear-gradient(135deg, #0c0f17 0%, #121b29 100%);\n                    color: #e5e5e5;\n                    font-family: 'Orbitron', sans-serif;\n                    font-size: 14px;\n                    padding: 10px;\n                    min-height: 100vh;\n                    display: flex;\n                    justify-content: center;\n                    align-items: center;\n                }\n                .card {\n                    background: #1a1f2b;\n                    border: 2px solid #00eaff;\n                    border-radius: 10px;\n                    box-shadow: 0 4px 12px #00eaff44;\n                    padding: 15px;\n                    transition: transform 0.3s ease, box-shadow 0.3s ease;\n                }\n                .card:hover {\n                    transform: translateY(-3px);\n                    box-shadow: 0 6px 16px #00eaff66;\n                }\n                .btn-custom {\n                    background: #1a1f2b;\n                    border: 2px solid #00eaff;\n                    color: #00eaff;\n                    font-weight: 600;\n                    padding: 6px 12px;\n                    border-radius: 6px;\n                    transition: all 0.3s ease;\n                    font-size: 12px;\n                }\n                .btn-custom:hover {\n                    background: #00eaff33;\n                    box-shadow: 0 3px 8px #00eaff88;\n                    transform: translateY(-1px);\n                }\n                .btn-custom:active {\n                    transform: translateY(0);\n                    box-shadow: 0 1px 4px #00eaff44;\n                }\n                .form-control, .form-select {\n                    background: #1a1f2b;\n                    color: #e5e5e5;\n                    border: 2px solid #00eaff;\n                    border-radius: 6px;\n                    padding: 4px;\n                    font-size: 12px;\n                    height: 30px;\n                }\n                .form-control:focus, .form-select:focus {\n                    box-shadow: 0 0 8px #00eaffaa;\n                    border-color: #00eaff;\n                }\n                .form-control::placeholder {\n\t\t\t\t    color: #ffffff;\n\t\t\t\t    opacity: 0.7;\n\t\t\t\t}\n                .form-check-input {\n                    border: 2px solid #00eaff;\n                    background: #1a1f2b;\n                    width: 14px;\n                    height: 14px;\n                }\n                .form-check-input:checked {\n                    background-color: #00eaff;\n                    border-color: #00eaff;\n                }\n                .form-check-label {\n                    color: #e5e5e5;\n                    font-size: 12px;\n                }\n                .error-message {\n                    background: #ff444422;\n                    border: 1px solid #ff4444;\n                    border-radius: 4px;\n                    padding: 6px;\n                    color: #ffcccc;\n                    text-align: center;\n                    font-size: 12px;\n                    margin-bottom: 10px;\n                }\n                h2 {\n                    color: #00eaff;\n                    text-shadow: 0 0 6px #00eaffcc;\n                    font-size: 20px;\n                    letter-spacing: 1px;\n                    margin-bottom: 10px;\n                }\n                label {\n                    color: #00eaff;\n                    font-weight: 500;\n                    font-size: 12px;\n                }\n                .race-option {\n                    width: 60px;\n                    height: 70px; /* Povečamo višino za imena */\n                    background: #1a1f2b;\n                    border: 2px solid #00eaff;\n                    border-radius: 6px;\n                    display: flex;\n                    flex-direction: column;\n                    align-items: center;\n                    justify-content: center;\n                    cursor: pointer;\n                    transition: all 0.3s ease;\n                }\n                .race-option:hover {\n                    border-color: #00ff00;\n                    transform: scale(1.05);\n                }\n                .race-option.selected {\n                    border-color: #00ff00;\n                    box-shadow: 0 0 8px #00ff00aa;\n                }\n                .race-option img {\n                    width: 32px;\n                    height: 32px;\n                }\n                .race-option span {\n                    font-size: 10px;\n                    margin-top: 5px;\n                    text-align: center;\n                    color: #e5e5e5;\n                }\n                .row-tight {\n                    margin-bottom: 10px;\n                }\n                .col-tight {\n                    padding: 0 5px;\n                }\n                * {\n\t\t\t\t    -webkit-user-drag: none;\n\t\t\t\t    user-drag: none;\n\t\t\t\t}\n\t\t\t\t#description {\n\t\t\t\t    position: absolute;\n\t\t\t\t    display: none;\n\t\t\t\t    background: #111;\n\t\t\t\t    color: #fff;\n\t\t\t\t    border: 2px solid #00ffe0;\n\t\t\t\t    border-radius: 8px;\n\t\t\t\t    padding: 10px;\n\t\t\t\t    font-family: 'Orbitron', sans-serif;\n\t\t\t\t    font-size: 14px;\n\t\t\t\t    z-index: 999;\n\t\t\t\t    pointer-events: none;\n\t\t\t\t    white-space: normal;\n\t\t\t\t    word-wrap: break-word;\n\t\t\t\t    max-width: 220px;\n\t\t\t\t}\n\n            </style>\n        </head>\n        <body>\n        \t<div id=\"description\" style=\"display:none;\">\n\t\t\t    Description for Saiyan\n\t\t\t</div>\n            <div class='container'>\n                <div class='card'>\n                    <h2 class='text-center'><i class='bi bi-person-fill-add me-1'></i>Create Character</h2>"
	if(error_message)
		html += "<div class='error-message'>[error_message]</div>"
	html += "\n                    <div class='row row-tight'>\n                        <div class='col-tight col-6'>\n                            <label for='characterName' class='form-label'>Name</label>\n                            <input type='text' class='form-control' id='characterName' placeholder='Enter name...' value=''>\n                        </div>\n                        <div class='col-tight col-6'>\n                            <label class='form-label'>Gender</label>\n                            <div class='d-flex gap-2'>\n                                <div class='form-check'>\n                                    <input class='form-check-input' type='radio' name='gender' id='male' value='Male' checked>\n                                    <label class='form-check-label' for='male'><i class='bi bi-gender-male'></i></label>\n                                </div>\n                                <div class='form-check'>\n                                    <input class='form-check-input' type='radio' name='gender' id='female' value='Female'>\n                                    <label class='form-check-label' for='female'><i class='bi bi-gender-female'></i></label>\n                                </div>\n                            </div>\n                        </div>\n                    </div>\n                    <div class='row row-tight'>\n                        <div class='col-tight col-12'>\n                            <label class='form-label'>Race</label>\n                            <div class='d-flex flex-wrap gap-2' id='raceOptions'>"
	var/race_display = list("Saiyan" = new/obj/DisplayRaces/Saiyan(), "Android" = new/obj/DisplayRaces/Android(), "Earthling" = new/obj/DisplayRaces/Earthling(), "Namek" = new/obj/DisplayRaces/Namek(), "Bebi" = new/obj/DisplayRaces/Bebi(), "Majin" = new/obj/DisplayRaces/Majin(), "Kai" = new/obj/DisplayRaces/Kai(), "Changling" = new/obj/DisplayRaces/Changling(), "Bio Android" = new/obj/DisplayRaces/BioAndroid())
	for(var/race in race_display)
		var/display = race_display[race]
		var/icon_path = "\ref[display:icon]"
		html += "<div class='race-option [selected_race == race ? "selected" : ""]' onclick='selectRace(\"[race]\")'><img src='[icon_path]' alt='[race]'><span>[race]</span></div>"
	html += "\n                            </div>\n                            <input type='hidden' id='race' value='[selected_race]'>\n                        </div>\n                    </div>\n                    <div class='row row-tight'>\n                        <div class='col-tight col-12'>\n                            <div id='extraOptions'></div>\n                        </div>\n                    </div>\n                    <div class='row row-tight'>\n                        <div class='col-tight col-12 d-flex justify-content-between'>\n                            <a href='byond://winset?id=;command=creationScreen \"back\" \"\" \"\" \"\" \"\" \"\" \"\" \"\"' class='btn btn-custom'><i class='bi bi-arrow-left me-1'></i>Back</a>\n\n                            <button class='btn btn-custom' onclick='submitForm()'><i class='bi bi-check-circle me-1'></i>Submit</button>\n                        </div>\n                    </div>\n                </div>\n            </div>\n            <script>\n                function selectRace(race) {\n                    document.getElementById('race').value = race;\n                    var options = document.getElementsByClassName('race-option');\n                    Array.from(options).forEach(option => {\n                        option.classList.remove('selected');\n                        if (option.querySelector('span').textContent === race) {\n                            option.classList.add('selected');\n                        }\n                    });\n                    updateOptions();\n                }\n\nfunction showRaceDescription(race, event) {\n    const desc = document.getElementById('description');\n\n    // Helper function to generate HTML\n    const getRaceHTML = (raceName, description, gifName, stats) => {\n        return `\n            <div style=\"\n                display: flex;\n                flex-direction: column;\n                align-items: center;\n                padding: 12px;\n                background: #111;\n                box-shadow: 0 0 8px #00ffe066;\n                width: 200px;\n                font-family: 'Orbitron', sans-serif;\n            \">\n                <div style=\"width: 100px; height: 100px; border: 2px solid #00ffe0; border-radius: 40px; overflow: hidden; display: flex; align-items: center; justify-content: center; margin-bottom: 8px;\">\n\t\t\t\t  <img src=\"${gifName}\"\n\t\t\t\t       style=\"width: 100%; height: 100%; object-fit: contain; transition: transform 0.3s ease;\"\n\t\t\t\t       onmouseover=\"this.style.transform='scale(1.3)'\"\n\t\t\t\t       onmouseout=\"this.style.transform='scale(1)'\">\n\t\t\t\t</div>\n\n\n                <div style=\"text-align: center; color: #00ffe0; font-size: 15px; font-weight: bold; margin-bottom: 4px;\">\n                    ${raceName}\n                </div>\n                <div style=\"text-align: center; color: #e5e5e5; font-size: 12px; margin-bottom: 10px; line-height: 1.4;\">\n                    ${description}\n                </div>\n                <div style=\"background: #000; padding: 8px; border-radius: 6px; font-size: 12px; color: #00ffaa; width: 100%;\">\n                    ${stats}\n                </div>\n            </div>`;\n    };\n\n    if (race === \"Saiyan\") {\n        desc.innerHTML = getRaceHTML(\n            \"Saiyan\",\n            \"Saiyans are elite warriors with explosive power growth and strong transformations.\",\n            \"\ref['gifs/saiyan.gif']\",\n            `\n                <div><span style=\"color: #00ffaa; font-weight: 600;\">Max PL Growth:</span> ★ ★ ★ ★ ☆</div>\n                <div><span style=\"color: #00ffaa; font-weight: 600;\">Strength:</span> ★ ☆ ☆ ☆ ☆</div>\n                <div><span style=\"color: #00ffaa; font-weight: 600;\">Ki Power:</span> ★ ★ ★ ★ ★</div>\n                <div><span style=\"color: #00ffaa; font-weight: 600;\">Defense:</span> ★ ☆ ☆ ☆ ☆</div>\n            `\n        );\n    } else if (race === \"Android\") {\n        desc.innerHTML = getRaceHTML(\n            \"Android\",\n            \"Androids are artificial beings with exceptional endurance and unique abilities.\",\n            \"\ref['android.gif']\",\n            `\n                <div><span style=\"color: #00ffaa; font-weight: 600;\">Max PL Growth:</span> ★ ★ ★ ★ ☆</div>\n                <div><span style=\"color: #00ffaa; font-weight: 600;\">Strength:</span> ★ ★ ☆ ☆ ☆</div>\n                <div><span style=\"color: #00ffaa; font-weight: 600;\">Ki Power:</span> ★ ★ ★ ☆ ☆</div>\n                <div><span style=\"color: #00ffaa; font-weight: 600;\">Defense:</span> ★ ★ ★ ★ ★</div>\n            `\n        );\n    } else if (race === \"Earthling\") {\n        desc.innerHTML = getRaceHTML(\n            \"Earthling\",\n            \"Earthlings are balanced fighters with great potential for learning and mastery.\",\n            \"\ref['human.gif']\",\n            `\n                <div><span style=\"color: #00ffaa; font-weight: 600;\">Max PL Growth:</span> ★ ★ ★ ★ ☆</div>\n                <div><span style=\"color: #00ffaa; font-weight: 600;\">Strength:</span> ★ ★ ★ ★ ★</div>\n                <div><span style=\"color: #00ffaa; font-weight: 600;\">Ki Power:</span> ★ ★ ★ ☆ ☆</div>\n                <div><span style=\"color: #00ffaa; font-weight: 600;\">Defense:</span> ★ ★ ☆ ☆ ☆</div>\n            `\n        );\n    } else if (race === \"Namek\") {\n        desc.innerHTML = getRaceHTML(\n            \"Namek\",\n            \"Namekians are wise beings capable of regeneration and spiritual techniques.\",\n            \"\ref['namek.gif']\",\n            `\n                <div><span style=\"color: #00ffaa; font-weight: 600;\">Max PL Growth:</span> ★ ★ ☆ ☆ ☆</div>\n                <div><span style=\"color: #00ffaa; font-weight: 600;\">Strength:</span> ★ ★ ★ ★ ★</div>\n                <div><span style=\"color: #00ffaa; font-weight: 600;\">Ki Power:</span> ★ ☆ ☆ ☆ ☆</div>\n                <div><span style=\"color: #00ffaa; font-weight: 600;\">Defense:</span> ★ ★ ★ ☆ ☆</div>\n            `\n        );\n    } else if (race === \"Bebi\") {\n        desc.innerHTML = getRaceHTML(\n            \"Bebi\",\n            \"Bebi is a parasitic being that takes control over other lifeforms.\",\n            \"\ref['bebi.gif']\",\n            `\n                <div><span style=\"color: #00ffaa; font-weight: 600;\">Max PL Growth:</span> ★ ★ ★ ★ ☆</div>\n                <div><span style=\"color: #00ffaa; font-weight: 600;\">Strength:</span> ★ ★ ☆ ☆ ☆</div>\n                <div><span style=\"color: #00ffaa; font-weight: 600;\">Ki Power:</span> ★ ★ ★ ☆ ☆</div>\n                <div><span style=\"color: #00ffaa; font-weight: 600;\">Defense:</span> ★ ★ ☆ ☆ ☆</div>\n            `\n        );\n    } else if (race === \"Majin\") {\n        desc.innerHTML = getRaceHTML(\n            \"Majin\",\n            \"Majins are magical beings with elastic bodies and rapid regeneration.\",\n            \"\ref['majin.gif']\",\n            `\n                <div><span style=\"color: #00ffaa; font-weight: 600;\">Max PL Growth:</span> ★ ★ ★ ★ ☆</div>\n                <div><span style=\"color: #00ffaa; font-weight: 600;\">Strength:</span> ★ ☆ ☆ ☆ ☆</div>\n                <div><span style=\"color: #00ffaa; font-weight: 600;\">Ki Power:</span> ★ ★ ★ ★ ★</div>\n                <div><span style=\"color: #00ffaa; font-weight: 600;\">Defense:</span> ★ ★ ★ ★ ☆</div>\n            `\n        );\n    } else if (race === \"Kai\") {\n        desc.innerHTML = getRaceHTML(\n            \"Kai\",\n            \"Kais are divine beings with powerful ki energy and vast knowledge.\",\n            \"\ref['kai.gif']\",\n            `\n                <div><span style=\"color: #00ffaa; font-weight: 600;\">Max PL Growth:</span> ★ ★ ★ ★ ☆</div>\n                <div><span style=\"color: #00ffaa; font-weight: 600;\">Strength:</span> ★ ★ ★ ★ ★</div>\n                <div><span style=\"color: #00ffaa; font-weight: 600;\">Ki Power:</span> ★ ★ ★ ★ ★</div>\n                <div><span style=\"color: #00ffaa; font-weight: 600;\">Defense:</span> ★ ★ ★ ★ ☆</div>\n            `\n        );\n    } else if (race === \"Changling\") {\n        desc.innerHTML = getRaceHTML(\n            \"Changling\",\n            \"Changelings are dangerous beings capable of powerful transformations.\",\n            \"\ref['changling.gif']\",\n            `\n                <div><span style=\"color: #00ffaa; font-weight: 600;\">Max PL Growth:</span> ★ ★ ★ ★ ★</div>\n                <div><span style=\"color: #00ffaa; font-weight: 600;\">Strength:</span> ★ ★ ☆ ☆ ☆</div>\n                <div><span style=\"color: #00ffaa; font-weight: 600;\">Ki Power:</span> ★ ★ ★ ☆ ☆</div>\n                <div><span style=\"color: #00ffaa; font-weight: 600;\">Defense:</span> ★ ★ ☆ ☆ ☆</div>\n            `\n        );\n    } else if (race === \"Bio Android\") {\n        desc.innerHTML = getRaceHTML(\n            \"Bio Android\",\n            \"Bio Androids are hybrids with traits of multiple races.\",\n            \"\ref['bio.gif']\",\n            `\n                <div><span style=\"color: #00ffaa; font-weight: 600;\">Max PL Growth:</span> ★ ★ ★ ★ ☆</div>\n                <div><span style=\"color: #00ffaa; font-weight: 600;\">Strength:</span> ★ ★ ☆ ☆ ☆</div>\n                <div><span style=\"color: #00ffaa; font-weight: 600;\">Ki Power:</span> ★ ★ ★ ☆ ☆</div>\n                <div><span style=\"color: #00ffaa; font-weight: 600;\">Defense:</span> ★ ★ ★ ★ ☆</div>\n            `\n        );\n    } else {\n        desc.innerHTML = `\n            <div>\n                <div style=\"margin: 6px 0;\">\n                    Description not available.\n                </div>\n            </div>`;\n    }\n\n    desc.style.display = 'block';\n    desc.style.left = '-9999px'; // Move offscreen temporarily\n    desc.style.top = '-9999px';\n\n    // Let it render first before calculating\n    requestAnimationFrame(() => {\n        const tooltipWidth = desc.offsetWidth;\n        const tooltipHeight = desc.offsetHeight;\n        const windowWidth = window.innerWidth;\n        const windowHeight = window.innerHeight;\n\n        let x = event.pageX + 10;\n        let y = event.pageY + 10;\n\n        // Flip to left if too close to right edge\n        if (x + tooltipWidth > windowWidth) {\n            x = event.pageX - tooltipWidth - 10;\n        }\n\n        // Adjust vertically if too close to bottom\n        if (y + tooltipHeight > windowHeight) {\n            y = windowHeight - tooltipHeight - 10;\n        }\n\n        desc.style.left = x + 'px';\n        desc.style.top = y + 'px';\n    });\n}\n\n\n\t\t\t\tfunction hideRaceDescription() {\n\t\t\t\t    const desc = document.getElementById('description');\n\t\t\t\t    desc.style.display = 'none';\n\t\t\t\t}\n\n\t\t\t\tdocument.querySelectorAll('.race-option').forEach(option => {\n\t\t\t\t    const race = option.querySelector('span').textContent;\n\t\t\t\t    option.addEventListener('mouseover', (e) => showRaceDescription(race, e));\n\t\t\t\t    option.addEventListener('mousemove', (e) => showRaceDescription(race, e)); // Sledi miški\n\t\t\t\t    option.addEventListener('mouseout', hideRaceDescription);\n\t\t\t\t});\n\n                function updateOptions() {\n                    var race = document.getElementById('race').value;\n                    var extraOptions = document.getElementById('extraOptions');\n                    extraOptions.innerHTML = '';\n                    if (\['Saiyan', 'Android', 'Earthling'\].includes(race)) {\n                        extraOptions.innerHTML += `\n                            <div class='row row-tight'>\n                                <div class='col-tight col-6'>\n                                    <label for='skin' class='form-label'>Skin</label>\n                                    <select class='form-select' id='skin'>\n                                        <option value='White'>White</option>\n                                        <option value='Tan'>Tan</option>\n                                        <option value='Brown'>Brown</option>\n                                    </select>\n                                </div>\n                                <div class='col-tight col-6'>\n                                    <label for='hair' class='form-label'>Hair</label>\n                                    <select class='form-select' id='hair'>\n                                        ${race == 'Saiyan' ? `\n                                            <option value='Goku'>Goku</option>\n                                            <option value='Vegeta'>Vegeta</option>\n                                            <option value='Brolly'>Brolly</option>\n                                        ` : race == 'Android' ? `\n                                            <option value='Android13'>Android13</option>\n                                            <option value='Android16'>Android16</option>\n                                            <option value='Android17'>Android17</option>\n                                        ` : `\n                                            <option value='Krillin'>Krillin</option>\n                                            <option value='Uub'>Uub</option>\n                                            <option value='Yamcha'>Yamcha</option>\n                                            <option value='Hercule'>Hercule</option>\n                                        `}\n                                    </select>\n                                </div>\n                            </div>`;\n                    }\n                    if (race == 'Saiyan') {\n                        extraOptions.innerHTML += `\n                            <div class='form-check mt-1'>\n                                <input class='form-check-input' type='checkbox' id='tail' value='Yes'>\n                                <label class='form-check-label' for='tail'>Tail</label>\n                            </div>`;\n                    }\n                    if (race == 'Bebi') {\n                        extraOptions.innerHTML += `\n                            <div class='col-tight col-6'>\n                                <label for='skin' class='form-label'>Skin</label>\n                                <select class='form-select' id='skin'>\n                                    <option value='Gray'>Gray</option>\n                                    <option value='Blue'>Blue</option>\n                                </select>\n                            </div>`;\n                    }\n                    if (race == 'Kai') {\n                        extraOptions.innerHTML += `\n                            <div class='col-tight col-6'>\n                                <label for='hair' class='form-label'>Hair</label>\n                                <select class='form-select' id='hair'>\n                                    <option value='Supreme Kai'>Supreme Kai</option>\n                                    <option value='Kibito'>Kibito</option>\n                                </select>\n                            </div>`;\n                    }\n                    if (race == 'Changling') {\n                        extraOptions.innerHTML += `\n                            <div class='col-tight col-6'>\n                                <label for='skin' class='form-label'>Skin</label>\n                                <select class='form-select' id='skin'>\n                                    <option value='Cooler'>Cooler</option>\n                                    <option value='Frieza'>Frieza</option>\n                                </select>\n                            </div>`;\n                    }\n                }\n                function submitForm() {\n                    var name = document.getElementById('characterName').value;\n                    var gender = document.querySelector('input\[name=\"gender\"\]:checked')?.value || 'Male';\n                    var race = document.getElementById('race').value;\n                    var skin = document.getElementById('skin') ? document.getElementById('skin').value : '';\n                    var hair = document.getElementById('hair') ? document.getElementById('hair').value : '';\n                    var tail = document.getElementById('tail') ? document.getElementById('tail').checked : false;\n\n                    window.location.href = `byond://winset?id=;command=creationScreen \"submit\" \"\" \"${encodeURIComponent(name)}\" \"${encodeURIComponent(gender)}\" \"${encodeURIComponent(race)}\" \"${encodeURIComponent(skin)}\" \"${encodeURIComponent(hair)}\" \"${(tail ? '1' : '0')}\"`;\n\n                }\n                // Uporabimo že izbrano raso, če obstaja\n                var initialRace = '[selected_race]';\n                if (initialRace) {\n                    selectRace(initialRace);\n                } else {\n                    selectRace('Saiyan');\n                }\n                updateOptions();\n            </script>\n        </body>\n        </html>"
	ChangeSize(500, 530)
	src << browse(html, "window=creationBrowser")
/mob/Player/proc/NpcWindowBrowser(npc_name, portret_icon, npc_text, is_king_yamma=0, quest_data=null)
	var/html
	var/mob/Player/p = src
	var/ref_src = "\ref[p]"
	p.Frozen = 1
	html = "\n<html>\n<head>\n    <meta charset='UTF-8'>\n    <style>\n        @font-face {\n            font-family: 'Policeman';\n            src: url('https://db.onlinewebfonts.com/t/3a49d345b33d332f8d5554673b0b803e.woff') format('woff');\n        }\n        body {\n            background: transparent;\n            font-family: 'Verdana', sans-serif;\n            margin: 0;\n            overflow: hidden;\n            color: #ffffff;\n        }\n        .modal-overlay {\n            position: fixed;\n            top: 0;\n            right: -8;\n            width: 104%;\n            height: 100%;\n            background: radial-gradient(circle, rgba(0, 0, 0, 0.85), rgba(0, 0, 0, 0.95));\n            display: flex;\n            justify-content: center;\n            align-items: center;\n            animation: fadeIn 0.5s ease-in-out;\n        }\n        .modal-box {\n            width: 370px;\n            height: 250px;\n            background: linear-gradient(145deg, #1c2b4b, #080e1b);\n            border: 11px solid #ffbb00;\n            border-radius: 14px;\n            padding: 12px;\n            box-shadow: 0 0 30px rgba(255, 187, 0, 0.9), inset 0 0 12px rgba(255, 187, 0, 0.4);\n            animation: pulseGlow 2s infinite alternate;\n            display: flex;\n            flex-direction: column;\n            position: relative;\n        }\n        .npc-header {\n            display: flex;\n            align-items: center;\n            margin-bottom: 8px;\n        }\n        .npc-portrait-container {\n            flex: 0 0 70px;\n            margin-right: 12px;\n        }\n        .npc-portrait {\n            width: 58px;\n            height: 58px;\n            border: 3px solid #ffdd00;\n            border-radius: 20%;\n            object-fit: cover;\n            box-shadow: 0 0 15px rgba(255, 221, 0, 0.7);\n            transition: transform 0.3s ease, box-shadow 0.3s ease;\n        }\n        .npc-name {\n            font-family: 'Policeman', cursive;\n            font-size: 20px;\n            color: #ffdd00;\n            text-shadow: 0 0 6px #ff5500, 0 0 12px #ffbb00, 0 0 18px #ff8800;\n            text-transform: uppercase;\n            flex-grow: 1;\n            animation: nameGlow 1.5s infinite alternate;\n        }\n        .npc-content {\n        \tfont-family: 'Policeman', cursive;\n            flex-grow: 1;\n            background: rgba(0, 0, 0, 0.7);\n            border: 2px solid #ffbb00;\n            border-radius: 8px;\n            padding: 10px;\n            overflow-y: auto;\n            max-height: 200px;\n        }\n        .npc-text {\n            font-size: 12.5px;\n            color: #f5f5f5;\n            line-height: 1.7;\n            text-shadow: 0 0 3px rgba(255, 187, 0, 0.6);\n        }\n        .action-buttons {\n            display: flex;\n            justify-content: flex-end;\n            gap: 6px;\n            margin-top: 8px;\n        }\n        .action-button {\n            padding: 7px 14px;\n            border-radius: 5px;\n            font-size: 10px;\n            font-weight: 700;\n            text-transform: uppercase;\n            text-decoration: none;\n            color: #fff;\n            background: linear-gradient(45deg, #ff6600, #ffbb00);\n            border: 1px solid #ffdd00;\n            box-shadow: 0 0 10px rgba(255, 187, 0, 0.6);\n            transition: all 0.3s ease;\n        }\n        .action-button:hover {\n            background: linear-gradient(45deg, #ffbb00, #ff6600);\n            transform: scale(1.05);\n            box-shadow: 0 0 15px rgba(255, 187, 0, 0.9);\n        }\n        .king-yamma-button {\n            background: linear-gradient(45deg, #00ccff, #00ffcc);\n            border: 1px solid #00ffcc;\n            box-shadow: 0 0 10px rgba(0, 255, 204, 0.6);\n        }\n        .king-yamma-button:hover {\n            background: linear-gradient(45deg, #00ffcc, #00ccff);\n            box-shadow: 0 0 15px rgba(0, 255, 204, 0.9);\n        }\n        @keyframes pulseGlow {\n            from { box-shadow: 0 0 20px rgba(255, 187, 0, 0.7), inset 0 0 8px rgba(255, 187, 0, 0.3); }\n            to { box-shadow: 0 0 30px rgba(255, 187, 0, 1), inset 0 0 12px rgba(255, 187, 0, 0.5); }\n        }\n        @keyframes nameGlow {\n            from { text-shadow: 0 0 4px #ff5500, 0 0 8px #ffbb00, 0 0 12px #ff8800; }\n            to { text-shadow: 0 0 8px #ff5500, 0 0 16px #ffbb00, 0 0 24px #ff8800; }\n        }\n        ::-webkit-scrollbar {\n            width: 4px;\n        }\n        ::-webkit-scrollbar-track {\n            background: #080e1b;\n        }\n        ::-webkit-scrollbar-thumb {\n            background: #ffbb00;\n            border-radius: 2px;\n        }\n    </style>\n</head>\n<body>\n    <div class='modal-overlay'>\n        <div class='modal-box'>\n            <div class='npc-header'>\n                <div class='npc-portrait-container'>\n                    <img class='npc-portrait' src='\ref[portret_icon]' alt='NPC Portrait'>\n                </div>\n                <div class='npc-name'>[npc_name]</div>\n            </div>\n            <div class='npc-content'>\n                <div class='npc-text'>[npc_text]</div>\n            </div>\n            <div class='action-buttons'>\n                <a class='action-button' href='byond://?src=[ref_src];command=CloseNPC'>Close</a>\n                [npc_name == "King Yamma" ? "<a class='action-button king-yamma-button' href='byond://?src=[ref_src];command=KingKaiVisit'>Visit King Kai</a><a class='action-button king-yamma-button' href='byond://?src=[ref_src];command=GrandKaiVisit'>Visit Grand Kai</a>" : ""]\n            </div>\n        </div>\n    </div>\n</body>\n</html>\n\t\t\t"
	p << browse(html, "window=npcBrowser")
/mob/Player/proc/CenterWindow(win_name, width=300, height=300)
	var/size
	size = winget(src, "MainWindow", "size")
	var/size_split = splittext(size, "x")
	var/main_win_width = text2num(size_split[1])
	var/main_win_height = text2num(size_split[2])
	if(!main_win_width)
		main_win_width = 928
	if(!main_win_height)
		main_win_height = 628
	var/main_win_pos = winget(src, "MainWindow", "pos")
	var/coords = splittext(main_win_pos, ",")
	var/main_win_x = text2num(coords[1])
	var/main_win_y = text2num(coords[2])
	var/xpos = main_win_x + round((main_win_width - width) / 2)
	var/ypos = main_win_y + round((main_win_height - height) / 2)
	winshow(src, win_name, 1)
	winset(src, win_name, "pos=[xpos],[ypos];size=[width]x[height]")
/mob/Creator/proc/CenterWindow(win_name, width=300, height=300)
	var/size
	size = winget(src, "MainWindow", "size")
	var/size_split = splittext(size, "x")
	var/main_win_width = text2num(size_split[1])
	var/main_win_height = text2num(size_split[2])
	if(!main_win_width)
		main_win_width = 928
	if(!main_win_height)
		main_win_height = 628
	var/main_win_pos = winget(src, "MainWindow", "pos")
	var/coords = splittext(main_win_pos, ",")
	var/main_win_x = text2num(coords[1])
	var/main_win_y = text2num(coords[2])
	var/xpos = main_win_x + round((main_win_width - width) / 2)
	var/ypos = main_win_y + round((main_win_height - height) / 2)
	winshow(src, win_name, 1)
	winset(src, win_name, "pos=[xpos],[ypos];size=[width]x[height]")
/mob/Monsters/Move(NewLoc as turf, Dir=0, step_x=0, step_y=0)
	if(dazed || confused || ringed || istype(NewLoc, /turf/Warps))
		return 0
	glide_size = pixel_step_size
	var/d = Dir & Dir - 1
	if(d)
		Dir = rand(1) ? d : Dir ^ d
		NewLoc = get_step(src, Dir)
	return ..(NewLoc, Dir, step_x, step_y)
/mob/afterimage/Move(NewLoc as turf, Dir=0, step_x=0, step_y=0)
	if((Dir & Dir - 1) != 0)
		return 0
	glide_size = pixel_step_size
	. = ..(NewLoc, Dir, step_x, step_y)
/mob/Player/proc/WarpAndSetup(destination as turf, safe=0, quest=0, check_monsters=0, check_cooldowns=0)
	if(!destination)
		return
	if(check_cooldowns && enter_cooldown > 0)
		return 1
	safezone = safe
	questzone = quest
	WarpTo(destination)

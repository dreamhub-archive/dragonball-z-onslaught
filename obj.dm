/obj/rdybutton/Click()
	var/mob/Player/m = usr
	if(arena_id <= 0 || arena_id > arenas.len)
		return
	var/arena_data = arenas[arena_id]
	if(m in oview(src, 1))
		if(icon_state == "notready")
			icon_state = "ready"
			m.Frozen = 1
			arena_data["players"] = list()
			if(!(m in arena_data["players"]))
				arena_data["players"] += m
				m.AddGameLog("You are ready for Arena [arena_id]!")

		else
			icon_state = "notready"
			m.Frozen = 0
			if(m in arena_data["players"])
				arena_data["players"] -= m
			m.AddGameLog("You are no longer ready for Arena [arena_id].")

	else m.AddGameLog("You must be near the ready button and facing it to use it!")
/obj/GoButton/Click()
	var/mob/Player/m = usr
	if(arena_id <= 0 || arena_id > arenas.len)
		return
	var/arena_data = arenas[arena_id]
	if(arena_data["active"])
		return
	if(m in oview(src, 1))
		if(arena_data["players"].len == 1)
			var/mob/Player/first_player = arena_data["players"][1]
			if(first_player && !(m in arena_data["players"]))
				arena_data["players"] += m
				arena_data["active"] = 1
				first_player.loc = arena_data["loc1"]
				m.loc = arena_data["loc2"]
				for(var/mob/Player/p in arena_data["players"])
					p.Frozen = 1
					p.stamina = p.maxstamina
					p.powerlevel = p.maxpowerlevel
					p.ki = p.maxki
					p.arena = 1
					p.safezone = 0
					var/obj/HudArena/counter/c = new()
					var/obj/HudArena/shield/s = new()
					p.client.screen += c
					p.client.screen += s
					c.Counter(p, c, s)
					p.UpdateHud()
				var/mob/r = locate(arena_data["rdybutton"])
				if(!r)
					m.AddGameLog("No rdybutton found at location [arena_data["rdybutton"]].")
				else if(r.arena_id == arena_id)
					r.icon_state = "notready"
				else m.AddGameLog("Found rdybutton at location, but ID mismatch: expected [arena_id], got [r.arena_id].")
				first_player.AddChatMessage(, "Match started! You are fighting [m.name] in Arena [arena_id]!")
				m.AddChatMessage("Match started! You are fighting [first_player.name] in Arena [arena_id]!")
				for(var/mob/Player/g in logged_in_players)
					g.AddChatMessage("[m.alert] <font color=yellow>Arena [arena_id] Match:</font color> <font color=green>[first_player.name]</font color> VS <font color=green>[m.name]</font color>")
				var/obj/Open_Close/d = locate() in arena_data["arenaopenclose"]
				if(d)
					d.icon_state = "A[arena_id]-Closed"
			else m.AddGameLog("You must wait for the first player to press Ready!")
		else m.AddGameLog("No player is ready for this arena!")
	else m.AddGameLog("You must be near the Go button and facing it to use it!")
/obj/match/Click()
	var/arena_data = arenas[arena_id]
	if(!arena_data["active"])
		usr << "Arena [arena_id] is not active."
		return
	var/text = ""
	for(var/mob/Player/m in arena_data["players"])
		var/percent = round(m.powerlevel / m.maxpowerlevel * 100, 1)
		if(percent > 100)
			percent = 100
		if(percent < 0)
			percent = 0
		if(text == "")
			text = "[m.name] ([percent]%)"
		else text += " VS [m.name] ([percent]%)"
	usr << text
/obj/Open_Close/New()
	icon_state = "A[arena_id]-Open"
/obj/HudArena/shield/New(c)
	screen_loc = "13,8"
/obj/HudArena/counter/New(c)
	screen_loc = "15,12"
/obj/HudArena/counter/proc/Counter(mob/Player/pl as mob, c, s)
	set waitfor = 0
	for(var/i = 3, i > 0, i--)
		icon_state = "[i]"
		sleep(10)
	if(pl)
		pl.client.screen -= c
		pl.client.screen -= s
		pl.Frozen = 0
/obj/Casino_Items/Slot_Machine/proc/Validate_Play(mob/Player/m as mob)
	if(spinning)
		m.AddGameLog("<font color=gray>This machine is already in use.")
		return 0
	if(!m.coins)
		m.AddGameLog("<font color=gray>You don't have any coins to play with.")
		return 0
	if(m.Frozen)
		m.AddGameLog("<font color=gray>You can`t use this while frozen.")
		return 0
	return 1
/obj/Casino_Items/Slot_Machine/proc/Validate_Bet(mob/Player/m as mob, coin_amount)
	if(!coin_amount || coin_amount < 10 || coin_amount > 300 || coin_amount > m.coins)
		m.AddGameLog("<font color=gray>Invalid coin input.")
		return 0
	return 1
/obj/Casino_Items/Slot_Machine/proc/Get_Weighted_Result(probabilities)
	var/total_weight = 0
	for(var/entry in probabilities)
		total_weight += entry["weight"]
	var/roll = rand(1, total_weight)
	var/current = 0
	for(var/entry in probabilities)
		current += entry["weight"]
		if(roll <= current)
			return entry["value"]
/obj/Casino_Items/Slot_Machine/proc/Start_Spin(mob/Player/m as mob, coin_amount, luckynumber)
	m.AddGameLog("You bet [coin_amount] coins.")
	spinning = 1
	m.Frozen = 1
	m.dir = 1
	m.coins -= coin_amount
	flick("Pull", src)
	overlays += new/obj/Casino_Items/Spinning()
	Finalize_Spin(m, coin_amount, luckynumber)
/obj/Casino_Items/Slot_Machine/proc/Finalize_Spin(m as mob, coin_amount, luckynumber)
	var/reels = list("a", "b", "c")
	var/combination = ""
	for(var/reel in reels)
		sleep(10)
		combination += Spin_Reel(reel)
	Process_Results(m, combination, coin_amount, luckynumber)
/obj/Casino_Items/Slot_Machine/proc/Spin_Reel(reel)
	var/reel_result
	var/probabilities = list(list("value" = 1, "weight" = 30), list("value" = 2, "weight" = 30), list("value" = 3, "weight" = 40))
	var/result = Get_Weighted_Result(probabilities)
	if(reel == "a")
		reel_result = result == 1 ? new/obj/Casino_Items/Combinations/a1() : result == 2 ? new/obj/Casino_Items/Combinations/a2() : new/obj/Casino_Items/Combinations/a3()
	else if(reel == "b")
		reel_result = result == 1 ? new/obj/Casino_Items/Combinations/b1() : result == 2 ? new/obj/Casino_Items/Combinations/b2() : new/obj/Casino_Items/Combinations/b3()
	else if(reel == "c")
		reel_result = result == 1 ? new/obj/Casino_Items/Combinations/c1() : result == 2 ? new/obj/Casino_Items/Combinations/c2() : new/obj/Casino_Items/Combinations/c3()
	overlays += reel_result
	return "[result]"
/obj/Casino_Items/Slot_Machine/proc/Process_Results(m as mob, combination, coin_amount, luckynumber)
	var/amount = 0
	var/combinations_and_rewards = list("111" = rand(10500, 9000), "222" = rand(8000, 7500), "333" = rand(6500, 5500), "121" = rand(2500, 2300), "131" = rand(2000, 1700), "212" = rand(1500, 1200), "232" = rand(1000, 900), "313" = rand(800, 700), "323" = rand(600, 500))
	if(combination in combinations_and_rewards)
		amount = Calculate_Winnings(coin_amount, luckynumber, combinations_and_rewards[combination])
	Reset_Machine(m, amount)
/obj/Casino_Items/Slot_Machine/proc/Calculate_Winnings(coin_amount, luckynumber, base_amount)
	var/bonus = coin_amount >= 200 ? coin_amount * 3 : coin_amount
	if(coin_amount == luckynumber)
		return base_amount + bonus
	else return coin_amount
/obj/Casino_Items/Slot_Machine/proc/Reset_Machine(mob/Player/m as mob, amount)
	var/result_text
	sleep(10)
	overlays = null
	spinning = 0
	Casinocombo = list()
	if(!m)
		return
	if(amount > 0)
		result_text = "🎉 JACKPOT! 🎉 <br>You won <b>[round(amount)]</b> coins!"
		m.coins += round(amount)
		overlays += new/obj/Casino_Items/Jackpot()
	else result_text = "😢 Better luck next time. 😢"
	show_slot_browser(m, "", result_text, 1)
	m.Frozen = 0
	m.lucky_number = rand(10, 300)
/obj/Casino_Items/Slot_Machine/verb/Play()
	set src in oview(1)
	var/mob/Player/m = usr
	if(!Validate_Play(m))
		return
	m.lucky_number = rand(10, 300)
	show_slot_browser(m)
/obj/Casino_Items/Casino/Coins_Buy/DblClick()
	var/mob/Player/m = usr
	var/coin_amount = input("How many coins would you like to buy?\n 1 Coin = 2 Zenni", "Input Coins") as num|null
	if(m.zenni >= coin_amount * 2)
		m.AddGameLog("You bought <u>[coin_amount]</u> coins")
		m.zenni -= coin_amount * 2
		m.coins += coin_amount
	else
		m.AddGameLog("<font color=gray>You dont have enough money")
		return
/obj/Casino_Items/Casino/Boots_Buy/DblClick()
	var/mob/Player/m = usr
	if(m.coins >= cost)
		var/PickedList = list(new/obj/Clothing/Boots/Gold_Boots(), new/obj/Clothing/Boots/Aqua_Boots(), new/obj/Clothing/Boots/Black_Boots(), new/obj/Clothing/Boots/Dark_Blue_Boots(), new/obj/Clothing/Boots/Dark_Red_Boots(), new/obj/Clothing/Boots/Dark_Green_Boots(), new/obj/Clothing/Boots/White_Boots(), new/obj/Clothing/Boots/Turquoise_Boots(), new/obj/Clothing/Boots/Silver_Boots(), new/obj/Clothing/Boots/Lime_Boots(), new/obj/Clothing/Boots/Pink_Boots(), new/obj/Clothing/Boots/Purple_Boots(), new/obj/Clothing/Boots/Yellow_Boots())
		m.contents += pick(PickedList)
		m.coins -= cost
		m.AddGameLog("<font color=gray>You bought casino Boots!")
	else
		m.AddGameLog("<font color=gray>You need [cn(cost)] coins")
		return
/obj/Casino_Items/Casino/Capes_Buy/DblClick()
	var/mob/Player/m = usr
	if(m.coins >= cost)
		var/PickedList = list(new/obj/Clothing/Capes/Gold_Cape(), new/obj/Clothing/Capes/Aqua_Cape(), new/obj/Clothing/Capes/Black_Cape(), new/obj/Clothing/Capes/Dark_Blue_Cape(), new/obj/Clothing/Capes/Dark_Red_Cape(), new/obj/Clothing/Capes/Dark_Green_Cape(), new/obj/Clothing/Capes/White_Cape(), new/obj/Clothing/Capes/Turquoise_Cape(), new/obj/Clothing/Capes/Silver_Cape(), new/obj/Clothing/Capes/Lime_Cape(), new/obj/Clothing/Capes/Pink_Cape(), new/obj/Clothing/Capes/Purple_Cape(), new/obj/Clothing/Capes/Yellow_Cape())
		m.contents += pick(PickedList)
		m.coins -= cost
		m.AddGameLog("<font color=gray>You bought casino Cape!")
	else
		m.AddGameLog("<font color=gray>You need [cn(cost)] coins")
		return
/obj/Casino_Items/Casino/Gi_Buy/DblClick()
	var/mob/Player/m = usr
	if(m.coins >= cost)
		var/PickedList = list(new/obj/Clothing/Gi/Gold_Gi(), new/obj/Clothing/Gi/Aqua_Gi(), new/obj/Clothing/Gi/Black_Gi(), new/obj/Clothing/Gi/Dark_Blue_Gi(), new/obj/Clothing/Gi/Dark_Red_Gi(), new/obj/Clothing/Gi/Dark_Green_Gi(), new/obj/Clothing/Gi/White_Gi(), new/obj/Clothing/Gi/Turquoise_Gi(), new/obj/Clothing/Gi/Silver_Gi(), new/obj/Clothing/Gi/Lime_Gi(), new/obj/Clothing/Gi/Pink_Gi(), new/obj/Clothing/Gi/Purple_Gi(), new/obj/Clothing/Gi/Yellow_Gi())
		m.contents += pick(PickedList)
		m.coins -= cost
		m.AddGameLog("<font color=gray>You bought Gi Casino!")
	else
		m.AddGameLog("<font color=gray>You need [cn(cost)] coins")
		return
/obj/Casino_Items/Casino/Outfit_Buy/DblClick()
	var/mob/Player/m = usr
	if(m.coins >= cost)
		var/PickedList = list(new/obj/Clothing/Gi/Outfit_GokuGi(), new/obj/Clothing/Gi/Outfit_BrollyGi(), new/obj/Clothing/Gi/Outfit_GohanGi(), new/obj/Clothing/Gi/Outfit_GokuJrGi(), new/obj/Clothing/Gi/Outfit_Gogeta_Vest(), new/obj/Clothing/Gi/Outfit_Gotenks_Vest(), new/obj/Clothing/Gi/Outfit_Kai_Gi(), new/obj/Clothing/Gi/Outfit_Luigi_Gi(), new/obj/Clothing/Gi/Outfit_Mario_Gi(), new/obj/Clothing/Gi/Outfit_Megaman(), new/obj/Clothing/Gi/Outfit_Trunks_Gi(), new/obj/Clothing/Gi/Outfit_Waluigi_Gi(), new/obj/Clothing/Gi/Outfit_Wario_Gi(), new/obj/Clothing/Gi/Outfit_Yardrat_Gi(), new/obj/Clothing/Gi/Outfit_Vegeta_GT_Gi(), new/obj/Clothing/Gi/Outfit_KrillinGi())
		m.contents += pick(PickedList)
		m.coins -= cost
		m.AddGameLog("<font color=gray>You bought Casino Outfit!")
	else
		m.AddGameLog("<font color=gray>You need [cn(cost)] coins")
		return
/obj/Casino_Items/Casino/Gloves_Buy/DblClick()
	var/mob/Player/m = usr
	if(m.coins >= cost)
		var/PickedList = list(new/obj/Clothing/Gloves/Gold_Gloves(), new/obj/Clothing/Gloves/Aqua_Gloves(), new/obj/Clothing/Gloves/Black_Gloves(), new/obj/Clothing/Gloves/Dark_Blue_Gloves(), new/obj/Clothing/Gloves/Dark_Red_Gloves(), new/obj/Clothing/Gloves/Dark_Green_Gloves(), new/obj/Clothing/Gloves/White_Gloves(), new/obj/Clothing/Gloves/Turquoise_Gloves(), new/obj/Clothing/Gloves/Silver_Gloves(), new/obj/Clothing/Gloves/Lime_Gloves(), new/obj/Clothing/Gloves/Pink_Gloves(), new/obj/Clothing/Gloves/Purple_Gloves(), new/obj/Clothing/Gloves/Yellow_Gloves())
		m.contents += pick(PickedList)
		m.coins -= cost
		m.AddGameLog("<font color=gray>You bought Casino Gloves!")
	else
		m.AddGameLog("<font color=gray>You need [cn(cost)] coins")
		return
/obj/Casino_Items/Casino/Headband_Buy/DblClick()
	var/mob/Player/m = usr
	if(m.coins >= cost)
		var/PickedList = list(new/obj/Clothing/Headbands/Gold_Headband(), new/obj/Clothing/Headbands/Aqua_Headband(), new/obj/Clothing/Headbands/Black_Headband(), new/obj/Clothing/Headbands/Dark_Blue_Headband(), new/obj/Clothing/Headbands/Dark_Red_Headband(), new/obj/Clothing/Headbands/Dark_Green_Headband(), new/obj/Clothing/Headbands/White_Headband(), new/obj/Clothing/Headbands/Turquoise_Headband(), new/obj/Clothing/Headbands/Silver_Headband(), new/obj/Clothing/Headbands/Lime_Headband(), new/obj/Clothing/Headbands/Pink_Headband(), new/obj/Clothing/Headbands/Purple_Headband(), new/obj/Clothing/Headbands/Yellow_Headband())
		m.contents += pick(PickedList)
		m.coins -= cost
		m.AddGameLog("<font color=gray>You bought Casino Headbands!")
	else
		m.AddGameLog("<font color=gray>You need [cn(cost)] coins")
		return
/obj/Casino_Items/Casino/Jackets_Buy/DblClick()
	var/mob/Player/m = usr
	if(m.coins >= cost)
		var/PickedList = list(new/obj/Clothing/Jackets/Gold_Jacket(), new/obj/Clothing/Jackets/Aqua_Jacket(), new/obj/Clothing/Jackets/Black_Jacket(), new/obj/Clothing/Jackets/Dark_Blue_Jacket(), new/obj/Clothing/Jackets/Dark_Red_Jacket(), new/obj/Clothing/Jackets/Dark_Green_Jacket(), new/obj/Clothing/Jackets/White_Jacket(), new/obj/Clothing/Jackets/Turquoise_Jacket(), new/obj/Clothing/Jackets/Silver_Jacket(), new/obj/Clothing/Jackets/Lime_Jacket(), new/obj/Clothing/Jackets/Pink_Jacket(), new/obj/Clothing/Jackets/Purple_Jacket(), new/obj/Clothing/Jackets/Yellow_Jacket())
		m.contents += pick(PickedList)
		m.coins -= cost
		m.AddGameLog("<font color=gray>You bought Casino Jacket!")
	else
		m.AddGameLog("<font color=gray>You need [cn(cost)] coins")
		return
/obj/Casino_Items/Casino/Pants_Buy/DblClick()
	var/mob/Player/m = usr
	if(m.coins >= cost)
		var/PickedList = list(new/obj/Clothing/Pants/Gold_Pants(), new/obj/Clothing/Pants/Aqua_Pants(), new/obj/Clothing/Pants/Black_Pants(), new/obj/Clothing/Pants/Dark_Blue_Pants(), new/obj/Clothing/Pants/Dark_Red_Pants(), new/obj/Clothing/Pants/Dark_Green_Pants(), new/obj/Clothing/Pants/White_Pants(), new/obj/Clothing/Pants/Turquoise_Pants(), new/obj/Clothing/Pants/Silver_Pants(), new/obj/Clothing/Pants/Lime_Pants(), new/obj/Clothing/Pants/Pink_Pants(), new/obj/Clothing/Pants/Purple_Pants(), new/obj/Clothing/Pants/Yellow_Pants())
		m.contents += pick(PickedList)
		m.coins -= cost
		m.AddGameLog("<font color=gray>You bought Casino Pants!")
	else
		m.AddGameLog("<font color=gray>You need [cn(cost)] coins")
		return
/obj/Casino_Items/Casino/Hats_Buy/DblClick()
	var/mob/Player/m = usr
	if(m.coins >= cost)
		var/PickedList = list(new/obj/Clothing/Hats/Hat_Android_15(), new/obj/Clothing/Hats/Hat_Android_19(), new/obj/Clothing/Hats/Hat_Bass(), new/obj/Clothing/Hats/Hat_Batman_1(), new/obj/Clothing/Hats/Hat_Batman_2(), new/obj/Clothing/Hats/Hat_Black(), new/obj/Clothing/Hats/Hat_CC_Blue(), new/obj/Clothing/Hats/Hat_CC_Green(), new/obj/Clothing/Hats/Hat_CC_Orange(), new/obj/Clothing/Hats/Hat_CC_Red(), new/obj/Clothing/Hats/Hat_Luigi(), new/obj/Clothing/Hats/Hat_Mario(), new/obj/Clothing/Hats/Hat_Megaman(), new/obj/Clothing/Hats/Hat_MetaKnight(), new/obj/Clothing/Hats/Hat_Mushroom(), new/obj/Clothing/Hats/Hat_Mushroom_B(), new/obj/Clothing/Hats/Hat_Mushroom_G(), new/obj/Clothing/Hats/Hat_Mushroom_P(), new/obj/Clothing/Hats/Hat_Mushroom_R(), new/obj/Clothing/Hats/Hat_Oozaru(), new/obj/Clothing/Hats/Hat_OxKing_1(), new/obj/Clothing/Hats/Hat_OxKing_2(), new/obj/Clothing/Hats/Hat_Red_Ribbon(), new/obj/Clothing/Hats/Hat_Police(), new/obj/Clothing/Hats/Hat_Sunglasses(), new/obj/Clothing/Hats/Hat_Turben(), new/obj/Clothing/Hats/Hat_Waluigi(), new/obj/Clothing/Hats/Hat_Wario(), new/obj/Clothing/Hats/Hat_Zero())
		m.contents += pick(PickedList)
		m.coins -= cost
		m.AddGameLog("<font color=gray>You bought Casino Hats!")
	else
		m.AddGameLog("<font color=gray>You need [cn(cost)] coins")
		return
/obj/Casino_Items/Casino/Goggles_Buy/DblClick()
	var/mob/Player/m = usr
	if(m.coins >= cost)
		var/PickedList = list(new/obj/Clothing/Goggles/Gold_Goggles(), new/obj/Clothing/Goggles/Aqua_Goggles(), new/obj/Clothing/Goggles/Black_Goggles(), new/obj/Clothing/Goggles/Dark_Blue_Goggles(), new/obj/Clothing/Goggles/Dark_Red_Goggles(), new/obj/Clothing/Goggles/Dark_Green_Goggles(), new/obj/Clothing/Goggles/White_Goggles(), new/obj/Clothing/Goggles/Turquoise_Goggles(), new/obj/Clothing/Goggles/Silver_Goggles(), new/obj/Clothing/Goggles/Lime_Goggles(), new/obj/Clothing/Goggles/Pink_Goggles(), new/obj/Clothing/Goggles/Purple_Goggles(), new/obj/Clothing/Goggles/Yellow_Goggles())
		m.contents += pick(PickedList)
		m.coins -= cost
		m.AddGameLog("<font color=gray>You bought Casino Goggles!")
	else
		m.AddGameLog("<font color=gray>You need [cn(cost)] coins")
		return
/obj/Casino_Items/Casino/Vest_Buy/DblClick()
	var/mob/Player/m = usr
	if(m.coins >= cost)
		var/PickedList = list(new/obj/Clothing/Vests/Gold_Vest(), new/obj/Clothing/Vests/Aqua_Vest(), new/obj/Clothing/Vests/Black_Vest(), new/obj/Clothing/Vests/Dark_Blue_Vest(), new/obj/Clothing/Vests/Dark_Red_Vest(), new/obj/Clothing/Vests/Dark_Green_Vest(), new/obj/Clothing/Vests/White_Vest(), new/obj/Clothing/Vests/Turquoise_Vest(), new/obj/Clothing/Vests/Silver_Vest(), new/obj/Clothing/Vests/Lime_Vest(), new/obj/Clothing/Vests/Pink_Vest(), new/obj/Clothing/Vests/Purple_Vest(), new/obj/Clothing/Vests/Yellow_Vest())
		m.contents += pick(PickedList)
		m.coins -= cost
		m.AddGameLog("<font color=gray>You bought Casino Vest!")
	else
		m.AddGameLog("<font color=gray>You need [cn(cost)] coins")
		return
/obj/Casino_Items/Casino/Underclothing_Buy/DblClick()
	var/mob/Player/m = usr
	if(m.coins >= cost)
		var/PickedList = list(new/obj/Clothing/Underclothing/Gold_Underclothing(), new/obj/Clothing/Underclothing/Aqua_Underclothing(), new/obj/Clothing/Underclothing/Black_Underclothing(), new/obj/Clothing/Underclothing/Dark_Blue_Underclothing(), new/obj/Clothing/Underclothing/Dark_Red_Underclothing(), new/obj/Clothing/Underclothing/Dark_Green_Underclothing(), new/obj/Clothing/Underclothing/White_Underclothing(), new/obj/Clothing/Underclothing/Turquoise_Underclothing(), new/obj/Clothing/Underclothing/Silver_Underclothing(), new/obj/Clothing/Underclothing/Lime_Underclothing(), new/obj/Clothing/Underclothing/Pink_Underclothing(), new/obj/Clothing/Underclothing/Purple_Underclothing(), new/obj/Clothing/Underclothing/Yellow_Underclothing())
		m.contents += pick(PickedList)
		m.coins -= cost
		m.AddGameLog("<font color=gray>You bought Casino Underclothing!")
	else
		m.AddGameLog("<font color=gray>You need [cn(cost)] coins")
		return
/obj/Casino_Items/Casino/Ninja_Gi_Buy/DblClick()
	var/mob/Player/m = usr
	if(m.coins >= cost)
		var/PickedList = list(new/obj/Clothing/Ninja_Gi/Aqua_Ninja_Gi_1(), new/obj/Clothing/Ninja_Gi/Black_Ninja_Gi_1(), new/obj/Clothing/Ninja_Gi/Blue_Ninja_Gi_1(), new/obj/Clothing/Ninja_Gi/Dark_Blue_Ninja_Gi_1(), new/obj/Clothing/Ninja_Gi/Dark_Red_Ninja_Gi_1(), new/obj/Clothing/Ninja_Gi/Gold_Ninja_Gi_1(), new/obj/Clothing/Ninja_Gi/Green_Ninja_Gi_1(), new/obj/Clothing/Ninja_Gi/Lime_Ninja_Gi_1(), new/obj/Clothing/Ninja_Gi/Orange_Ninja_Gi_1(), new/obj/Clothing/Ninja_Gi/Pink_Ninja_Gi_1(), new/obj/Clothing/Ninja_Gi/Purple_Ninja_Gi_1(), new/obj/Clothing/Ninja_Gi/Red_Ninja_Gi_1(), new/obj/Clothing/Ninja_Gi/Silver_Ninja_Gi_1(), new/obj/Clothing/Ninja_Gi/Turquoise_Ninja_Gi_1(), new/obj/Clothing/Ninja_Gi/White_Ninja_Gi_1(), new/obj/Clothing/Ninja_Gi/Yellow_Ninja_Gi_1(), new/obj/Clothing/Ninja_Gi/Aqua_Ninja_Gi_2(), new/obj/Clothing/Ninja_Gi/Black_Ninja_Gi_2(), new/obj/Clothing/Ninja_Gi/Blue_Ninja_Gi_2(), new/obj/Clothing/Ninja_Gi/Dark_Blue_Ninja_Gi_2(), new/obj/Clothing/Ninja_Gi/Dark_Red_Ninja_Gi_2(), new/obj/Clothing/Ninja_Gi/Gold_Ninja_Gi_2(), new/obj/Clothing/Ninja_Gi/Green_Ninja_Gi_2(), new/obj/Clothing/Ninja_Gi/Lime_Ninja_Gi_2(), new/obj/Clothing/Ninja_Gi/Orange_Ninja_Gi_2(), new/obj/Clothing/Ninja_Gi/Pink_Ninja_Gi_2(), new/obj/Clothing/Ninja_Gi/Purple_Ninja_Gi_2(), new/obj/Clothing/Ninja_Gi/Red_Ninja_Gi_2(), new/obj/Clothing/Ninja_Gi/Silver_Ninja_Gi_2(), new/obj/Clothing/Ninja_Gi/Turquoise_Ninja_Gi_2(), new/obj/Clothing/Ninja_Gi/White_Ninja_Gi_2(), new/obj/Clothing/Ninja_Gi/Yellow_Ninja_Gi_2())
		m.contents += pick(PickedList)
		m.coins -= cost
		m.AddGameLog("<font color=gray>You bought Casino Ninja Gi!")
	else
		m.AddGameLog("<font color=gray>You need [cn(cost)] coins")
		return
/obj/Casino_Items/Casino/Casino_Saiyan_Armor_buy/DblClick()
	var/mob/Player/m = usr
	if(m.coins >= cost)
		var/PickedList = list(new/obj/Clothing/Saiyan_Armor/Aqua_Elite_Saiyan_Armor(), new/obj/Clothing/Saiyan_Armor/Aqua_Royal_Saiyan_Armor(), new/obj/Clothing/Saiyan_Armor/Bardock_Armor(), new/obj/Clothing/Saiyan_Armor/Black_Elite_Saiyan_Armor(), new/obj/Clothing/Saiyan_Armor/Black_Royal_Saiyan_Armor(), new/obj/Clothing/Saiyan_Armor/Black_Saiyan_Armor(), new/obj/Clothing/Saiyan_Armor/Blue_Elite_Saiyan_Armor(), new/obj/Clothing/Saiyan_Armor/Blue_Royal_Saiyan_Armor(), new/obj/Clothing/Saiyan_Armor/Blue_Saiyan_Armor(), new/obj/Clothing/Saiyan_Armor/Dark_Blue_Elite_Saiyan_Armor(), new/obj/Clothing/Saiyan_Armor/Dark_Blue_Royal_Saiyan_Armor(), new/obj/Clothing/Saiyan_Armor/Dark_Blue_Saiyan_Armor(), new/obj/Clothing/Saiyan_Armor/Dark_Green_Elite_Saiyan_Armor(), new/obj/Clothing/Saiyan_Armor/Dark_Green_Royal_Saiyan_Armor(), new/obj/Clothing/Saiyan_Armor/Dark_Green_Saiyan_Armor(), new/obj/Clothing/Saiyan_Armor/Dark_Red_Elite_Saiyan_Armor(), new/obj/Clothing/Saiyan_Armor/Dark_Red_Royal_Saiyan_Armor(), new/obj/Clothing/Saiyan_Armor/Dark_Red_Saiyan_Armor(), new/obj/Clothing/Saiyan_Armor/Frieza_Armor(), new/obj/Clothing/Saiyan_Armor/Gold_Elite_Saiyan_Armor(), new/obj/Clothing/Saiyan_Armor/Gold_Royal_Saiyan_Armor(), new/obj/Clothing/Saiyan_Armor/Gold_Saiyan_Armor(), new/obj/Clothing/Saiyan_Armor/Green_Elite_Saiyan_Armor(), new/obj/Clothing/Saiyan_Armor/Green_Royal_Saiyan_Armor(), new/obj/Clothing/Saiyan_Armor/Green_Saiyan_Armor(), new/obj/Clothing/Saiyan_Armor/Lime_Elite_Saiyan_Armor(), new/obj/Clothing/Saiyan_Armor/Lime_Royal_Saiyan_Armor(), new/obj/Clothing/Saiyan_Armor/Lime_Saiyan_Armor(), new/obj/Clothing/Saiyan_Armor/Orange_Elite_Saiyan_Armor(), new/obj/Clothing/Saiyan_Armor/Orange_Royal_Saiyan_Armor(), new/obj/Clothing/Saiyan_Armor/Orange_Saiyan_Armor(), new/obj/Clothing/Saiyan_Armor/Pink_Elite_Saiyan_Armor(), new/obj/Clothing/Saiyan_Armor/Pink_Royal_Saiyan_Armor(), new/obj/Clothing/Saiyan_Armor/Pink_Saiyan_Armor(), new/obj/Clothing/Saiyan_Armor/Prince_Vegeta_Armor(), new/obj/Clothing/Saiyan_Armor/Purple_Elite_Saiyan_Armor(), new/obj/Clothing/Saiyan_Armor/Purple_Royal_Saiyan_Armor(), new/obj/Clothing/Saiyan_Armor/Purple_Saiyan_Armor(), new/obj/Clothing/Saiyan_Armor/Red_Elite_Saiyan_Armor(), new/obj/Clothing/Saiyan_Armor/Red_Royal_Saiyan_Armor(), new/obj/Clothing/Saiyan_Armor/Red_Saiyan_Armor(), new/obj/Clothing/Saiyan_Armor/Saiyan_Armor_Basic(), new/obj/Clothing/Saiyan_Armor/Saiyan_Armor_Basic_Blue(), new/obj/Clothing/Saiyan_Armor/Saiyan_Armor_Basic_Green(), new/obj/Clothing/Saiyan_Armor/Saiyan_Armor_Basic_Purple(), new/obj/Clothing/Saiyan_Armor/Saiyan_Armor_Basic_Red(), new/obj/Clothing/Saiyan_Armor/Saiyan_Armor_Elite(), new/obj/Clothing/Saiyan_Armor/Saiyan_Armor_Elite_Black(), new/obj/Clothing/Saiyan_Armor/Saiyan_Armor_Elite_Blue(), new/obj/Clothing/Saiyan_Armor/Saiyan_Armor_Elite_Green(), new/obj/Clothing/Saiyan_Armor/Saiyan_Armor_Elite_Purple(), new/obj/Clothing/Saiyan_Armor/Saiyan_Armor_Elite_Red(), new/obj/Clothing/Saiyan_Armor/Silver_Elite_Saiyan_Armor(), new/obj/Clothing/Saiyan_Armor/Silver_Royal_Saiyan_Armor(), new/obj/Clothing/Saiyan_Armor/Silver_Saiyan_Armor(), new/obj/Clothing/Saiyan_Armor/Turquoise_Elite_Saiyan_Armor(), new/obj/Clothing/Saiyan_Armor/Turquoise_Royal_Saiyan_Armor(), new/obj/Clothing/Saiyan_Armor/Turquoise_Saiyan_Armor(), new/obj/Clothing/Saiyan_Armor/White_Elite_Saiyan_Armor(), new/obj/Clothing/Saiyan_Armor/White_Royal_Saiyan_Armor(), new/obj/Clothing/Saiyan_Armor/White_Saiyan_Armor(), new/obj/Clothing/Saiyan_Armor/Yellow_Elite_Saiyan_Armor(), new/obj/Clothing/Saiyan_Armor/Yellow_Royal_Saiyan_Armor(), new/obj/Clothing/Saiyan_Armor/Yellow_Saiyan_Armor())
		m.contents += pick(PickedList)
		m.coins -= cost
		m.AddGameLog("<font color=gray>You bought Casino Wings!")
	else
		m.AddGameLog("<font color=gray>You need [cn(cost)] coins")
		return
/obj/Casino_Items/Casino/Casino_Wings_Buy/DblClick()
	var/mob/Player/m = usr
	if(m.coins >= cost)
		var/PickedList = list(new/obj/Clothing/Wings/Blue_Shenron_Wings(), new/obj/Clothing/Wings/Green_Shenron_Wings(), new/obj/Clothing/Wings/Orange_Shenron_Wings(), new/obj/Clothing/Wings/Red_Shenron_Wings(), new/obj/Clothing/Wings/Aqua_Shenron_Wings(), new/obj/Clothing/Wings/Dark_Blue_Shenron_Wings(), new/obj/Clothing/Wings/Dark_Red_Shenron_Wings(), new/obj/Clothing/Wings/Dark_Green_Shenron_Wings(), new/obj/Clothing/Wings/White_Shenron_Wings(), new/obj/Clothing/Wings/Turquoise_Shenron_Wings(), new/obj/Clothing/Wings/Lime_Shenron_Wings(), new/obj/Clothing/Wings/Pink_Shenron_Wings(), new/obj/Clothing/Wings/Purple_Shenron_Wings(), new/obj/Clothing/Wings/Yellow_Shenron_Wings())
		m.contents += pick(PickedList)
		m.coins -= cost
		m.AddGameLog("<font color=gray>You bought Casino Wings!")
	else
		m.AddGameLog("<font color=gray>You need [cn(cost)] coins")
		return
/obj/Items/Crystals/New()
	..()
	if(!name)
		name = icon_state
/obj/Items/Crystals/verb/VERB_Use()
	set category = null
	var/mob/Player/m = usr
	if(!m || m.dead || m.arena || m.dazed || m.Frozen || m.inspace)
		return
	if(src in m.contents)
		UseCrystal(m)
		m.UpdateHud()
/obj/Items/proc/UseCrystal(mob/Player/m as mob)
	var/msg = "<font color=yellow>~The crystal glows brightly then disappears, you feel different"
	switch(name)
		if("Senzu Bean")
			m.ki = min(m.ki + round(m.maxki / 3), m.maxki)
			m.stamina = min(m.stamina + round(m.maxstamina / 3), m.maxstamina)
			m.powerlevel = min(m.powerlevel + round(m.maxpowerlevel / 2), m.maxpowerlevel)
		if("Exp Crystal")
			m.exp += round(m.maxexp / 4)
			m.Level_Up()
		if("Zenni Crystal")
			m.zenni += rand(250, 1250)
		if("Ki Crystal")
			m.ki = min(m.ki + round(m.maxki * 0.2), m.maxki)
		if("Stamina Crystal")
			m.stamina = min(m.stamina + round(m.maxstamina * 0.2), m.maxstamina)
	m.AddGameLog(msg)
	Amount--
	if(Amount <= 0)
		m.contents -= src
		m.UpdateBagNew()
		del(src)
		return
	else m.UpdateBagNew()
/obj/Items/Dragonballs/verb/VERB_Use()
	set category = null
	set hidden = 1
	var/mob/Player/m = usr
	if(db_type == "Earth" && m.planet != "Earth" || db_type == "Namek" && m.planet != "Namek")
		var/required_planet = db_type == "Earth" ? "Earth" : "Namek"
		m.AddGameLog("<font color=red>You cannot use [name] on [m.planet]. You must be on [required_planet].")
		return
	var/required_count = db_type == "Earth" ? 7 : 7
	var/current_count = 0
	for(var/obj/Items/Dragonballs/O in m.contents)
		if(O.db_type == db_type)
			current_count++
	if(current_count < required_count)
		m.AddGameLog("<font color=red>You need all 7 [db_type] Dragonballs to summon the dragon!")
		return
	if(CheckConditions(m))
		var/icon = db_type == "Earth" ? "Shenron.dmi" : "Porunga.dmi"
		ShowWishWindow(m, icon)
		if(db_type == "Earth")
			m.loc = locate(255, 37, 2)
		else if(db_type == "Namek")
			m.loc = locate(272, 37, 2)
		m.AddGameLog("<font color=yellow>You have been transported to the summoning site!")
/obj/Items/Dragonballs/verb/Get()
	set src in oview(0)
	var/mob/Player/m = usr
	for(var/obj/Items/Dragonballs/O in m.contents)
		if(O.db_type == db_type && O.icon_state == icon_state)
			m.AddGameLog("<font color=red>You already have [name]! You cannot pick it up again.")
			return
	var/obj/Items/Dragonballs/new_db = new type
	new_db.db_type = db_type
	new_db.icon_state = icon_state
	new_db.name = name
	new_db.icon = icon
	new_db.icon_state = icon_state
	m.contents += new_db
	m.AddGameLog("You picked up [new_db.name].")
	m.Check_Dragonballs(db_type)
	RelocateDragonball(src)
/obj/Items/Dragonballs/proc/UpdateDragonballState(state)
	var/db_list = db_type == "Earth" ? earth_dragonballs : namek_dragonballs
	var/index = text2num(icon_state)
	db_list[index] = state
/obj/Items/Dragonballs/proc/CheckConditions(mob/Player/m as mob)
	return !(m.safezone || m.dead || m.inspace || m.arena || m.questzone)
/obj/Items/Dragonballs/proc/ShowWishWindow(mob/Player/m as mob, icon)
	var/PortretIcon = icon
	winset(m, "WishWindow.Icon", "image=\"[PortretIcon]\"")
	winshow(m, "WishWindow", 1)
	winset(m, "WishWindow.slainbutton", "text=\"Slain\"")
	m.Frozen = 1
/obj/Items/Dragonballs/proc/RelocateDragonball(obj/Items/Dragonballs/DB as obj)
	var/range_x
	var/range_y
	var/map_z
	if(DB.db_type == "Earth")
		range_x = list(2, 349)
		range_y = list(2, 349)
		map_z = 1
	else if(DB.db_type == "Namek")
		range_x = list(201, 349)
		range_y = list(200, 349)
		map_z = 3
	var/randx = rand(range_x[1], range_x[2])
	var/randy = rand(range_y[1], range_y[2])
	DB.loc = locate(randx, randy, map_z)
/obj/Items/Guild_Objects/Guild_Approved/New()
	..()
	if(!guild_objects)
		guild_objects = list()
	if(!guild_objects.Find(src))
		guild_objects += src
/obj/Items/Guild_Objects/Guild_Approved/Del()
	if(guild_objects.Find(src))
		guild_objects -= src
	..()
/obj/Items/Guild_Objects/Guild_Unapproved/verb/GuildBuy(shop_ref as text)
	var/mob/Player/m = usr
	if(m.level < 100)
		m.AddGameLog("<font color=gray>You cannot create a guild until you are at least level 100")
		winshow(m, "MainWindow.shopChild", 0)
		m.Frozen = 0
		return
	if(m.guild)
		m.AddGameLog("<font color=gray>You must leave your guild before purchasing this item")
		winshow(m, "MainWindow.shopChild", 0)
		m.Frozen = 0
		return
	if(m.zenni < cost)
		m.AddGameLog("<font color=red>You don't have enough Zenni to buy [src]!")
		winshow(m, "MainWindow.shopChild", 0)
		m.Frozen = 0
		return
	if(locate(type) in m.contents)
		m.AddGameLog("<font color=gray>You already own [src], you can't buy another one.")
		winshow(m, "MainWindow.shopChild", 0)
		m.Frozen = 0
		return
	m.contents += new type()
	m.zenni -= cost
	sleep(10)
	if(m)
		winshow(m, "MainWindow.shopChild", 0)
		m.Frozen = 0
	m.AddGameLog("<font color=yellow>You bought [src] for [cn(cost)] Zenni!")
/obj/Items/Guild_Objects/Guild_Unapproved/verb/VERB_Use()
	var/visible
	var/mob/Player/m = usr
	if(!m.contents.Find(src))
		return
	if(m.guild)
		m.AddGameLog("<font color=gray>You must leave your guild before purchasing this item")
		return
	visible = winget(m, "guildCreation", "is-visible")
	if(visible == "true")
		m.AddGameLog("<font color=red>You are already editing this guild charter.")
		return
	m.OpengCreationWindow()
/obj/GuildBase/Click()
	set category = "War"
	set src in oview(1)
	var/visible
	var/mob/Player/m = usr
	m.ShowBaseCaptureUI(src)
	visible = winget(m, "playerInfo", "is-visible")
	if(visible == "true")
		winshow(m, "MainWindow.terminalChild", 0)
	else winshow(m, "MainWindow.terminalChild", 1)
/obj/GuildBase/proc/StartCapturing(mob/Player/P as mob)
	set waitfor = 0
	Capping = 1
	icon_state = "Terminal-Cap"
	sleep(200)
	if(Capping)
		icon_state = "Terminal-Norm"
		Capping = 0
		var/obj/Items/Guild_Objects/Guild_Approved/G
		for(G in guild_objects)
			if(G.name == P.guildname)
				G.guild_owned = 1
				break
		if(G)
			for(var/mob/Player/M in logged_in_players)
				M.AddChatMessage("\n\t\t\t\t\t\t<div style='\n\t\t\t\t\t\t\tbackground: linear-gradient(90deg, #1e1e1e, #2b1a1a);\n\t\t\t\t\t\t\tpadding: 6px 10px;\n\t\t\t\t\t\t\tborder: 1px solid gold;\n\t\t\t\t\t\t\tborder-radius: 8px;\n\t\t\t\t\t\t\tcolor: gold;\n\t\t\t\t\t\t\tfont-weight: bold;\n\t\t\t\t\t\t\ttext-align: center;\n\t\t\t\t\t\t\tfont-size: 9px;\n\t\t\t\t\t\t\tfont-family: Orbitron, sans-serif;\n\t\t\t\t\t\t\tbox-shadow: 0 0 6px rgba(255, 215, 0, 0.5);\n\t\t\t\t\t\t\tanimation: pulseGlow 1.5s infinite;\n\t\t\t\t\t\t'>\n\t\t\t\t\t\t\t<span style='font-size: 13px; color: #ff4444;'>⚔️</span>\n\t\t\t\t\t\t\t<span style='color: #ffffff;'> Guild Base </span>\n\t\t\t\t\t\t\t<span style='color: #00ff88;'> Captured by </span>\n\t\t\t\t\t\t\t<span style='color: gold;'>[G.name]</span>\n\t\t\t\t\t\t\t<span style='font-size: 13px; color: #ff4444;'>⚔️</span>\n\t\t\t\t\t\t</div>\n\n\t\t\t\t\t\t<style>\n\t\t\t\t\t\t@keyframes pulseGlow {\n\t\t\t\t\t\t\t0% { box-shadow: 0 0 6px rgba(255, 215, 0, 0.5); }\n\t\t\t\t\t\t\t50% { box-shadow: 0 0 10px rgba(255, 215, 0, 0.9); }\n\t\t\t\t\t\t\t100% { box-shadow: 0 0 6px rgba(255, 215, 0, 0.5); }\n\t\t\t\t\t\t}\n\t\t\t\t\t\t</style>\n\t\t\t\t\t\t")
/obj/beams/Trails/Move()
	if(!can_move)
		return 0
	var/old_loc = get_turf(src)
	. = ..()
	if(!. || !old_loc)
		return
	var/atom/movable/O = get_trail_segment()
	if(!O)
		return
	O.icon_state = initial(icon_state)
	O.dir = dir
	O.loc = old_loc
	trails += O
	if(max_trails && length(trails) > max_trails)
		var/old = trails[1]
		trails.Cut(1, 2)
		return_trail_segment(old)
/obj/beams/Trails/Del()
	for(var/obj/beams/TrailSegment/O in trails)
		return_trail_segment(O)
	trails = null
	return_beam(src)
/obj/beams/Trails/KiSword/Bump()
	return 0
/obj/beams/Trails/KiSword/Move()
	if(!can_move)
		return 0
	if(!..())
		return 0
	for(var/mob/m in view(src, 0))
		HandleCollision(m, src)
	return 1
/obj/beams/Move()
	if(!can_move)
		return 0
	if(!owner || --length <= 0)
		del(src)
		return
		return 0
	return ..()
/obj/beams/Bump(A)
	HandleCollision(A, src)
	return ..()
/obj/beams/Del()
	return_beam(src)
	return
/obj/beams/CrusherBall/Bump(A)
	if(istype(A, /mob))
		var/mob/target = A
		target.Daze()
	..()
/obj/beams/Focused_Punch/Bump(A)
	if(istype(A, /mob))
		var/mob/target = A
		var/mob/Player/pl = owner
		var/obj/Technique/B = pl.learnedTechniques["DazinStrike"]
		if(B)
			var/dazeChance = 8 + (B.updateLevel - 1) * 2
			if(prob(dazeChance))
				target.Daze()
	..()
/obj/beams/Ki_Punch/Bump()
	return 0
/obj/beams/Ki_Punch/Move()
	if(!can_move)
		return 0
	if(!..())
		return 0
	for(var/mob/m in view(src, 0))
		if(!hit_mobs.Find(m))
			hit_mobs.Add(m)
			HandleCollision(m, src)
	return 1
/obj/beams/Wolf_Fang_Fist/Bump(A)
	if(istype(A, /mob))
		var/target = A
		flick("Attack", owner)
		owner.loc = get_step(target:loc, turn(dir, 180))
	..()
/obj/beams/Dynamite_Punch/Bump(A)
	if(istype(A, /mob))
		var/mob/target = A
		target.Daze()
	..()
/obj/beams/Energy_Rings/Bump(A)
	if(ismob(A))
		var/mob/L = A
		if(!L.ringed)
			var/mob/Player/pl = owner
			var/obj/Technique/T = pl.learnedTechniques["EnergyRings"]
			var/duration = rand(15, 20) + (T ? T.updateLevel : 0)
			ApplyOverlayEffect(L, 'EnergyRing.dmi', duration)
	..()
/obj/beams/Energy_Ball/Bump(A)
	if(ismob(A))
		var/mob/L = A
		if(!L.ringed)
			var/mob/Player/pl = owner
			var/obj/Technique/T = pl.learnedTechniques["EnergyBall"]
			var/duration = rand(15, 20) + (T ? T.updateLevel : 0)
			ApplyOverlayEffect(L, 'EnergyBall.dmi', duration)
	..()
/obj/beams/Shock_Wave/Bump()
	return 0
/obj/beams/Shock_Wave/Move()
	if(!can_move)
		return 0
	if(!..())
		return 0
	for(var/mob/m in view(src, 0))
		if(!hit_mobs.Find(m))
			hit_mobs.Add(m)
			HandleCollision(m, src)
	return 1
/obj/beams/Confuse_Wave/Bump(A)
	if(istype(A, /mob))
		var/mob/target = A
		target.Confuse()
	..()
/obj/AuraManager/proc/AddAura(mob/Player/M as mob, aura_type)
	var/aura_icons = aura_icon_paths[aura_type]
	if(!aura_icons)
		return null
	var/obj/Aura/aura_instance = new()
	aura_instance.CreateAura(M, aura_type)
	M.vis_contents += aura_instance
	M.active_auras[aura_type] = aura_instance
	return aura_instance
/obj/AuraManager/proc/RemoveAura(mob/Player/M as mob, aura_type)
	var/obj/Aura/A = M.active_auras[aura_type]
	if(!A)
		return
	for(var/obj/Aura/Part/P in A.aura_parts)
		M.vis_contents -= P
		del(P)
	M.active_auras -= aura_type
	del(A)
/obj/AuraManager/proc/RemoveAllAuras(mob/Player/M as mob)
	for(var/aura_type in M.active_auras)
		RemoveAura(M, aura_type)
/obj/Aura/proc/CreateAura(image/M as mob, aura_type)
	var/aura_icons = aura_icon_paths[aura_type]
	if(!aura_icons)
		return
	var/obj/Aura/Part/center_part = new()
	center_part.icon = aura_icons["M"]
	center_part.layer = 4
	M.vis_contents += center_part
	aura_parts += center_part
	if(aura_icons["N"] && !aura_icons["S"])
		var/obj/Aura/Part/north_part = new()
		north_part.icon = aura_icons["N"]
		north_part.pixel_y = 32
		north_part.layer = 4
		M.vis_contents += north_part
		aura_parts += north_part
		return
	var/directions = list("N" = list("offset_y" = 32, "suffix" = "N"), "S" = list("offset_y" = -32, "suffix" = "S"), "E" = list("offset_x" = 32, "suffix" = "E"), "W" = list("offset_x" = -32, "suffix" = "W"))
	center_part.icon_state = "Fly"
	for(var/dir in directions)
		if(aura_icons[dir])
			var/dir_data = directions[dir]
			var/obj/Aura/Part/part = new()
			part.icon = aura_icons[dir]
			part.layer = 4
			part.icon_state = "Fly"
			if(dir_data["offset_y"])
				part.pixel_y = dir_data["offset_y"]
			if(dir_data["offset_x"])
				part.pixel_x = dir_data["offset_x"]
			M.vis_contents += part
			aura_parts += part
/obj/Hud/Net/Click()
	var/mob/Player/pl = usr
	var/mob/Monsters/Rabbit/target = locate() in get_step(pl, pl.dir)
	if(target && target.powerlevel == target.maxpowerlevel)
		var/datum/Quest/Q = pl.quests["PolicemanQuest"]
		if(Q.quest_state == "InProgress")
			var/datum/QuestObjective/KillObjective/objective = locate() in Q.objectives
			if(objective)
				if(objective.target_type == target.myName)
					if(objective.current_count == objective.target_count)
						return
					if(prob(Q.questProb))
						objective.current_count++
						pl.AddGameLog("You caught <font color=yellow>'[objective.target_type]'</font color>!", "green")
						Q.CheckProgress(pl)
						var/visible = winget(pl, "questBookChild", "is-visible")
						if(visible == "true")
							pl.UpdateQuestBrowserProgress("PolicemanQuest", objective.current_count, objective.target_count)
						Schedule_Respawn(target)
						pl.exp += 40
						show_damage(pl, "Exp + 40", "#DDA0DD", "Calibri", 3, 160, -70, 30, 15, 5, pl.client, 1, 0)
						pl.UpdateHud()
						pl.Level_Up()
					else
						show_damage(pl, "Miss", "#CCCCCC", "Verdana", 3, 70, rand(-8, 8), 5, 8, 10, pl.client, 1, 1)
						target.powerlevel--
/obj/Hud/Catch/Click()
	var/mob/Player/pl = usr
	pl.Catch()
/obj/Hud/Catch2/Click()
	var/mob/Player/pl = usr
	pl.Catch2()
/obj/Hud/Hammer/Click()
	var/mob/Player/pl = usr
	pl.Hammer()
/obj/NPC/Bubble_Gum/New()
	..()
	home_loc = loc
/obj/NPC/Bubble_Gum/proc/StartWandering()
	if(is_wandering)
		return
	is_wandering = 1
	spawn(0)
		wanderState()
/obj/NPC/Bubble_Gum/proc/StopWandering()
	if(!is_wandering)
		return
	is_wandering = 0
	walk(src, 0)
	loc = home_loc
/obj/NPC/Bubble_Gum/proc/wanderState()
	while(is_wandering)
		if(onGrandKaiPlanet.len == 0)
			StopWandering()
			return 0
		walk_rand(src)
		sleep(15)
/obj/NPC/Bubbles/New()
	..()
	home_loc = loc
/obj/NPC/Bubbles/proc/StartWandering()
	if(is_wandering)
		return
	is_wandering = 1
	spawn(0)
		wanderState()
/obj/NPC/Bubbles/proc/StopWandering()
	if(!is_wandering)
		return
	if(onKaiPlanet.len > 0)
		return
	is_wandering = 0
	walk(src, 0)
	loc = home_loc
	dir = 2
/obj/NPC/Bubbles/proc/wanderState()
	walk_rand(src)
	while(is_wandering)
		if(onKaiPlanet.len == 0)
			StopWandering()
			return 0
		sleep(20)
/obj/NPC/Gregory_Speed/New()
	..()
	home_loc = loc
/obj/NPC/Gregory_Speed/proc/StartWandering()
	if(is_wandering)
		return
	is_wandering = 1
	spawn(0)
		wanderState()
/obj/NPC/Gregory_Speed/proc/StopWandering()
	if(!is_wandering)
		return
	is_wandering = 0
	walk(src, 0)
	loc = home_loc
/obj/NPC/Gregory_Speed/proc/wanderState()
	while(is_wandering)
		if(onGregoryPlanet.len == 0)
			StopWandering()
			return 0
		walk_rand(src)
		sleep(10)
/obj/NPC/Casino_Shopkeeper/New()
	ShopList += new/obj/Casino_Items/Casino/Coins_Buy()
	ShopList += new/obj/Casino_Items/Casino/Boots_Buy()
	ShopList += new/obj/Casino_Items/Casino/Pants_Buy()
	ShopList += new/obj/Casino_Items/Casino/Gloves_Buy()
	ShopList += new/obj/Casino_Items/Casino/Underclothing_Buy()
	ShopList += new/obj/Casino_Items/Casino/Capes_Buy()
	ShopList += new/obj/Casino_Items/Casino/Vest_Buy()
	ShopList += new/obj/Casino_Items/Casino/Gi_Buy()
	ShopList += new/obj/Casino_Items/Casino/Jackets_Buy()
	ShopList += new/obj/Casino_Items/Casino/Goggles_Buy()
	ShopList += new/obj/Casino_Items/Casino/Headband_Buy()
	ShopList += new/obj/Casino_Items/Casino/Ninja_Gi_Buy()
	ShopList += new/obj/Casino_Items/Casino/Hats_Buy()
	ShopList += new/obj/Casino_Items/Casino/Outfit_Buy()
	ShopList += new/obj/Casino_Items/Casino/Casino_Saiyan_Armor_buy()
	ShopList += new/obj/Casino_Items/Casino/Casino_Wings_Buy()
	..()
/obj/NPC/Click()
	var/mob/Player/m = usr
	if(m in oview(src, 2))
		winshow(m, "MainWindow.shopChild", 1)
		winset(m, "ShopWindow.InfoShop", "text=\"[name]\"")
		m.UpdateCasinoWindow(src)
		m.Frozen = 1
/obj/Npcs/New()
	overlays += 'InfoMark.dmi'
	..()
/obj/Npcs/KingYamma/New()
	bound_width = 5 * world.icon_size
	bound_height = 4 * world.icon_size
/obj/QuestItem/New()
	overlays += 'QuestMark.dmi'
	..()
/obj/QuestItem/PoliceMan/New()
	..()
	overlays += 'Hat_Police.dmi'
	overlays += 'Blue_Gi.dmi'
	overlays += 'Blue_Pants.dmi'
	overlays += 'Black_Boots.dmi'
	overlays += 'Black_Gloves.dmi'
/obj/Clothing/proc/VERB_Wear()
	Wear()
/obj/Clothing/proc/VERB_Drop()
	Drop()
/obj/Clothing/proc/VERB_Buy(ref)
	Buy(ref)
/obj/Clothing/proc/VERB_Sell()
	Sell()
/obj/Clothing/verb/Sell()
	set category = null
	var/mob/Player/m = usr
	var/O = locate(type) in m.contents
	if(O)
		var/moneygainback = round(cost / 2)
		m.AddGameLog("You sold [src]")
		m.zenni += moneygainback
		if(O:Amount > 1)
			O:Amount--
			m.Frozen = 0
			return 1
		else
			m.Frozen = 0
			m.contents -= src
			var/category_path = "[type]"
			var/category_start = length("/obj/Clothing/") + 1
			var/category_end = findtext(category_path, "/", category_start)
			var/category_name = category_end ? copytext(category_path, category_start, category_end) : copytext(category_path, category_start)
			if(category_name in m.myClothes)
				var/category_overlays = m.myClothes[category_name]
				if(icon in category_overlays)
					m.overlays -= icon
					category_overlays -= icon
					if(!category_overlays:len)
						m.myClothes -= category_name
			del(src)
			return
			return 0
/obj/Clothing/verb/Buy(shop_ref as text)
	set category = null
	set hidden = 1
	set waitfor = 0
	var/mob/Player/m = usr
	if(m.zenni >= cost)
		var/O = locate(type) in m.contents
		if(!isnull(O))
			m.zenni -= cost
			O:Amount += 1
			var/c = locate(shop_ref)
			if(c)
				sleep(10)
				if(m)
					m.UpdateShopWindow(c)
			m.AddGameLog("You bought [src] for [cn(cost)] Zenni")
			return 1
		else
			m.zenni -= cost
			m.contents += new type()
			var/c = locate(shop_ref)
			if(c)
				sleep(10)
				if(m)
					m.UpdateShopWindow(c)
			m.AddGameLog("You bought [src] for [cn(cost)] Zenni")
			return 0
	else
		m.AddGameLog("<font color=gray>You don't have enough zenni to buy [src]")
		return
/obj/Clothing/verb/Drop()
	set category = null
	set hidden = 1
	var/mob/Player/m = usr
	var/O = locate(type) in m.contents
	var/category_path = "[type]"
	var/category_start = length("/obj/Clothing/") + 1
	var/category_end = findtext(category_path, "/", category_start)
	var/category_name = category_end ? copytext(category_path, category_start, category_end) : copytext(category_path, category_start)
	if(m.Frozen)
		return
	if(O)
		if(category_name in m.myClothes)
			var/category_overlays = m.myClothes[category_name]
			if(icon in category_overlays)
				m.overlays -= icon
				category_overlays -= icon
				if(!category_overlays:len)
					m.myClothes -= category_name
		if(O:Amount > 1)
			O:Amount--
			var/atom/movable/l = new type
			l.loc = m.loc
			worn = 0
			m.UpdateItemAmount(l)
			return 1
		else
			m.contents -= src
			loc = m.loc
			worn = 0
			m.UpdateBag()
			return 0
/obj/Clothing/verb/Wear()
	set category = null
	set hidden = 1
	var/mob/Player/m = usr
	var/category_path = "[type]"
	var/category_start = length("/obj/Clothing/") + 1
	var/category_end = findtext(category_path, "/", category_start)
	var/category_name = category_end ? copytext(category_path, category_start, category_end) : copytext(category_path, category_start)
	if(!worn)
		worn = 1
		if(!(category_name in m.myClothes))
			m.myClothes[category_name] = list()
		m.myClothes[category_name] += icon
		m.overlays += icon
	else
		worn = 0
		if(category_name in m.myClothes)
			var/category_overlays = m.myClothes[category_name]
			if(icon in category_overlays)
				m.overlays -= icon
				category_overlays -= icon
				if(!category_overlays:len)
					m.myClothes -= category_name
/obj/Clothing/verb/Get()
	set category = null
	set src in oview(1)
	var/mob/Player/m = usr
	if(m.Frozen)
		return
	var/O = locate(type) in m.contents
	if(!isnull(O))
		O:Amount += Amount
		loc = null
		m.UpdateBag()
		m.AddGameLog("You picked up [src]")
		m.UpdateItemAmount(O)
		return 1
	else
		m.contents += src
		m.AddGameLog("You picked up [src]")
		m.UpdateBag()
		return 0
/obj/ClothesShop/Boots_Clothing_Shopkeeper/New()
	ShopList += list(new/obj/Clothing/Boots/Blue_Boots(), new/obj/Clothing/Boots/Green_Boots(), new/obj/Clothing/Boots/Orange_Boots(), new/obj/Clothing/Boots/Red_Boots())
	..()
/obj/ClothesShop/Capes_Clothing_Shopkeeper/New()
	ShopList += list(new/obj/Clothing/Capes/Blue_Cape(), new/obj/Clothing/Capes/Green_Cape(), new/obj/Clothing/Capes/Orange_Cape(), new/obj/Clothing/Capes/Red_Cape())
	..()
/obj/ClothesShop/Gi_Clothing_Shopkeeper/New()
	ShopList += list(new/obj/Clothing/Gi/Blue_Gi(), new/obj/Clothing/Gi/Green_Gi(), new/obj/Clothing/Gi/Orange_Gi(), new/obj/Clothing/Gi/Red_Gi())
	..()
/obj/ClothesShop/Gloves_Clothing_Shopkeeper/New()
	ShopList += list(new/obj/Clothing/Gloves/Blue_Gloves(), new/obj/Clothing/Gloves/Green_Gloves(), new/obj/Clothing/Gloves/Orange_Gloves(), new/obj/Clothing/Gloves/Red_Gloves())
	..()
/obj/ClothesShop/Headbands_Clothing_Shopkeeper/New()
	ShopList += list(new/obj/Clothing/Headbands/Blue_Headband(), new/obj/Clothing/Headbands/Green_Headband(), new/obj/Clothing/Headbands/Orange_Headband(), new/obj/Clothing/Headbands/Red_Headband())
	..()
/obj/ClothesShop/Jackets_Clothing_Shopkeeper/New()
	ShopList += list(new/obj/Clothing/Jackets/Blue_Jacket(), new/obj/Clothing/Jackets/Green_Jacket(), new/obj/Clothing/Jackets/Orange_Jacket(), new/obj/Clothing/Jackets/Red_Jacket())
	..()
/obj/ClothesShop/Pants_Clothing_Shopkeeper/New()
	ShopList += list(new/obj/Clothing/Pants/Blue_Pants(), new/obj/Clothing/Pants/Green_Pants(), new/obj/Clothing/Pants/Orange_Pants(), new/obj/Clothing/Pants/Red_Pants())
	..()
/obj/ClothesShop/Underpants_Clothing_Shopkeeper/New()
	ShopList += list(new/obj/Clothing/Underclothing/Blue_Underclothing(), new/obj/Clothing/Underclothing/Green_Underclothing(), new/obj/Clothing/Underclothing/Orange_Underclothing(), new/obj/Clothing/Underclothing/Red_Underclothing())
	..()
/obj/ClothesShop/Vests_Clothing_Shopkeeper/New()
	ShopList += list(new/obj/Clothing/Vests/Blue_Vest(), new/obj/Clothing/Vests/Green_Vest(), new/obj/Clothing/Vests/Orange_Vest(), new/obj/Clothing/Vests/Red_Vest())
	..()
/obj/ClothesShop/Goggles_Shopkeeper/New()
	ShopList += list(new/obj/Clothing/Goggles/Blue_Goggles(), new/obj/Clothing/Goggles/Green_Goggles(), new/obj/Clothing/Goggles/Orange_Goggles(), new/obj/Clothing/Goggles/Red_Goggles())
	..()
/obj/ClothesShop/Guild_Shopkeeper/New()
	ShopList += new/obj/Items/Guild_Objects/Guild_Unapproved()
	..()
/obj/Planets/New(cost_val, icon_state_val, x_val, y_val, z_val)
	cost = cost_val
	icon_state = icon_state_val
	target_x = x_val
	target_y = y_val
	target_z = z_val
	..()
/obj/Planets/proc/VERB_Travel()
	Travel()
/obj/Planets/Earth/New()
	..(0, "Earth", 90, 231, 1)
/obj/Planets/Vegeta/New()
	..(50, "Vegeta", 24, 342, 3)
/obj/Planets/Namek/New()
	..(100, "Namek", 289, 334, 3)
/obj/Planets/Frieza_79/New()
	..(150, "Frieza 79", 21, 177, 3)
/obj/Planets/Kaioshin/New()
	..(200, "Kaioshin", 184, 206, 4)
/obj/Planets/M2/New()
	..(250, "M2", 286, 62, 3)
/obj/Planets/Bebi/New()
	..(300, "Bebi", 21, 309, 4)
/obj/Planets/Yardrat/New()
	..(0, "Yardrat", 84, 219, 4)
/obj/Planets/verb/Travel()
	set hidden = 1
	var/mob/Player/m = usr
	if(m.inspace)
		return
	if(m.zenni < cost)
		m.AddGameLog("You need [cost] Zenni to travel to [src]. You only have [m.zenni].")
		return
	m.inspace = 1
	TravelEffect(m, target_x, target_y, target_z, icon_state)
	m.AddGameLog("You are traveling to [src]")
/obj/SpaceShips/proc/AddPlanetsExcept(exclude_type)
	ShopList = list()
	for(var/obj/Planets/planet in list(new/obj/Planets/Earth(), new/obj/Planets/Vegeta(), new/obj/Planets/Namek(), new/obj/Planets/Frieza_79(), new/obj/Planets/Kaioshin(), new/obj/Planets/M2(), new/obj/Planets/Bebi(), new/obj/Planets/Yardrat()))
		if(!istype(planet, exclude_type))
			ShopList += planet
/obj/SpaceShips/EarthLunchPad/New()
	AddPlanetsExcept(/obj/Planets/Earth)
	..()
/obj/SpaceShips/VegetaLunchPad/New()
	AddPlanetsExcept(/obj/Planets/Vegeta)
	..()
/obj/SpaceShips/NamekLunchPad/New()
	AddPlanetsExcept(/obj/Planets/Namek)
	..()
/obj/SpaceShips/Frieza_79LunchPad/New()
	AddPlanetsExcept(/obj/Planets/Frieza_79)
	..()
/obj/SpaceShips/KaioshinLunchPad/New()
	AddPlanetsExcept(/obj/Planets/Kaioshin)
	..()
/obj/SpaceShips/M2LunchPad/New()
	AddPlanetsExcept(/obj/Planets/M2)
	..()
/obj/SpaceShips/BebiLunchPad/New()
	AddPlanetsExcept(/obj/Planets/Bebi)
	..()
/obj/SpaceShips/YardratLunchPad/New()
	AddPlanetsExcept(/obj/Planets/Yardrat)
	..()
/obj/Barber/New()
	icon = pick('White.dmi', 'Tan.dmi', 'Brown.dmi')
	overlays += pick('Hair_Goku.dmi', 'Hair_Vegeta.dmi', 'Hair_Krillin.dmi', 'Hair_Hercule.dmi', 'Hair_KaiLong.dmi', 'Hair_A13.dmi')
	overlays += pick('Black_Gi.dmi', 'Green_Gi.dmi', 'Yellow_Gi.dmi', 'Red_Gi.dmi', 'Orange_Gi.dmi', 'Purple_Gi.dmi', 'Blue_Gi.dmi')
	overlays += pick('Green_Jacket.dmi', 'Red_Jacket.dmi', 'Yellow_Jacket.dmi', 'Blue_Jacket.dmi', 'Black_Jacket.dmi', 'Orange_Jacket.dmi', 'Purple_Jacket.dmi')
	overlays += pick('Yellow_Pants.dmi', 'Blue_Pants.dmi', 'Black_Pants.dmi', 'Orange_Pants.dmi', 'Green_Pants.dmi', 'Purple_Pants.dmi', 'Red_Pants.dmi')
/obj/Barber/Click()
	var/mob/Player/m = usr
	m = locate() in oview(src, 1)
	if(m)
		m.dir = 2
		if(m.race in hairless_races)
			m.AddGameLog("<font color=gray>You cannot change hair.")
			return
		m.Frozen = 1
		m.overlays -= m.hair
		var/choices = hair_choices[m.race]
		var/choice = input(m, "What type of hair would you like?", "Hair Type") in choices
		if(choice)
			m.hairstyle = choice
			m.hair = choices[choice]
			if(m.hairstyle != "Bald")
				var/haircolor = input("What color do you want your hair to be?", "Hair Color") as color
				m.hair += haircolor
				m.overlays += m.hair
			var/keep = alert("Do you wish to keep this hair?", "Hair", "Yes", "No")
			if(keep == "No")
				m.overlays -= m.hair
		m.Frozen = 0
/obj/Battle/Explosions/Fire/New(T as turf)
	..()
	if(T)
		T:overlays -= src
	life = animation_length * frame_delay
	flick("Fire", src)
	DeleteAfterAnimation()
/obj/Battle/Explosions/Fire/proc/DeleteAfterAnimation()
	set waitfor = 0
	sleep(animation_length * frame_delay)
	del(src)
	return
/obj/Technique/New()
	fullcooldown = cooldown
/obj/Technique/proc/Add_Cooldown(m as mob)
	if(!m)
		return
	if(remaining_cooldown <= 0)
		remaining_cooldown = cooldown
		cooldown_start_time = world.time
		last_decrement_time = world.time
	if(!(m in players_with_cooldowns))
		players_with_cooldowns += m
/obj/Technique/proc/Get_Remaining_Cooldown()
	if(remaining_cooldown == 0)
		return 0
	if(world.time - last_decrement_time >= 1)
		remaining_cooldown = max(0, remaining_cooldown - 1)
		last_decrement_time = world.time
	if(remaining_cooldown <= 0)
		cooldown_start_time = 0
		remaining_cooldown = 0
	return remaining_cooldown
/obj/zenni_Bag/zenni_Pouch/verb/Get()
	set src in oview(0)
	var/mob/Player/m = usr
	m.zenni += amount
	m.AddGameLog(m, "You pick up [cn(amount)] zenni")
	del(src)
	return
/obj/Hud/New(client/c, layer_override=-1)
	screen_loc = text_position
	transform = matrix() * hud_size
	layer = layer_override != -1 ? layer_override : layer
	if(c)
		c.screen += src
/obj/Hud/Net/New(client/c, layer_override=-1)
	screen_loc = text_position
	transform = matrix() * 1
	layer = layer_override != -1 ? layer_override : layer
	if(c)
		c.screen += src
/obj/Hud/Catch/New(client/c, layer_override=-1)
	screen_loc = text_position
	transform = matrix() * 1
	layer = layer_override != -1 ? layer_override : layer
	if(c)
		c.screen += src
/obj/Hud/Catch2/New(client/c, layer_override=-1)
	screen_loc = text_position
	transform = matrix() * 1
	layer = layer_override != -1 ? layer_override : layer
	if(c)
		c.screen += src
/obj/Hud/Hammer/New(client/c, layer_override=-1)
	screen_loc = text_position
	transform = matrix() * 1
	layer = layer_override != -1 ? layer_override : layer
	if(c)
		c.screen += src
/obj/NPC/Bubble_Gum/Move(NewLoc as turf, Dir=0, step_x=0, step_y=0)
	if(!is_wandering)
		return 0
	glide_size = pixel_step_size
	var/d = Dir & Dir - 1
	if(d)
		Dir = rand(1) ? d : Dir ^ d
		NewLoc = get_step(src, Dir)
	. = ..(NewLoc, Dir, step_x, step_y)
/obj/NPC/Bubbles/Move(NewLoc as turf, Dir=0, step_x=0, step_y=0)
	if(!is_wandering)
		return 0
	glide_size = pixel_step_size
	var/d = Dir & Dir - 1
	if(d)
		Dir = rand(1) ? d : Dir ^ d
		NewLoc = get_step(src, Dir)
	. = ..(NewLoc, Dir, step_x, step_y)
/obj/NPC/Gregory_Speed/Move(NewLoc as turf, Dir=0, step_x=0, step_y=0)
	if(!is_wandering)
		return 0
	glide_size = pixel_step_size
	var/d = Dir & Dir - 1
	if(d)
		Dir = rand(1) ? d : Dir ^ d
		NewLoc = get_step(src, Dir)
	. = ..(NewLoc, Dir, step_x, step_y)

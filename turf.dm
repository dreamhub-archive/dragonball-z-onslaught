/turf/Warps/Earth/EnterGuildBase/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	if(m.flying)
		return
	if(!GuildWars)
		return
	inguild_base += m
	m.WarpAndSetup(locate(318, 111, 2), 0, 1, 0, 0)
/turf/Warps/Earth/ExitGuildBase/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	inguild_base -= m
	m.WarpAndSetup(locate(37, 26, 1), 0, 0, 1, 0)
/turf/Warps/Earth/EnterOnyx/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	if(m.flying)
		return
	m.planet = "Onyx"
	m.WarpAndSetup(locate(56, 36, 4), 0, 1, 0, 1)
/turf/Warps/Earth/ExitOnyx/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	m.planet = "Earth"
	m.WarpAndSetup(locate(341, 51, 2), 1, 1, 0, 0)
/turf/Warps/Earth/EnterHospital/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	m.WarpAndSetup(locate(216, 30, 2), 1, 0, 0, 1)
/turf/Warps/Earth/ExitHospital/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	m.WarpAndSetup(locate(171, 233, 1), 0, 0, 1, 0)
/turf/Warps/Earth/EnterCapsuleCorp/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	m.WarpAndSetup(locate(341, 41, 2), 1, 0, 0, 1)
/turf/Warps/Earth/ExitCapsuleCorp/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	m.WarpAndSetup(locate(110, 229, 1), 0, 0, 1, 0)
/turf/Warps/Earth/EnterBank/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	m.WarpAndSetup(locate(343, 29, 2), 1, 0, 0, 1)
/turf/Warps/Earth/ExitBank/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	m.WarpAndSetup(locate(195, 216, 1), 0, 0, 1, 0)
/turf/Warps/Earth/EnterGeroLab/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	m.WarpAndSetup(locate(313, 22, 2), 1, 0, 0, 1)
/turf/Warps/Earth/ExitGeroLab/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	m.WarpAndSetup(locate(241, 240, 1), 0, 0, 1, 0)
/turf/Warps/Earth/EnterBuuHouse/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	m.WarpAndSetup(locate(330, 29, 2), 1, 0, 0, 1)
/turf/Warps/Earth/ExitBuuHouse/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	m.WarpAndSetup(locate(114, 203, 1), 0, 0, 1, 0)
/turf/Warps/Earth/EnterGokuHouse/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	m.WarpAndSetup(locate(311, 35, 2), 1, 0, 0, 1)
/turf/Warps/Earth/ExitGokuHouse/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	m.WarpAndSetup(locate(242, 187, 1), 0, 0, 1, 0)
/turf/Warps/Earth/EnterZmart1/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	m.WarpAndSetup(locate(329, 3, 2), 1, 0, 0, 1)
/turf/Warps/Earth/ExitZmart1/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	m.WarpAndSetup(locate(144, 233, 1), 0, 0, 1, 0)
/turf/Warps/Earth/EnterZmart2/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	m.WarpAndSetup(locate(341, 3, 2), 1, 0, 0, 1)
/turf/Warps/Earth/ExitZmart2/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	m.WarpAndSetup(locate(150, 233, 1), 0, 0, 1, 0)
/turf/Warps/Earth/EnterCasino1/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	m.WarpAndSetup(locate(297, 80, 2), 1, 0, 0, 1)
/turf/Warps/Earth/ExitCasino1/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	m.WarpAndSetup(locate(192, 233, 1), 0, 0, 1, 0)
/turf/Warps/Earth/EnterCasino2/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	m.WarpAndSetup(locate(309, 80, 2), 1, 0, 0, 1)
/turf/Warps/Earth/ExitCasino2/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	m.WarpAndSetup(locate(198, 233, 1), 0, 0, 1, 0)
/turf/Warps/Earth/EnterGohanShrine/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	m.WarpAndSetup(locate(229, 159, 2), 1, 0, 0, 1)
/turf/Warps/Earth/ExitGohanShrine/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	m.WarpAndSetup(locate(235, 189, 1), 0, 0, 1, 0)
/turf/Warps/Earth/EnterArena/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	m.WarpAndSetup(locate(271, 56, 2), 1, 0, 0, 1)
/turf/Warps/Earth/ExitArena/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	m.WarpAndSetup(locate(147, 216, 1), 0, 0, 1, 0)
/turf/Warps/Earth/EnterVolcano/Entered(mob/Player/m as mob)
	if(m.flying)
		return
	m.WarpAndSetup(locate(167, 220, 5), 0, 1, 0, 0)
/turf/Warps/Earth/ExitVolcano/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	m.WarpAndSetup(locate(164, 28, 1), 0, 0, 1, 0)
/turf/Warps/Earth/EnterCave/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	if(m.flying)
		return
	m.WarpAndSetup(locate(235, 59, 2), 0, 1, 0, 0)
/turf/Warps/Earth/ExitCave/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	m.WarpAndSetup(locate(180, 185, 1), 0, 0, 1, 0)
/turf/Warps/Earth/EnterPilaf/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	if(m.flying)
		return
	m.WarpAndSetup(locate(127, 151, 2), 0, 1, 0, 0)
/turf/Warps/Earth/ExitPilaf/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	m.WarpAndSetup(locate(35, 232, 1), 0, 0, 1, 0)
/turf/Warps/Earth/EnterMuscleTower1/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	if(m.flying)
		return
	m.WarpAndSetup(locate(256, 17, 2), 0, 1, 0, 0)
/turf/Warps/Earth/ExitMuscleTower1/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	m.WarpAndSetup(locate(310, 323, 1), 0, 0, 1, 0)
/turf/Warps/Earth/EnterMuscleTower2/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	if(m.sagaKillsList["Sergeant Metallic"] != "true")
		return
	m.WarpAndSetup(locate(276, 17, 2), 0, 1, 0, 0)
/turf/Warps/Earth/ExitMuscleTower2/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	m.WarpAndSetup(locate(256, 30, 2), 0, 1, 0, 0)
/turf/Warps/Earth/EnterMuscleTower3/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	if(m.sagaKillsList["Sergeant Purple"] != "true")
		return
	m.WarpAndSetup(locate(296, 17, 2), 0, 1, 0, 0)
/turf/Warps/Earth/ExitMuscleTower3/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	m.WarpAndSetup(locate(276, 30, 2), 0, 1, 0, 0)
/turf/Warps/Earth/EnterRRHouse1/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	if(m.flying)
		return
	m.WarpAndSetup(locate(9, 155, 2), 0, 1, 0, 0)
/turf/Warps/Earth/ExitRRHouse1/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	m.WarpAndSetup(locate(67, 310, 1), 0, 0, 1, 0)
/turf/Warps/Earth/EnterRRHouse2/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	if(m.flying)
		return
	m.WarpAndSetup(locate(37, 155, 2), 0, 1, 0, 0)
/turf/Warps/Earth/ExitRRHouse2/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	m.WarpAndSetup(locate(81, 310, 1), 0, 0, 1, 0)
/turf/Warps/Earth/EnterRRHouse3/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	if(m.flying)
		return
	m.WarpAndSetup(locate(9, 130, 2), 0, 1, 0, 0)
/turf/Warps/Earth/ExitRRHouse3/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	m.WarpAndSetup(locate(46, 301, 1), 0, 0, 1, 0)
/turf/Warps/Earth/EnterRRHouse4/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	if(m.flying)
		return
	m.WarpAndSetup(locate(37, 130, 2), 0, 1, 0, 0)
/turf/Warps/Earth/ExitRRHouse4/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	m.WarpAndSetup(locate(67, 297, 1), 0, 0, 1, 0)
/turf/Warps/Earth/EnterRRHouse5/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	if(m.flying)
		return
	m.WarpAndSetup(locate(67, 130, 2), 0, 1, 0, 0)
/turf/Warps/Earth/ExitRRHouse5/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	m.WarpAndSetup(locate(81, 297, 1), 0, 0, 1, 0)
/turf/Warps/Earth/EnterRRBase1/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	if(m.flying)
		return
	m.WarpAndSetup(locate(306, 60, 2), 0, 1, 0, 0)
/turf/Warps/Earth/ExitRRBase1/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	m.WarpAndSetup(locate(52, 312, 1), 0, 0, 1, 0)
/turf/Warps/Earth/EnterRRBase2/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	if(m.sagaKillsList["General Blue"] != "true")
		return
	m.WarpAndSetup(locate(340, 81, 2), 0, 1, 0, 0)
/turf/Warps/Earth/ExitRRBase2/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	m.WarpAndSetup(locate(306, 74, 2), 0, 0, 1, 0)
/turf/Warps/Earth/EnterDeadZone/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	if(m.flying)
		return
	m.WarpAndSetup(locate(73, 201, 1), 0, 1, 0, 0)
/turf/Warps/Earth/ExitDeadZone/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	m.WarpAndSetup(locate(180, 185, 1), 0, 0, 1, 0)
/turf/Warps/Earth/EnterIceCave1/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	if(m.flying)
		return
	m.WarpAndSetup(locate(18, 241, 2), 0, 1, 0, 0)
/turf/Warps/Earth/EnterIceCave2/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	if(m.flying)
		return
	m.WarpAndSetup(locate(19, 241, 2), 0, 1, 0, 0)
/turf/Warps/Earth/ExitIceCave1/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	m.WarpAndSetup(locate(325, 259, 1), 0, 0, 1, 0)
/turf/Warps/Earth/ExitIceCave2/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	m.WarpAndSetup(locate(326, 259, 1), 0, 0, 1, 0)
/turf/Warps/Earth/EnterPuiPui/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	if(m.flying)
		return
	if(m.sagaKillsList["Spopovich"] != "true")
		return
	if(m.sagaKillsList["Yamu"] != "true")
		return
	m.WarpAndSetup(locate(237, 15, 2), 0, 1, 0, 0)
/turf/Warps/Earth/ExitPuiPui/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	m.WarpAndSetup(locate(43, 112, 1), 0, 0, 1, 0)
/turf/Warps/Earth/EnterYakon/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	if(m.sagaKillsList["Pui Pui"] != "true")
		return
	m.WarpAndSetup(locate(219, 15, 2), 0, 1, 0, 0)
/turf/Warps/Earth/ExitYakon/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	m.WarpAndSetup(locate(237, 22, 2), 0, 1, 0, 0)
/turf/Warps/Earth/EnterDabura/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	if(m.sagaKillsList["Yakon"] != "true")
		return
	m.WarpAndSetup(locate(237, 30, 2), 0, 1, 0, 0)
/turf/Warps/Earth/ExitDabura/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	m.WarpAndSetup(locate(219, 22, 2), 0, 1, 0, 0)
/turf/Warps/Earth/EnterBabidi/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	if(m.sagaKillsList["Dabura"] != "true")
		return
	m.WarpAndSetup(locate(295, 37, 2), 0, 1, 0, 0)
/turf/Warps/Earth/ExitBabidi/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	m.WarpAndSetup(locate(237, 37, 2), 0, 1, 0, 0)
/turf/Warps/Earth/EnterBabaHouse/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	if(m.flying)
		return
	m.WarpAndSetup(locate(32, 26, 2), 0, 1, 0, 0)
/turf/Warps/Earth/ExitBabaHouse/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	m.WarpAndSetup(locate(251, 150, 1), 0, 0, 1, 0)
/turf/Warps/Earth/EnterInvisibleMan/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	m.WarpAndSetup(locate(58, 26, 2), 0, 1, 0, 0)
/turf/Warps/Earth/ExitInvisibleMan/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	m.WarpAndSetup(locate(29, 32, 2), 0, 1, 0, 0)
/turf/Warps/Earth/EnterDraculaMan/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	if(m.sagaKillsList["Invisible Man"] != "true")
		return
	m.WarpAndSetup(locate(82, 26, 2), 0, 1, 0, 0)
/turf/Warps/Earth/ExitDraculaMan/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	m.WarpAndSetup(locate(31, 32, 2), 0, 1, 0, 0)
/turf/Warps/Earth/EnterMummyMan/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	if(m.sagaKillsList["Dracula Man"] != "true")
		return
	m.WarpAndSetup(locate(109, 26, 2), 0, 1, 0, 0)
/turf/Warps/Earth/ExitMummyMan/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	m.WarpAndSetup(locate(33, 32, 2), 0, 1, 0, 0)
/turf/Warps/Earth/EnterDevilMan/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	if(m.sagaKillsList["Mummy Man"] != "true")
		return
	m.WarpAndSetup(locate(135, 26, 2), 0, 1, 0, 0)
/turf/Warps/Earth/ExitDevilMan/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	m.WarpAndSetup(locate(35, 32, 2), 0, 1, 0, 0)
/turf/Warps/otherWorld/EnterKingKai/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	var/king_kai_location = locate(286, 18, 5)
	m.WarpToKai(king_kai_location, "KaiPlanet")
	onKaiPlanet += m
	if(onKaiPlanet.len == 1)
		var/obj/NPC/Bubbles/b = locate() in locate(286, 21, 5)
		if(b)
			b.StartWandering()
	if(!m.hud_elements["Catch"])
		m.hud_elements["Catch"] = new/obj/Hud/Catch(m.client)
	else m.client.screen += m.hud_elements["Catch"]
/turf/Warps/M2/EnterCyberFactory/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	if(m.flying)
		return
	m.WarpAndSetup(locate(210, 178, 2), 0, 1, 0, 0)
/turf/Warps/M2/ExitCyberFactory/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	m.WarpAndSetup(locate(163, 63, 3), 0, 0, 1, 0)
/turf/Warps/Kaioshin/EnterJanemba/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	if(m.flying)
		return
	m.WarpAndSetup(locate(164, 203, 4), 0, 1, 0, 0)
/turf/Warps/Kaioshin/ExitJanemba/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	m.WarpAndSetup(locate(251, 332, 4), 0, 0, 1, 0)
/turf/Warps/Frieza79/EnterCooler/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	if(m.flying)
		return
	m.WarpAndSetup(locate(40, 109, 4), 0, 1, 0, 0)
/turf/Warps/Frieza79/ExitCooler/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	m.WarpAndSetup(locate(58, 155, 3), 0, 0, 1, 0)
/turf/Warps/Vegeta/EnterAncientCave/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	if(m.flying)
		return
	m.WarpAndSetup(locate(109, 76, 2), 0, 1, 0, 0)
/turf/Warps/Vegeta/ExitAncientCave/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	m.WarpAndSetup(locate(125, 321, 3), 0, 0, 1, 0)
/turf/Warps/Vegeta/EnterSaiyanBase/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	if(m.flying)
		return
	m.WarpAndSetup(locate(42, 239, 5), 0, 1, 0, 0)
/turf/Warps/Vegeta/ExitSaiyanBase/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	m.WarpAndSetup(locate(65, 282, 3), 0, 0, 1, 0)
/turf/Warps/Namek/EnterNamekTemple/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	if(m.flying)
		return
	m.WarpAndSetup(locate(287, 259, 2), 0, 1, 0, 0)
/turf/Warps/Namek/ExitNamekTemple/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	m.WarpAndSetup(locate(176, 247, 3), 0, 0, 1, 0)
/turf/Warps/Namek/EnterFriezaShip/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	if(m.flying)
		return
	m.WarpAndSetup(locate(210, 293, 2), 0, 1, 0, 0)
/turf/Warps/Namek/ExitFriezaShip/Entered(mob/Player/m as mob)
	if(!ismob(m))
		return
	m.WarpAndSetup(locate(280, 231, 3), 0, 0, 1, 0)
/turf/Barriers/New()
	..()
	defender_shields += src
/turf/Barriers/proc/ShieldOff()
	density = 0
	icon_state = "DoorShield-Off"
/turf/Barriers/proc/Reset()
	density = 1
	icon_state = "DoorShield-On"
/turf/MapEffects/Void/Enter(O as mob|obj|turf|area)
	if(isobj(O))
		del(O)
	else if(ismob(O))
		return 0
/turf/MapEffects/NoEnter/Enter(O as mob|obj|turf|area)
	if(isobj(O))
		del(O)
	else if(ismob(O))
		return 0
/turf/MapEffects/NoEnter2/Enter(M as mob)
	if(istype(M, /mob))
		return
/turf/MapEffects/Blasting/Enter(mob/M as mob)
	if(istype(M, /mob) && !M.flying)
		return 0
	return ..()
/turf/Planets/Turf_Yardrat/water/Enter(mob/M as mob)
	if(istype(M, /mob) && !M.flying)
		return 0
	return ..()
/turf/Planets/Frieza_79_Turfs/Water/Enter(mob/M as mob)
	if(istype(M, /mob) && !M.flying)
		return 0
	return ..()
/turf/Planets/Frieza_79_Turfs/Cliff1/Enter(mob/M as mob)
	if(istype(M, /mob) && !M.flying)
		return 0
	return ..()
/turf/Planets/Frieza_79_Turfs/Cliff2/Enter(mob/M as mob)
	if(istype(M, /mob) && !M.flying)
		return 0
	return ..()
/turf/Planets/Frieza_79_Turfs/Cliff3/Enter(mob/M as mob)
	if(istype(M, /mob) && !M.flying)
		return 0
	return ..()
/turf/Planets/Frieza_79_Turfs/Cliff4/Enter(mob/M as mob)
	if(istype(M, /mob) && !M.flying)
		return 0
	return ..()
/turf/Planets/Frieza_79_Turfs/Cliff5/Enter(mob/M as mob)
	if(istype(M, /mob) && !M.flying)
		return 0
	return ..()
/turf/Planets/Frieza_79_Turfs/Cliff6/Enter(mob/M as mob)
	if(istype(M, /mob) && !M.flying)
		return 0
	return ..()
/turf/Planets/Frieza_79_Turfs/Cliff7/Enter(mob/M as mob)
	if(istype(M, /mob) && !M.flying)
		return 0
	return ..()
/turf/Planets/Frieza_79_Turfs/Cliff8/Enter(mob/M as mob)
	if(istype(M, /mob) && !M.flying)
		return 0
	return ..()
/turf/Planets/Frieza_79_Turfs/Cliff9/Enter(mob/M as mob)
	if(istype(M, /mob) && !M.flying)
		return 0
	return ..()
/turf/Planets/Frieza_79_Turfs/Cliff10/Enter(mob/M as mob)
	if(istype(M, /mob) && !M.flying)
		return 0
	return ..()
/turf/Planets/Frieza_79_Turfs/Cliff11/Enter(mob/M as mob)
	if(istype(M, /mob) && !M.flying)
		return 0
	return ..()
/turf/Planets/Frieza_79_Turfs/Cliff12/Enter(mob/M as mob)
	if(istype(M, /mob) && !M.flying)
		return 0
	return ..()
/turf/Planets/Frieza_79_Turfs/Cliff13/Enter(mob/M as mob)
	if(istype(M, /mob) && !M.flying)
		return 0
	return ..()
/turf/Planets/Frieza_79_Turfs/Cliff14/Enter(mob/M as mob)
	if(istype(M, /mob) && !M.flying)
		return 0
	return ..()
/turf/Planets/Frieza_79_Turfs/Cliff15/Enter(mob/M as mob)
	if(istype(M, /mob) && !M.flying)
		return 0
	return ..()
/turf/Planets/Frieza_79_Turfs/Cliff16/Enter(mob/M as mob)
	if(istype(M, /mob) && !M.flying)
		return 0
	return ..()
/turf/Planets/Frieza_79_Turfs/Cliff17/Enter(mob/M as mob)
	if(istype(M, /mob) && !M.flying)
		return 0
	return ..()
/turf/Planets/Frieza_79_Turfs/Cliff18/Enter(mob/M as mob)
	if(istype(M, /mob) && !M.flying)
		return 0
	return ..()
/turf/Planets/Frieza_79_Turfs/Cliff19/Enter(mob/M as mob)
	if(istype(M, /mob) && !M.flying)
		return 0
	return ..()
/turf/Planets/Vegeta_Turfs/water/Enter(mob/M as mob)
	if(istype(M, /mob) && !M.flying)
		return 0
	return ..()
/turf/Planets/Vegeta_Turfs/Cliff1/Enter(mob/M as mob)
	if(istype(M, /mob) && !M.flying)
		return 0
	return ..()
/turf/Planets/Vegeta_Turfs/Cliff2/Enter(mob/M as mob)
	if(istype(M, /mob) && !M.flying)
		return 0
	return ..()
/turf/Planets/Vegeta_Turfs/Cliff3/Enter(mob/M as mob)
	if(istype(M, /mob) && !M.flying)
		return 0
	return ..()
/turf/Planets/Vegeta_Turfs/Cliff4/Enter(mob/M as mob)
	if(istype(M, /mob) && !M.flying)
		return 0
	return ..()
/turf/Planets/Vegeta_Turfs/Cliff5/Enter(mob/M as mob)
	if(istype(M, /mob) && !M.flying)
		return 0
	return ..()
/turf/Planets/Vegeta_Turfs/Cliff6/Enter(mob/M as mob)
	if(istype(M, /mob) && !M.flying)
		return 0
	return ..()
/turf/Planets/Vegeta_Turfs/Cliff7/Enter(mob/M as mob)
	if(istype(M, /mob) && !M.flying)
		return 0
	return ..()
/turf/Planets/Vegeta_Turfs/Cliff8/Enter(mob/M as mob)
	if(istype(M, /mob) && !M.flying)
		return 0
	return ..()
/turf/Planets/Vegeta_Turfs/Cliff9/Enter(mob/M as mob)
	if(istype(M, /mob) && !M.flying)
		return 0
	return ..()
/turf/Planets/Vegeta_Turfs/Cliff10/Enter(mob/M as mob)
	if(istype(M, /mob) && !M.flying)
		return 0
	return ..()
/turf/Planets/Vegeta_Turfs/Cliff11/Enter(mob/M as mob)
	if(istype(M, /mob) && !M.flying)
		return 0
	return ..()
/turf/Planets/Vegeta_Turfs/Cliff12/Enter(mob/M as mob)
	if(istype(M, /mob) && !M.flying)
		return 0
	return ..()
/turf/Planets/Vegeta_Turfs/Cliff13/Enter(mob/M as mob)
	if(istype(M, /mob) && !M.flying)
		return 0
	return ..()
/turf/Planets/Vegeta_Turfs/Cliff14/Enter(mob/M as mob)
	if(istype(M, /mob) && !M.flying)
		return 0
	return ..()
/turf/Planets/Vegeta_Turfs/Cliff15/Enter(mob/M as mob)
	if(istype(M, /mob) && !M.flying)
		return 0
	return ..()
/turf/Planets/Vegeta_Turfs/Cliff16/Enter(mob/M as mob)
	if(istype(M, /mob) && !M.flying)
		return 0
	return ..()
/turf/Planets/Vegeta_Turfs/Cliff17/Enter(mob/M as mob)
	if(istype(M, /mob) && !M.flying)
		return 0
	return ..()
/turf/Planets/Vegeta_Turfs/Cliff18/Enter(mob/M as mob)
	if(istype(M, /mob) && !M.flying)
		return 0
	return ..()
/turf/Planets/Vegeta_Turfs/Cliff19/Enter(mob/M as mob)
	if(istype(M, /mob) && !M.flying)
		return 0
	return ..()
/turf/Planets/Namek_Turfs/Namek/water/Enter(mob/M as mob)
	if(istype(M, /mob) && !M.flying)
		return 0
	return ..()
/turf/Planets/Namek_Turfs/Namek/Blast/Enter(mob/M as mob)
	if(istype(M, /mob) && !M.flying)
		return 0
	return ..()
/turf/Planets/Earth/Volcano/Dirt01/Enter(mob/O as mob)
	if(ismob(O))
		if(!O.flying && !O.dead)
			return 0
	return ..()
/turf/Planets/Earth/Volcano/Dirt02/Enter(mob/O as mob)
	if(ismob(O))
		if(!O.flying && !O.dead)
			return 0
	return ..()
/turf/Planets/Earth/Volcano/Dirt03/Enter(mob/O as mob)
	if(ismob(O))
		if(!O.flying && !O.dead)
			return 0
	return ..()
/turf/Planets/Earth/Volcano/Dirt04/Enter(mob/O as mob)
	if(ismob(O))
		if(!O.flying && !O.dead)
			return 0
	return ..()
/turf/Planets/Earth/Volcano/Dirt05/Enter(mob/O as mob)
	if(ismob(O))
		if(!O.flying && !O.dead)
			return 0
	return ..()
/turf/Planets/Earth/Volcano/Dirt06/Enter(mob/O as mob)
	if(ismob(O))
		if(!O.flying && !O.dead)
			return 0
	return ..()
/turf/Planets/Earth/Volcano/Dirt07/Enter(mob/O as mob)
	if(ismob(O))
		if(!O.flying && !O.dead)
			return 0
	return ..()
/turf/Planets/Earth/Volcano/Dirt08/Enter(mob/O as mob)
	if(ismob(O))
		if(!O.flying && !O.dead)
			return 0
	return ..()
/turf/Planets/Earth/Volcano/Dirt09/Enter(mob/O as mob)
	if(ismob(O))
		if(!O.flying && !O.dead)
			return 0
	return ..()
/turf/Planets/Earth/Volcano/Dirt10/Enter(mob/O as mob)
	if(ismob(O))
		if(!O.flying && !O.dead)
			return 0
	return ..()
/turf/Planets/Earth/Volcano/Dirt11/Enter(mob/O as mob)
	if(ismob(O))
		if(!O.flying && !O.dead)
			return 0
	return ..()
/turf/Planets/Earth/Volcano/Dirt12/Enter(mob/O as mob)
	if(ismob(O))
		if(!O.flying && !O.dead)
			return 0
	return ..()
/turf/Planets/Earth/Volcano/Lava/Enter(mob/O as mob)
	if(ismob(O))
		if(!O.flying && !O.dead)
			return 0
	return ..()
/turf/Planets/Earth/DeadZone/path2/Enter(mob/M as mob)
	if(istype(M, /mob) && !M.flying)
		return 0
	return ..()
/turf/Planets/Earth/DeadZone/clouds/Enter(mob/M as mob)
	if(istype(M, /mob) && !M.flying)
		return 0
	return ..()
/turf/Planets/Earth/Structure/bridgebot1/Enter(mob/M as mob)
	if(istype(M, /mob) && !M.flying)
		return 0
	return ..()
/turf/Planets/Earth/Structure/bridgebot2/Enter(mob/M as mob)
	if(istype(M, /mob) && !M.flying)
		return 0
	return ..()
/turf/Planets/Earth/Structure/bridgebot3/Enter(mob/M as mob)
	if(istype(M, /mob) && !M.flying)
		return 0
	return ..()
/turf/Planets/Earth/water/Enter(mob/M as mob)
	if(istype(M, /mob) && !M.flying)
		return 0
	return ..()
/turf/Planets/Earth/Lava/Enter(mob/M as mob)
	if(istype(M, /mob) && !M.flying)
		return 0
	return ..()
/turf/Planets/Earth/Misc/jail_stop/Enter(mob/O as mob)
	if(isobj(O))
		del(O)
	if(ismob(O))
		if(O.jailed || !O.admin)
			return 0
	return ..()
/turf/Planets/Earth/Iceland/Cliffs/Enter(mob/O as mob)
	if(ismob(O))
		if(!O.flying && !O.dead)
			return 0
	return ..()
/turf/Planets/Earth/Iceland/Blast/icecliff1/Enter(mob/O as mob)
	if(ismob(O))
		if(!O.flying && !O.dead)
			return 0
	return ..()
/turf/Planets/Earth/Iceland/Blast/icecliff2/Enter(mob/O as mob)
	if(ismob(O))
		if(!O.flying && !O.dead)
			return 0
	return ..()
/turf/Planets/Earth/Iceland/Blast/icecliff3/Enter(mob/O as mob)
	if(ismob(O))
		if(!O.flying && !O.dead)
			return 0
	return ..()
/turf/Planets/Earth/Iceland/Blast/icecliff4/Enter(mob/O as mob)
	if(ismob(O))
		if(!O.flying && !O.dead)
			return 0
	return ..()
/turf/Planets/Earth/Iceland/Blast/icecliff5/Enter(mob/O as mob)
	if(ismob(O))
		if(!O.flying && !O.dead)
			return 0
	return ..()
/turf/Planets/Earth/Iceland/Blast/icecliff6/Enter(mob/O as mob)
	if(ismob(O))
		if(!O.flying && !O.dead)
			return 0
	return ..()
/turf/Planets/Earth/Iceland/Blast/icecliff7/Enter(mob/O as mob)
	if(ismob(O))
		if(!O.flying && !O.dead)
			return 0
	return ..()
/turf/Planets/Earth/Iceland/Blast/icecliff8/Enter(mob/O as mob)
	if(ismob(O))
		if(!O.flying && !O.dead)
			return 0
	return ..()
/turf/Planets/Earth/Iceland/Blast/icecliff9/Enter(mob/O as mob)
	if(ismob(O))
		if(!O.flying && !O.dead)
			return 0
	return ..()
/turf/Planets/Earth/Iceland/Blast/islandicecliff10/Enter(mob/O as mob)
	if(ismob(O))
		if(!O.flying && !O.dead)
			return 0
	return ..()
/turf/Planets/Earth/Iceland/Blast/islandicecliff11/Enter(mob/O as mob)
	if(ismob(O))
		if(!O.flying && !O.dead)
			return 0
	return ..()
/turf/Planets/Earth/Iceland/Blast/islandicecliff12/Enter(mob/O as mob)
	if(ismob(O))
		if(!O.flying && !O.dead)
			return 0
	return ..()
/turf/Planets/Earth/Iceland/Blast/islandicecliff13/Enter(mob/O as mob)
	if(ismob(O))
		if(!O.flying && !O.dead)
			return 0
	return ..()
/turf/Planets/Earth/Iceland/Blast/islandicecliff14/Enter(mob/O as mob)
	if(ismob(O))
		if(!O.flying && !O.dead)
			return 0
	return ..()
/turf/Planets/Earth/Iceland/Blast/islandicecliff15/Enter(mob/O as mob)
	if(ismob(O))
		if(!O.flying && !O.dead)
			return 0
	return ..()
/turf/Planets/Earth/Iceland/Blast/islandicecliff16/Enter(mob/O as mob)
	if(ismob(O))
		if(!O.flying && !O.dead)
			return 0
	return ..()
/turf/Planets/Earth/Iceland/Blast/islandicecliff20/Enter(mob/O as mob)
	if(ismob(O))
		if(!O.flying && !O.dead)
			return 0
	return ..()
/turf/Planets/Earth/Iceland/Blast/islandicecliff21/Enter(mob/O as mob)
	if(ismob(O))
		if(!O.flying && !O.dead)
			return 0
	return ..()
/turf/Planets/Earth/Iceland/Blast/islandicecliff22/Enter(mob/O as mob)
	if(ismob(O))
		if(!O.flying && !O.dead)
			return 0
	return ..()
/turf/Planets/Earth/Clifs2/Enter(mob/O as mob)
	if(ismob(O))
		if(!O.flying && !O.dead)
			return 0
	return ..()
/turf/Planets/Earth/Clifs/Enter(mob/M as mob)
	if(istype(M, /mob) && !M.flying)
		return 0
	return ..()
/turf/Planets/Earth/Grass/Blastable/Enter(mob/O as mob)
	if(ismob(O))
		if(!O.flying)
			return 0
	return ..()
/turf/Click(A as turf)
	var/mob/Player/m = usr
	var/obj/Technique/T = m.learnedTechniques["Zanzoken"]
	if(!canUseZanzoken(m, A, T))
		return
	createAfterimage(m)
	m.loc = A
	animate(m, transform = null, time = 5, easing = 1)
	m.AddEnterCooldown(5)
	T.Add_Cooldown(m)

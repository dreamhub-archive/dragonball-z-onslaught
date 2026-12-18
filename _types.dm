var/list/reports = list()
var/list/MuteList = list()
var/list/MuteListKey = list()
var/list/JailList = list()
var/list/modchat_messages = list()
var/list/arenas = list()
var/list/scoreboard = new/list(0)
var/emojis = json_decode(file2text("emojis.json"))
var/list/capital_letters = list("A", "B", "C", "Č", "D", "E", "F", "G", "H", "I", "J", "K", "L", "M", "N", "O", "P", "Q", "R", "S", "Š", "T", "U", "V", "W", "X", "Y", "Z", "Ž")
var/list/race_data = list("Saiyan" = list("button" = "raceSaiyan", "default_icon" = 'White.dmi', "skin_options" = list("White" = 'White.dmi', "Tan" = 'Tan.dmi', "Brown" = 'Brown.dmi'), "hair_options" = list("Goku" = 'Hair_Goku.dmi', "Vegeta" = 'Hair_Vegeta.dmi', "Brolly" = 'Hair_Brolly.dmi'), "tail_overlay" = 'Saiyan_Tail_Normal.dmi'), "Android" = list("button" = "raceAndroid", "default_icon" = 'White.dmi', "skin_options" = list("White" = 'White.dmi', "Tan" = 'Tan.dmi', "Brown" = 'Brown.dmi'), "hair_options" = list("Android13" = 'Hair_A13.dmi', "Android16" = 'Hair_A16.dmi', "Android17" = 'Hair_A17.dmi')), "Earthling" = list("button" = "raceEarthling", "default_icon" = 'White.dmi', "skin_options" = list("White" = 'White.dmi', "Tan" = 'Tan.dmi', "Brown" = 'Brown.dmi'), "hair_options" = list("Krillin" = 'Hair_Krillin.dmi', "Uub" = 'Hair_Uub.dmi', "Yamcha" = 'Hair_Yamcha.dmi', "Hercule" = 'Hair_Hercule.dmi')), "Namek" = list("button" = "raceNamek", "default_icon" = 'Namek_1.dmi'), "Bebi" = list("button" = "raceBabi", "default_icon" = 'Bebi_1.dmi', "skin_options" = list("Gray" = 'Bebi_1.dmi', "Blue" = 'Bebi_2.dmi')), "Majin" = list("button" = "raceMajin", "default_icon" = 'Buu_1.dmi'), "Kai" = list("button" = "raceKai", "default_icon" = 'Kai_1.dmi', "hair_options" = list("Supreme Kai" = 'Hair_Kai.dmi', "Kibito" = 'Hair_KaiLong.dmi')), "Changling" = list("button" = "raceChangling", "skin_options" = list("Cooler" = 'Cooler_1.dmi', "Frieza" = 'Frieza_1.dmi')), "Bio Android" = list("button" = "raceBioAndroid", "default_icon" = 'Bio_Android_1.dmi', "overlay" = 'Bio_Android_Features_1.dmi'))
var/list/logged_in_players = list()
var/list/active_damage_texts = list()
var/list/earth_dragonballs = list()
var/list/namek_dragonballs = list()
var/list/decruits = list()
var/list/guild_objects = list()
var/list/inguild_base = list()
var/list/global_defenders = list()
var/list/defender_shields = list()
var/list/players_with_enter_cooldowns = list()
var/list/active_monsters = list()
var/list/inactive_monsters = list()
var/list/monster_respawn_queue = list()
var/list/aura_icon_paths = list("Kaioken" = list("M" = 'Kaioken_Aura_M.dmi', "N" = 'Kaioken_Aura_N.dmi'), "PowerUp" = list("M" = 'PowerUp_Aura_M.dmi', "N" = 'PowerUp_Aura_N.dmi'), "Enrage" = list("M" = 'Enrage_Aura_M.dmi', "N" = 'Enrage_Aura_N.dmi'), "Endure" = list("M" = 'Endure_Aura_M.dmi', "N" = 'Endure_Aura_N.dmi'), "HanaGaeshi" = list("M" = 'HanaGaeshi_Aura_M.dmi', "N" = 'HanaGaeshi_Aura_N.dmi'), "Transform2" = list("M" = 'Transform_Down.dmi', "N" = 'Transform_Up.dmi'), "Transform" = list("M" = 'Transform_Aura_M.dmi', "N" = 'Transform_Aura_N.dmi', "S" = 'Transform_Aura_S.dmi', "E" = 'Transform_Aura_E.dmi', "W" = 'Transform_Aura_W.dmi'), "Red" = list("M" = 'Red_Aura_M.dmi', "N" = 'Red_Aura_N.dmi', "S" = 'Red_Aura_S.dmi', "E" = 'Red_Aura_E.dmi', "W" = 'Red_Aura_W.dmi'), "Pink" = list("M" = 'Pink_Aura_M.dmi', "N" = 'Pink_Aura_N.dmi', "S" = 'Pink_Aura_S.dmi', "E" = 'Pink_Aura_E.dmi', "W" = 'Pink_Aura_W.dmi'), "Green" = list("M" = 'Green_Aura_M.dmi', "N" = 'Green_Aura_N.dmi', "S" = 'Green_Aura_S.dmi', "E" = 'Green_Aura_E.dmi', "W" = 'Green_Aura_W.dmi'), "Blue" = list("M" = 'Blue_Aura_M.dmi', "N" = 'Blue_Aura_N.dmi', "S" = 'Blue_Aura_S.dmi', "E" = 'Blue_Aura_E.dmi', "W" = 'Blue_Aura_W.dmi'), "Black" = list("M" = 'Black_Aura_M.dmi', "N" = 'Black_Aura_N.dmi', "S" = 'Black_Aura_S.dmi', "E" = 'Black_Aura_E.dmi', "W" = 'Black_Aura_W.dmi'))
var/list/ClientIP = new/list()
var/list/onGrandKaiPlanet = list()
var/list/onKaiPlanet = list()
var/list/onGregoryPlanet = list()
var/list/hair_choices = list("Saiyan" = list("Vegeta" = 'Hair_Vegeta.dmi', "Goku" = 'Hair_Goku.dmi', "Brolly" = 'Hair_Brolly.dmi', "Bald" = null), "Earthling" = list("Krillin" = 'Hair_Krillin.dmi', "Uub" = 'Hair_Uub.dmi', "Yamcha" = 'Hair_Yamcha.dmi', "Hercule" = 'Hair_Hercule.dmi', "Bald" = null), "Android" = list("Android 13" = 'Hair_A13.dmi', "Android 16" = 'Hair_A16.dmi', "Android 17" = 'Hair_A17.dmi', "Bald" = null), "Kai" = list("Supreme Kai" = 'Hair_Kai.dmi', "Kibito" = 'Hair_KaiLong.dmi', "Bald" = null))
var/list/hairless_races = list("Namek", "Changling", "Bio", "Majin", "Bebi")
var/list/players_with_cooldowns = list()
var/list/reusable_beams = list()
var/list/reusable_trails = list()
var/list/lines = list(list("type" = "vertical", "top" = 123, "left" = 40), list("type" = "vertical", "top" = 123, "left" = 90), list("type" = "vertical", "top" = 123, "left" = 140), list("type" = "vertical", "top" = 173, "left" = 40), list("type" = "vertical", "top" = 173, "left" = 90), list("type" = "vertical", "top" = 173, "left" = 140), list("type" = "horizontal", "top" = 200, "left" = 64), list("type" = "horizontal", "top" = 200, "left" = 114), list("type" = "vertical", "top" = 223, "left" = 90), list("type" = "horizontal", "top" = 250, "left" = 64), list("type" = "horizontal", "top" = 250, "left" = 114), list("type" = "vertical", "top" = 273, "left" = 90), list("type" = "horizontal", "top" = 300, "left" = 64), list("type" = "horizontal", "top" = 300, "left" = 114), list("type" = "vertical", "top" = 323, "left" = 90))
var/list/aura_colors = list("Saiyan" = "Blue", "Android" = "Black", "Earthling" = "Blue", "Namek" = "Green", "Bebi" = "Red", "Majin" = "Pink", "Kai" = "Pink", "Changling" = "Red", "Bio Android" = "Green")
var/list/transform_config = list("Saiyan" = list(list("required_energy" = 50, "required_level" = 25, "hair" = list("Goku" = 'Hair_Goku_SSJ.dmi', "Brolly" = 'Hair_Brolly_SSJ.dmi', "Vegeta" = 'Hair_Vegeta_SSJ.dmi'), "eyes" = 'Eyes_SSJ.dmi', "tail" = 'Saiyan_Tail_Normal.dmi', "new_energy" = 100, "maxkibonus" = 300, "kibonus" = 150, "maxplbonus" = 800, "strengthbonus" = 20, "defbonus" = 20), list("required_energy" = 100, "required_level" = 75, "hair" = list("Goku" = 'Hair_Goku_SSJ2.dmi', "Brolly" = 'Hair_Brolly_SSJ2.dmi', "Vegeta" = 'Hair_Vegeta_SSJ2.dmi'), "eyes" = 'Eyes_SSJ.dmi', "electricity" = 'Elec_1.dmi', "tail" = 'Saiyan_Tail_Normal.dmi', "new_energy" = 150, "maxkibonus" = 400, "kibonus" = 200, "maxplbonus" = 1500, "strengthbonus" = 30, "defbonus" = 20), list("required_energy" = 150, "required_level" = 125, "hair" = list("Goku" = 'Hair_SSJ3.dmi', "Brolly" = 'Hair_SSJ3.dmi', "Vegeta" = 'Hair_SSJ3.dmi'), "eyes" = 'Eyes_SSJ.dmi', "electricity" = 'Elec_1.dmi', "tail" = 'Saiyan_Tail_Normal.dmi', "new_energy" = 200, "maxkibonus" = 600, "kibonus" = 300, "maxplbonus" = 2000, "strengthbonus" = 40, "defbonus" = 25), list("required_energy" = 200, "required_level" = 175, "hair" = list("Goku" = 'Hair_Goku_SSJ4.dmi', "Brolly" = 'Hair_Brolly_SSJ4.dmi', "Vegeta" = 'Hair_Vegeta_SSJ4.dmi'), "icon" = list('White.dmi' = 'White_SSJ4_1.dmi', 'Tan.dmi' = 'Tan_SSJ4_1.dmi', 'Brown.dmi' = 'Brown_SSJ4_1.dmi'), "tail" = 'Saiyan_Tail_SSJ4_1.dmi', "eyes" = 'Eyes_SSJ4.dmi', "electricity" = 'Elec_2.dmi', "new_energy" = 200, "maxkibonus" = 800, "kibonus" = 400, "maxplbonus" = 3000, "strengthbonus" = 50, "defbonus" = 30)), "Namek" = list(list("required_energy" = 50, "required_level" = 25, "icon" = 'Namek_2.dmi', "new_energy" = 100, "maxmstaminabonus" = 200, "strengthbonus" = 100, "defbonus" = 60, "maxplbonus" = 500), list("required_energy" = 100, "required_level" = 75, "electricity" = 'Elec_1.dmi', "new_energy" = 150, "maxmstaminabonus" = 300, "strengthbonus" = 150, "defbonus" = 80, "maxplbonus" = 1000), list("required_energy" = 150, "required_level" = 125, "icon" = 'Namek_3.dmi', "electricity" = 'Elec_1.dmi', "new_energy" = 200, "maxmstaminabonus" = 400, "strengthbonus" = 200, "defbonus" = 100, "maxplbonus" = 1500), list("required_energy" = 200, "required_level" = 175, "icon" = 'Namek_4.dmi', "electricity" = 'Elec_2.dmi', "new_energy" = 200, "maxmstaminabonus" = 500, "strengthbonus" = 250, "defbonus" = 120, "maxplbonus" = 2000)), "Earthling" = list(list("required_energy" = 50, "required_level" = 25, "new_energy" = 100, "maxplbonus" = 700, "maxkibonus" = 100, "maxmstaminabonus" = 100, "strengthbonus" = 100, "defbonus" = 50), list("required_energy" = 100, "required_level" = 75, "electricity" = 'Elec_1.dmi', "new_energy" = 150, "maxplbonus" = 1400, "maxmstaminabonus" = 200, "strengthbonus" = 120, "defbonus" = 70), list("required_energy" = 150, "required_level" = 125, "electricity" = 'White_Elec.dmi', "new_energy" = 200, "maxplbonus" = 2100, "maxmstaminabonus" = 300, "strengthbonus" = 140, "defbonus" = 90), list("required_energy" = 200, "required_level" = 175, "electricity" = 'Elec_2.dmi', "new_energy" = 200, "maxplbonus" = 2800, "maxmstaminabonus" = 400, "strengthbonus" = 160, "defbonus" = 110)), "Kai" = list(list("required_energy" = 50, "required_level" = 25, "new_energy" = 100, "maxkibonus" = 150, "strengthbonus" = 100, "defbonus" = 80, "maxplbonus" = 800), list("required_energy" = 100, "required_level" = 75, "icon" = 'Kai_2.dmi', "electricity" = 'Elec_1.dmi', "new_energy" = 150, "maxkibonus" = 200, "strengthbonus" = 120, "defbonus" = 100, "maxplbonus" = 1600), list("required_energy" = 150, "required_level" = 125, "electricity" = 'Elec_1.dmi', "new_energy" = 200, "maxkibonus" = 300, "strengthbonus" = 140, "defbonus" = 120, "maxplbonus" = 2400), list("required_energy" = 200, "required_level" = 175, "icon" = 'Kai_3.dmi', "electricity" = 'Elec_2.dmi', "new_energy" = 200, "maxkibonus" = 400, "strengthbonus" = 160, "defbonus" = 140, "maxplbonus" = 3200)), "Bio Android" = list(list("required_energy" = 50, "required_level" = 25, "features" = 'Bio_Android_Features_1.dmi', "new_energy" = 100, "maxplbonus" = 700, "maxmstaminabonus" = 150, "kibonus" = 100, "strengthbonus" = 50, "defbonus" = 70), list("required_energy" = 100, "required_level" = 75, "icon" = 'Bio_Android_2.dmi', "features" = 'Bio_Android_Features_1.dmi', "electricity" = 'Elec_1.dmi', "new_energy" = 150, "maxplbonus" = 1400, "maxmstaminabonus" = 250, "kibonus" = 150, "strengthbonus" = 70, "defbonus" = 90), list("required_energy" = 150, "required_level" = 125, "icon" = 'Bio_Android_3.dmi', "features" = 'Bio_Android_Features_3.dmi', "electricity" = 'Elec_1.dmi', "new_energy" = 200, "maxplbonus" = 2100, "maxmstaminabonus" = 350, "kibonus" = 200, "strengthbonus" = 90, "defbonus" = 110), list("required_energy" = 200, "required_level" = 175, "icon" = 'Bio_Android_4.dmi', "features" = 'Bio_Android_Features_3.dmi', "electricity" = 'Elec_2.dmi', "new_energy" = 200, "maxplbonus" = 2800, "maxmstaminabonus" = 450, "kibonus" = 250, "strengthbonus" = 110, "defbonus" = 130)), "Android" = list(list("required_energy" = 50, "required_level" = 25, "new_energy" = 100, "maxplbonus" = 800, "maxkibonus" = 100, "defbonus" = 100, "strengthbonus" = 50), list("required_energy" = 100, "required_level" = 75, "eyes" = 'Eyes_SSJ.dmi', "electricity" = 'Elec_1.dmi', "new_energy" = 150, "maxplbonus" = 1600, "maxkibonus" = 200, "defbonus" = 120, "strengthbonus" = 70), list("required_energy" = 150, "required_level" = 125, "electricity" = 'Elec_1.dmi', "new_energy" = 200, "maxplbonus" = 2400, "maxkibonus" = 300, "defbonus" = 140, "strengthbonus" = 90), list("required_energy" = 200, "required_level" = 175, "hair" = list("Android13" = 'Hair_A13_S.dmi', "Android16" = 'Hair_A16.dmi', "Android17" = 'Hair_A17_S.dmi'), "electricity" = 'Elec_2.dmi', "new_energy" = 200, "maxplbonus" = 3200, "maxkibonus" = 400, "defbonus" = 160, "strengthbonus" = 110)), "Majin" = list(list("required_energy" = 50, "required_level" = 25, "new_energy" = 100, "maxplbonus" = 750, "maxmstaminabonus" = 100, "strengthbonus" = 100, "defbonus" = 70), list("required_energy" = 100, "required_level" = 75, "icon" = 'Buu_2.dmi', "electricity" = 'Elec_1.dmi', "new_energy" = 150, "maxplbonus" = 1500, "maxmstaminabonus" = 200, "strengthbonus" = 120, "defbonus" = 90), list("required_energy" = 150, "required_level" = 125, "icon" = 'Buu_3.dmi', "electricity" = 'Elec_1.dmi', "new_energy" = 200, "maxplbonus" = 2250, "maxmstaminabonus" = 300, "strengthbonus" = 140, "defbonus" = 110), list("required_energy" = 200, "required_level" = 175, "icon" = 'Buu_4.dmi', "electricity" = 'Elec_2.dmi', "new_energy" = 200, "maxplbonus" = 3000, "maxmstaminabonus" = 400, "strengthbonus" = 160, "defbonus" = 130)), "Bebi" = list(list("required_energy" = 50, "required_level" = 25, "hair" = list("Goku" = 'Hair_Goku_SSJ.dmi', "Brolly" = 'Hair_Brolly_SSJ.dmi', "Vegeta" = 'Hair_Vegeta_SSJ.dmi'), "eyes" = 'Eyes_SSJ.dmi', "tail" = 'Saiyan_Tail_Normal.dmi', "new_energy" = 100, "maxplbonus" = 800, "maxkibonus" = 250, "kibonus" = 100, "strengthbonus" = 50, "defbonus" = 40), list("required_energy" = 100, "required_level" = 75, "hair" = list("Goku" = 'Hair_Goku_SSJ2.dmi', "Brolly" = 'Hair_Brolly_SSJ2.dmi', "Vegeta" = 'Hair_Vegeta_SSJ2.dmi'), "eyes" = 'Eyes_SSJ.dmi', "electricity" = 'Elec_1.dmi', "tail" = 'Saiyan_Tail_Normal.dmi', "new_energy" = 150, "maxplbonus" = 1600, "maxkibonus" = 300, "kibonus" = 150, "strengthbonus" = 70, "defbonus" = 50), list("required_energy" = 150, "required_level" = 125, "hair" = list("Goku" = 'Hair_SSJ3.dmi', "Brolly" = 'Hair_SSJ3.dmi', "Vegeta" = 'Hair_SSJ3.dmi'), "eyes" = 'Eyes_SSJ.dmi', "electricity" = 'Elec_1.dmi', "tail" = 'Saiyan_Tail_Normal.dmi', "new_energy" = 200, "maxplbonus" = 2400, "maxkibonus" = 400, "kibonus" = 200, "strengthbonus" = 90, "defbonus" = 70), list("required_energy" = 200, "required_level" = 175, "hair" = list("Goku" = 'Hair_Bebi_Trans2.dmi', "Brolly" = 'Hair_Bebi_Trans2.dmi', "Vegeta" = 'Hair_Bebi_Trans.dmi'), "tail" = 'Saiyan_Tail_SSJ4_1.dmi', "electricity" = 'Elec_2.dmi', "icon" = 'Bebi_3.dmi', "new_energy" = 200, "maxplbonus" = 3200, "maxkibonus" = 500, "kibonus" = 250, "strengthbonus" = 110, "defbonus" = 90)), "Changling" = list(list("required_energy" = 50, "required_level" = 25, "icon" = list('Frieza_1.dmi' = 'Frieza_1.dmi', 'Cooler_1.dmi' = 'Cooler_2.dmi'), "new_energy" = 100, "maxplbonus" = 1000, "maxkibonus" = 100, "maxmstaminabonus" = 50, "strengthbonus" = 80, "defbonus" = 80), list("required_energy" = 100, "required_level" = 75, "electricity" = 'Elec_1.dmi', "icon" = list('Frieza_1.dmi' = 'Frieza_2.dmi', 'Cooler_1.dmi' = 'Cooler_3.dmi'), "new_energy" = 150, "maxplbonus" = 2000, "maxkibonus" = 200, "maxmstaminabonus" = 100, "strengthbonus" = 100, "defbonus" = 100), list("required_energy" = 150, "required_level" = 125, "electricity" = 'Elec_1.dmi', "icon" = list('Frieza_1.dmi' = 'Frieza_3.dmi', 'Cooler_1.dmi' = 'Cooler_4.dmi'), "new_energy" = 200, "maxplbonus" = 3000, "maxkibonus" = 300, "maxmstaminabonus" = 150, "strengthbonus" = 120, "defbonus" = 120), list("required_energy" = 200, "required_level" = 175, "electricity" = 'Elec_2.dmi', "icon" = list('Frieza_1.dmi' = 'Frieza_4.dmi', 'Cooler_1.dmi' = 'Cooler_5.dmi'), "new_energy" = 200, "maxplbonus" = 4000, "maxkibonus" = 400, "maxmstaminabonus" = 200, "strengthbonus" = 140, "defbonus" = 140)))
var/list/quest_npc_data = list(list("id" = "PolicemanQuest", "loc" = locate(159, 250, 1), "name" = "🐰 First Rabbit Hunt", "planet" = "Earth"), list("id" = "SaibamenQuest", "loc" = locate(215, 230, 1), "name" = "🌿 The Claws", "planet" = "Earth"), list("id" = "MutatedSaibamenQuest", "loc" = locate(182, 185, 1), "name" = "⛏️ Terror in Cave", "planet" = "Earth"), list("id" = "PilafQuest", "loc" = locate(108, 199, 1), "name" = "🏰 Old Foe Pilaf", "planet" = "Earth"), list("id" = "SnowQuest", "loc" = locate(256, 297, 1), "name" = "❄️ Ice for Snow", "planet" = "Earth"), list("id" = "MuscleTowerQuest", "loc" = locate(247, 298, 1), "name" = "🗼 Muscle Tower", "planet" = "Earth"), list("id" = "RedRibbonBadgeQuest", "loc" = locate(46, 278, 1), "name" = "🎖️ Red Ribbon Badges", "planet" = "Earth"), list("id" = "RedRibbonCommanderRedQuest", "loc" = locate(43, 279, 1), "name" = "👿 Commander Red", "planet" = "Earth"), list("id" = "FutureTellerBabaQuest", "loc" = locate(251, 150, 1), "name" = "🔮 Into the Future", "planet" = "Earth"), list("id" = "MetalShardQuest", "loc" = locate(18, 334, 3), "name" = "🦾 Metal Friends", "planet" = "Vegeta"), list("id" = "AncientBeastQuest", "loc" = locate(34, 338, 3), "name" = "🛸 Ancient Creatures", "planet" = "Vegeta"), list("id" = "SaiyanGenocideQuest", "loc" = locate(14, 216, 3), "name" = "🐒 Saiyan Genocide", "planet" = "Vegeta"), list("id" = "LeaderAssasinationQuest", "loc" = locate(12, 218, 3), "name" = "🎯 Leader Assassination", "planet" = "Vegeta"), list("id" = "PowerShardsQuest", "loc" = locate(169, 246, 3), "name" = "👽 Evil Namekians", "planet" = "Namek"), list("id" = "FrizeaHenchmenQuest", "loc" = locate(269, 333, 3), "name" = "👺 Frieza Henchmen", "planet" = "Namek"), list("id" = "GinyuForceQuest", "loc" = locate(180, 219, 3), "name" = "🌀 Ginyu Force", "planet" = "Namek"), list("id" = "FriezaWrathQuest", "loc" = locate(272, 338, 3), "name" = "🔥 Frieza Wrath", "planet" = "Namek"), list("id" = "DeadZoneInvasionQuest", "loc" = locate(84, 195, 1), "name" = "🌌 Dead Zone Invasion", "planet" = "Earth"), list("id" = "GinyuRecruitsQuest", "loc" = locate(31, 175, 3), "name" = "✉️ Ginyu Recruits", "planet" = "Frieza 79"), list("id" = "SpaceFearQuest", "loc" = locate(16, 173, 3), "name" = "😱 Space Fear", "planet" = "Frieza 79"), list("id" = "TyrantCoolerQuest", "loc" = locate(25, 169, 3), "name" = "👑 Tyrant Cooler", "planet" = "Frieza 79"), list("id" = "FearFromTheFutureQuest", "loc" = locate(213, 93, 1), "name" = "⏳ Fear From The Future", "planet" = "Earth"), list("id" = "BiologicalWeaponQuest", "loc" = locate(176, 119, 1), "name" = "☣️ Biological Weapon", "planet" = "Earth"), list("id" = "ColdEvilQuest", "loc" = locate(318, 254, 1), "name" = "🧊 Cold Evil", "planet" = "Earth"), list("id" = "IceTerrorQuest", "loc" = locate(321, 246, 1), "name" = "🌫️ Ice Terror", "planet" = "Earth"), list("id" = "FrozenOverlordsQuest", "loc" = locate(329, 252, 1), "name" = "🌬️ Frozen Overlords", "planet" = "Earth"), list("id" = "GreatWizzardQuest", "loc" = locate(104, 239, 1), "name" = "🧙 Great Wizzard", "planet" = "Earth"), list("id" = "MajinFollowersQuest", "loc" = locate(193, 211, 4), "name" = "🧠 Majin Fallowers", "planet" = "Kaioshin"), list("id" = "PowerCoreQuest", "loc" = locate(296, 62, 3), "name" = "🔋 Power Core", "planet" = "M2"), list("id" = "LostDishQuest", "loc" = locate(290, 52, 3), "name" = "📡 Lost Dish", "planet" = "M2"), list("id" = "CyberneticSaibamenQuest", "loc" = locate(298, 50, 3), "name" = "💠 Cybernetic Saibamen", "planet" = "M2"), list("id" = "FactoryRepairQuest", "loc" = locate(293, 67, 3), "name" = "🛠️ Factory Repair", "planet" = "M2"), list("id" = "FlowerOfHopeQuest", "loc" = locate(172, 72, 3), "name" = "🌸 Flower Of Hope", "planet" = "M2"), list("id" = "MetalFriendQuest", "loc" = locate(175, 68, 3), "name" = "🔦 Metal Friend", "planet" = "M2"), list("id" = "MetalicRulerQuest", "loc" = locate(163, 58, 3), "name" = "🤖 Metalic Ruler", "planet" = "M2"), list("id" = "MysteriousSporesQuest", "loc" = locate(19, 305, 4), "name" = "🧫 Mysterious Spores", "planet" = "Bebi"), list("id" = "StolenFoodQuest", "loc" = locate(23, 310, 4), "name" = "🍔 Stolen Food", "planet" = "Bebi"), list("id" = "ScaleArmorQuest", "loc" = locate(18, 307, 4), "name" = "🛡️ Scale Armor", "planet" = "Bebi"), list("id" = "VolcanicEmberQuest", "loc" = locate(162, 28, 1), "name" = "🌡️ Volcanic Ember", "planet" = "Earth"), list("id" = "DemonicCoreQuest", "loc" = locate(167, 26, 1), "name" = "💀 Demonic Core", "planet" = "Earth"))
/J_Meter
	parent_type = /obj
	layer = 5
	var/states = 0
	var/owner
/area
/atom
/client
	var/tmp/last_key_press_time = 0
	var/tmp/list/keys_state = list()
	fps = 100
	default_verb_category = "Actions"
/database
/datum
/dm_filter
/exception
/generator
/icon
/image
	name = null
	text = null
	layer = -1
/matrix
/mob
	var/tmp/admin = 0
	var/tmp/admin_rank
	var/tmp/admin_tag
	var/tmp/mutereason
	var/tmp/mutetime = 0
	var/tmp/muted = 0
	var/tmp/originalmutetime = 0
	var/tmp/originaljailtime = 0
	var/tmp/jailed = 0
	var/tmp/jailtime = 0
	var/tmp/jailreason
	var/tmp/banned = 0
	var/tmp/arenaaccept = 0
	var/arena_id = 0
	var/tmp/flying = 0
	var/dead = 0
	var/tmp/watching = 0
	var/GuildBase = 0
	var/level = 0
	var/tmp/alert = "<font color=#75d1e6>Alert: </font color>"
	var/tmp/is_thrown = 0
	var/tmp/dazed = 0
	var/tmp/myName = 0
	var/tmp/HanaGaeshi = 0
	var/tmp/Kaioken = 0
	var/kipower = 0
	var/strength = 0
	var/defense = 0
	var/critical = 0
	var/dodge = 0
	var/maxpowerlevel = 0
	var/powerlevel = 0
	var/deflect = 0
	var/ringed = 0
	var/confused = 0
	var/obj/ConfuseEffect/confuse_visual
	var/obj/DazeEffect/daze_visual
/mutable_appearance
/obj
/particles
/regex
/sound
/turf
	name = "Dragonball Z Union"
/J_Meter/health_bar
	icon = 'hpbar.dmi'
	icon_state = "0"
	states = 19
	pixel_y = 18
	pixel_x = -4
	vis_flags = 12
/J_Meter/mouse
/atom/movable
	var/tmp/speed = 4
	var/tmp/move_time = 0
	var/tmp/speed_delay = 1
	var/tmp/step_buffer_dir = 0
/database/query
/datum/Quest
	var/id
	var/name
	var/description
	var/objective_text
	var/completed_text
	var/list/objectives = list()
	var/list/rewards = list()
	var/required_level = 1
	var/quest_state = "NotStarted"
	var/icon
	var/questIcon
	var/questProb
/datum/QuestObjective
	var/target_type
	var/target_count
	var/current_count = 0
/datum/Reward
	var/amount = 0
/image/afterImage
/image/damage
	layer = 5
	maptext_width = 120
	maptext_height = 50
/image/dashEffect
/mob/Creator
	var/slotOption = ""
	var/slotSelected = 0
	var/selected_race = ""
	var/selected_gender = "Male"
	var/selected_skin = ""
	var/selected_hair = ""
	var/has_tail = 0
	var/tmp/dashing = 0
	var/tmp/tail = 0
	var/tmp/poweruping = 0
	var/tmp/resting = 0
	var/tmp/meditating = 0
	var/race = 0
	var/Gender = 0
	var/hairstyle = 0
	var/hair = 0
	var/skin = 0
/mob/Defenders
	icon = 'GuildBase_1.dmi'
	icon_state = "SC-On-100"
	var/max_hp = 200
	var/hp = 200
	var/defender_index = 0
/mob/Game_Helper
/mob/Monsters
	var/current_form = 1
	var/tmp/list/bars = list()
	var/tmp/last_shown_powerlevel = -1
	var/max_forms = 1
	var/form_data = alist()
	var/tmp/mob/target
	var/tmp/home_loc
	var/tmp/aggro_dist = 12
	var/tmp/keep_dist = 0
	var/tmp/next_ai_tick
	var/tmp/next_attack = 0
	var/tmp/next_range_attack = 0
	var/tmp/is_wandering = 0
	var/tmp/range_attack = 0
	var/tmp/special_attack = 0
	var/tmp/speacial_range_attack = 0
	var/tmp/specialRangeProb = 0
	var/tmp/specialattackprob = 0
	var/tmp/range_distance = 4
	var/tmp/throw_prob = 0
	var/tmp/is_goingHome = 0
	var/tmp/wander_tick = 0
	var/tmp/return_start_time
	var/tmp/max_return_time = 50
	var/tmp/hairstyle
	var/tmp/skin
	var/tmp/spawndelay = 100
	var/tmp/zenni = 0
	var/tmp/exp
	var/tmp/planet
	var/tmp/boss
	var/ZanzokenAway
	var/race
	var/hair
	var/gi
	var/saiyan_armor
	maxpowerlevel = 1000
	powerlevel = 1000
	defense = 10
	level = 10
	speed = 1
/mob/Owner
/mob/Player
	var/tmp/lucky_number
	var/tmp/list/ki_actions = list(list("type" = "TenXKamehameha", "name" = "Ten X Kamehameha", "icon" = 'kitechtree.dmi', "iconState" = "1", "cost" = "3", "Txt" = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Learn Ten X Kamehameha<br>• <u>LvL 2</u>: Increase damage<br>• <u>LvL 3</u>: Increase damage<br>• <u>LvL 4</u>: Increase damage<br>• <u>LvL 5</u>: Increase damage"), list("type" = "KiSword", "name" = "Ki Sword", "icon" = 'kitechtree.dmi', "iconState" = "2", "cost" = "3", "Txt" = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Learn Ki Sword<br>• <u>LvL 2</u>: Increase damage<br>• <u>LvL 3</u>: Increase damage<br>• <u>LvL 4</u>: Increase damage<br>• <u>LvL 5</u>: Increase damage"), list("type" = "BeamCannon", "name" = "Beam Cannon", "icon" = 'kitechtree.dmi', "iconState" = "3", "cost" = "3", "Txt" = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Learn Beam Cannon<br>• <u>LvL 2</u>: Increase damage<br>• <u>LvL 3</u>: Increase damage<br>• <u>LvL 4</u>: Increase damage<br>• <u>LvL 5</u>: Increase damage"), list("type" = "KiForce", "name" = "Ki Force", "icon" = 'kitechtree.dmi', "iconState" = "4", "cost" = "3", "Txt" = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Decrease cd for Big Bang<br>• <u>LvL 2</u>: Decrease cd for Big Bang<br>• <u>LvL 3</u>: Decrease cd for Big Bang<br>• <u>LvL 4</u>: Decrease cd for Big Bang<br>• <u>LvL 5</u>: Decrease cd for Big Bang"), list("type" = "KiSwiftness", "name" = "Ki Swiftness", "icon" = 'kitechtree.dmi', "iconState" = "5", "cost" = "3", "Txt" = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Decrease cd for Kamehameha<br>• <u>LvL 2</u>: Decrease cd for Kamehameha<br>• <u>LvL 3</u>: Decrease cd for Kamehameha<br>• <u>LvL 4</u>: Decrease cd for Kamehameha<br>• <u>LvL 5</u>: Decrease cd for Kamehameha"), list("type" = "KiFocus", "name" = "Ki Focus", "icon" = 'kitechtree.dmi', "iconState" = "6", "cost" = "3", "Txt" = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Decrease cd for Buster Cannon<br>• <u>LvL 2</u>: Decrease cd for Buster Cannon<br>• <u>LvL 3</u>: Decrease cd for Buster Cannon<br>• <u>LvL 4</u>: Decrease cd for Buster Cannon<br>• <u>LvL 5</u>: Decrease cd for Buster Cannon"), list("type" = "BigBang", "name" = "Big Bang", "icon" = 'kitechtree.dmi', "iconState" = "7", "cost" = "2", "Txt" = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Learn Big Bang<br>• <u>LvL 2</u>: Increase damage<br>• <u>LvL 3</u>: Increase damage<br>• <u>LvL 4</u>: Increase damage<br>• <u>LvL 5</u>: Increase damage"), list("type" = "Kamehameha", "name" = "Kamehameha", "icon" = 'kitechtree.dmi', "iconState" = "8", "cost" = "2", "Txt" = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Learn Kamehameha<br>• <u>LvL 2</u>: Increase damage<br>• <u>LvL 3</u>: Increase damage<br>• <u>LvL 4</u>: Increase damage<br>• <u>LvL 5</u>: Increase damage"), list("type" = "BusterCannon", "name" = "Buster Cannon", "icon" = 'kitechtree.dmi', "iconState" = "9", "cost" = "2", "Txt" = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Learn Buster Cannon<br>• <u>LvL 2</u>: Increase damage<br>• <u>LvL 3</u>: Increase damage<br>• <u>LvL 4</u>: Increase damage<br>• <u>LvL 5</u>: Increase damage"), list("type" = "KiStrike", "name" = "Ki Strike", "icon" = 'kitechtree.dmi', "iconState" = "10", "cost" = "2", "Txt" = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Decrease cd for Crusher Ball<br>• <u>LvL 2</u>: Decrease cd for Crusher Ball<br>• <u>LvL 3</u>: Decrease cd for Crusher Ball<br>• <u>LvL 4</u>: Increase length for Crusher Ball<br>• <u>LvL 5</u>: Increase length for Crusher Ball"), list("type" = "CrusherBall", "name" = "Crusher Ball", "icon" = 'kitechtree.dmi', "iconState" = "11", "cost" = "2", "Txt" = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Learn Crusher Ball<br>• <u>LvL 2</u>: Increase damage<br>• <u>LvL 3</u>: Increase damage<br>• <u>LvL 4</u>: Increase damage<br>• <u>LvL 5</u>: Increase damage"), list("type" = "KiCapacity", "name" = "Ki Capacity", "icon" = 'kitechtree.dmi', "iconState" = "12", "cost" = "2", "Txt" = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Increase max ki by 50<br>• <u>LvL 2</u>: Increase max ki by 100<br>• <u>LvL 3</u>: Increase max ki by 150<br>• <u>LvL 4</u>: Increase max ki by 200<br>• <u>LvL 5</u>: Increase max ki by 250"), list("type" = "KiFire", "name" = "Ki Fire", "icon" = 'kitechtree.dmi', "iconState" = "13", "cost" = "1", "Txt" = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Increase length for Ki Blast<br>• <u>LvL 2</u>: Increase length for Ki Blast<br>• <u>LvL 3</u>: Increase length for Energy Dan<br>• <u>LvL 4</u>: Increase length for Energy Dan<br>• <u>LvL 5</u>: Increase length for Energy Dan"), list("type" = "EnergyDan", "name" = "Energy Dan", "icon" = 'kitechtree.dmi', "iconState" = "14", "cost" = "1", "Txt" = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Learn Energy Dan<br>• <u>LvL 2</u>: Increase damage<br>• <u>LvL 3</u>: Increase damage<br>• <u>LvL 4</u>: Increase damage<br>• <u>LvL 5</u>: Increase damage"), list("type" = "KiManipulation", "name" = "Ki Manipulation", "icon" = 'kitechtree.dmi', "iconState" = "15", "cost" = "1", "Txt" = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Decrease cd for Ki Blast<br>• <u>LvL 2</u>: Decrease cd for Ki Blast<br>• <u>LvL 3</u>: Decrease cd for Energy Dan<br>• <u>LvL 4</u>: Decrease cd for Energy Dan<br>• <u>LvL 5</u>: Decrease cd for Energy Dan"), "", list("type" = "KiBlast", "name" = "Ki Blast", "icon" = 'kitechtree.dmi', "iconState" = "17", "cost" = "1", "Txt" = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Learn Ki Blast<br>• <u>LvL 2</u>: Increase damage<br>• <u>LvL 3</u>: Increase damage<br>• <u>LvL 4</u>: Increase damage<br>• <u>LvL 5</u>: Increase damage"), "")
	var/tmp/melee_actions = alist(1 = list("type" = "GoldenDragonFist", "name" = "Golden Dragon Fist", "icon" = 'meleetechtree.dmi', "iconState" = "1", "cost" = "3", "Txt" = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Learn Golden Dragon Fist<br>• <u>LvL 2</u>: Increase damage<br>• <u>LvL 3</u>: Increase damage<br>• <u>LvL 4</u>: Increase damage<br>• <u>LvL 5</u>: Increase damage"), 2 = list("type" = "DynamitePunch", "name" = "Dynamite Punch", "icon" = 'meleetechtree.dmi', "iconState" = "2", "cost" = "3", "Txt" = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Learn Dynamite Punch<br>• <u>LvL 2</u>: Increase damage<br>• <u>LvL 3</u>: Increase damage<br>• <u>LvL 4</u>: Increase damage<br>• <u>LvL 5</u>: Increase damage"), 3 = list("type" = "ShockWave", "name" = "Shock Wave", "icon" = 'meleetechtree.dmi', "iconState" = "3", "cost" = "3", "Txt" = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Learn Shock Wave<br>• <u>LvL 2</u>: Increase damage<br>• <u>LvL 3</u>: Increase damage<br>• <u>LvL 4</u>: Increase damage<br>• <u>LvL 5</u>: Increase damage"), 4 = list("type" = "PowerStrike", "name" = "Power Strike", "icon" = 'meleetechtree.dmi', "iconState" = "4", "cost" = "3", "Txt" = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Increase len for Dragon Punch<br>• <u>LvL 2</u>: Increase len for Dragon Punch<br>• <u>LvL 3</u>: Increase len for Dragon Punch<br>• <u>LvL 4</u>: Decrease cd for Dragon Punch<br>• <u>LvL 5</u>: Decrease cd for Dragon Punch"), 5 = list("type" = "SwiftStrike", "name" = "Swift Strike", "icon" = 'meleetechtree.dmi', "iconState" = "5", "cost" = "3", "Txt" = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Increase dmg for Focused Punch<br>• <u>LvL 2</u>: Increase dmg for Focused Punch<br>• <u>LvL 3</u>: Increase dmg for Focused Punch<br>• <u>LvL 4</u>: Increase dmg for Focused Punch<br>• <u>LvL 5</u>: Increase dmg for Focused Punch"), 6 = list("type" = "FocusStrike", "name" = "Focus Strike", "icon" = 'meleetechtree.dmi', "iconState" = "6", "cost" = "3", "Txt" = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Increase length for Ki Punch<br>• <u>LvL 2</u>: Increase length for Ki Punch<br>• <u>LvL 3</u>: Increase length for Ki Punch<br>• <u>LvL 4</u>: Decrease cd for Ki Punch<br>• <u>LvL 5</u>: Decrease cd for Ki Punch"), 7 = list("type" = "DragonFist", "name" = "Dragon Fist", "icon" = 'meleetechtree.dmi', "iconState" = "7", "cost" = "2", "Txt" = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Learn Dragon Fist<br>• <u>LvL 2</u>: Increase damage<br>• <u>LvL 3</u>: Increase damage<br>• <u>LvL 4</u>: Increase damage<br>• <u>LvL 5</u>: Increase damage"), 8 = list("type" = "Zanzoken", "name" = "Zanzoken", "icon" = 'meleetechtree.dmi', "iconState" = "8", "cost" = "2", "Txt" = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Learn Zanzoken<br>• <u>LvL 2</u>: Decrease cooldown<br>• <u>LvL 3</u>: Decrease cooldown<br>• <u>LvL 4</u>: Decrease cooldown<br>• <u>LvL 5</u>: Decrease cooldown"), 9 = list("type" = "KiPunch", "name" = "Ki Punch", "icon" = 'meleetechtree.dmi', "iconState" = "9", "cost" = "2", "Txt" = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Learn Ki Punch<br>• <u>LvL 2</u>: Increase damage<br>• <u>LvL 3</u>: Increase damage<br>• <u>LvL 4</u>: Increase damage<br>• <u>LvL 5</u>: Increase damage"), 10 = list("type" = "DazingStrike", "name" = "Dazing Strike", "icon" = 'meleetechtree.dmi', "iconState" = "10", "cost" = "2", "Txt" = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Increase daze chance to 8%<br>• <u>LvL 2</u>: Increase daze chance to 10%<br>• <u>LvL 3</u>: Increase daze chance to 12%<br>• <u>LvL 4</u>: Increase daze chance to 14%<br>• <u>LvL 5</u>: Increase daze chance to 16%"), 11 = list("type" = "SwiftArms", "name" = "Swift Arms", "icon" = 'meleetechtree.dmi', "iconState" = "11", "cost" = "2", "Txt" = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Increase dmg for Focused Punch<br>• <u>LvL 2</u>: Increase dmg for Focused Punch<br>• <u>LvL 3</u>: Increase dmg for Focused Punch<br>• <u>LvL 4</u>: Increase dmg for Focused Punch<br>• <u>LvL 5</u>: Increase dmg for Focused Punch"), 12 = list("type" = "WolfFangFist", "name" = "Wolf Fang Fist", "icon" = 'meleetechtree.dmi', "iconState" = "12", "cost" = "2", "Txt" = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Learn Wolf Fang Fist<br>• <u>LvL 2</u>: Increase damage<br>• <u>LvL 3</u>: Increase damage<br>• <u>LvL 4</u>: Increase damage<br>• <u>LvL 5</u>: Increase damage"), 13 = list("type" = "WindStrike", "name" = "Wind Strike", "icon" = 'meleetechtree.dmi', "iconState" = "13", "cost" = "1", "Txt" = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Increase len for Focused Punch<br>• <u>LvL 2</u>: Increase len for Focused Punch<br>• <u>LvL 3</u>: Increase len for Focused Punch<br>• <u>LvL 4</u>: Increase len for Focused Punch<br>• <u>LvL 5</u>: Increase len for Focused Punch"), 14 = list("type" = "Dash", "name" = "Dash", "icon" = 'meleetechtree.dmi', "iconState" = "14", "cost" = "1", "Txt" = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Learn Dash<br>• <u>LvL 2</u>: Decrease cooldown<br>• <u>LvL 3</u>: Decrease cooldown<br>• <u>LvL 4</u>: Decrease cooldown<br>• <u>LvL 5</u>: Decrease cooldown"), 15 = list("type" = "RapidStrike", "name" = "Rapid Strike", "icon" = 'meleetechtree.dmi', "iconState" = "15", "cost" = "1", "Txt" = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Decrease cd for Focused Punch<br>• <u>LvL 2</u>: Decrease cd for Focused Punch<br>• <u>LvL 3</u>: Decrease cd for Focused Punch<br>• <u>LvL 4</u>: Decrease cd for Focused Punch<br>• <u>LvL 5</u>: Decrease cd for Focused Punch"), 16 = "", 17 = list("type" = "FocusedPunch", "name" = "Focused Punch", "icon" = 'meleetechtree.dmi', "iconState" = "17", "cost" = "1", "Txt" = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Learn Focused Punch<br>• <u>LvL 2</u>: Increase damage<br>• <u>LvL 3</u>: Increase damage<br>• <u>LvL 4</u>: Increase damage<br>• <u>LvL 5</u>: Increase damage"), 18 = "")
	var/tmp/def_actions = alist(1 = list("type" = "EnergyBall", "name" = "Energy Ball", "icon" = 'deftechtree.dmi', "iconState" = "1", "cost" = "3", "Txt" = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Learn Energy Ball<br>• <u>LvL 2</u>: Increase duration<br>• <u>LvL 3</u>: Increase duration<br>• <u>LvL 4</u>: Increase duration<br>• <u>LvL 5</u>: Increase duration"), 2 = list("type" = "HanaGaeshi", "name" = "Hana Gaeshi", "icon" = 'deftechtree.dmi', "iconState" = "2", "cost" = "3", "Txt" = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Learn Hana Gaeshi<br>• <u>LvL 2</u>: Increase duration<br>• <u>LvL 3</u>: Increase duration<br>• <u>LvL 4</u>: Increase duration<br>• <u>LvL 5</u>: Increase duration"), 3 = list("type" = "EnergyShield", "name" = "Energy Shield", "icon" = 'deftechtree.dmi', "iconState" = "3", "cost" = "3", "Txt" = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Learn Energy Shield<br>• <u>LvL 2</u>: Increase duration<br>• <u>LvL 3</u>: Increase duration<br>• <u>LvL 4</u>: Increase duration<br>• <u>LvL 5</u>: Increase duration"), 4 = list("type" = "Quickness", "name" = "Quickness", "icon" = 'deftechtree.dmi', "iconState" = "5", "cost" = "3", "Txt" = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Decrease Energy Rings cd<br>• <u>LvL 2</u>: Decrease Energy Rings cd<br>• <u>LvL 3</u>: Decrease Energy Rings cd<br>• <u>LvL 4</u>: Decrease Energy Rings cd<br>• <u>LvL 5</u>: Decrease Energy Rings cd"), 5 = list("type" = "Deflect", "name" = "Deflect", "icon" = 'deftechtree.dmi', "iconState" = "5", "cost" = "3", "Txt" = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Increase Deflect to 2%<br>• <u>LvL 2</u>: Increase Deflect to 5%<br>• <u>LvL 3</u>: Increase Deflect to 7%<br>• <u>LvL 4</u>: Increase Deflect to 9%<br>• <u>LvL 5</u>: Increase Deflect to 11%"), 6 = list("type" = "Fortitude", "name" = "Fortitude", "icon" = 'deftechtree.dmi', "iconState" = "6", "cost" = "3", "Txt" = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Decrease Energy Barrier cd<br>• <u>LvL 2</u>: Decrease Energy Barrier cd<br>• <u>LvL 3</u>: Decrease Energy Barrier cd<br>• <u>LvL 4</u>: Decrease Energy Barrier cd<br>• <u>LvL 5</u>: Decrease Energy Barrier cd"), 7 = list("type" = "EnergyRings", "name" = "Energy Rings", "icon" = 'deftechtree.dmi', "iconState" = "7", "cost" = "2", "Txt" = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Learn Energy Rings<br>• <u>LvL 2</u>: Increase duration<br>• <u>LvL 3</u>: Increase duration<br>• <u>LvL 4</u>: Increase duration<br>• <u>LvL 5</u>: Increase duration"), 8 = list("type" = "Illusion", "name" = "Illusion", "icon" = 'deftechtree.dmi', "iconState" = "8", "cost" = "2", "Txt" = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Learn Illusion<br>• <u>LvL 2</u>: Add +1 Illusion<br>• <u>LvL 3</u>: Add +1 Illusion<br>• <u>LvL 4</u>: Add +1 Illusion<br>• <u>LvL 5</u>: Add +1 Illusion"), 9 = list("type" = "EnergyBarrier", "name" = "Energy Barrier", "icon" = 'deftechtree.dmi', "iconState" = "9", "cost" = "2", "Txt" = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Learn Energy Barrier<br>• <u>LvL 2</u>: Increase duration<br>• <u>LvL 3</u>: Increase duration<br>• <u>LvL 4</u>: Increase duration<br>• <u>LvL 5</u>: Increase duration"), 10 = list("type" = "Endurance", "name" = "Endurance", "icon" = 'deftechtree.dmi', "iconState" = "10", "cost" = "2", "Txt" = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Increase Confuse Wave damage<br>• <u>LvL 2</u>: Increase Confuse Wave damage<br>• <u>LvL 3</u>: Increase Confuse Wave damage<br>• <u>LvL 4</u>: Increase Confuse Wave damage<br>• <u>LvL 5</u>: Increase Confuse Wave damage"), 11 = list("type" = "ConfuseWave", "name" = "Confuse Wave", "icon" = 'deftechtree.dmi', "iconState" = "11", "cost" = "2", "Txt" = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Learn Confuse Wave<br>• <u>LvL 2</u>: Increase damage<br>• <u>LvL 3</u>: Increase damage<br>• <u>LvL 4</u>: Increase damage<br>• <u>LvL 5</u>: Increase damage"), 12 = list("type" = "Evasion", "name" = "Evasion", "icon" = 'deftechtree.dmi', "iconState" = "12", "cost" = "2", "Txt" = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Decrease Confuse Wave cd<br>• <u>LvL 2</u>: Decrease Confuse Wave cd<br>• <u>LvL 3</u>: Decrease Confuse Wave cd<br>• <u>LvL 4</u>: Decrease Confuse Wave cd<br>• <u>LvL 5</u>: Decrease Confuse Wave cd"), 13 = list("type" = "ThrowStrike", "name" = "Throw Strike", "icon" = 'deftechtree.dmi', "iconState" = "13", "cost" = "1", "Txt" = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Decrease Throw Strike cd<br>• <u>LvL 2</u>: Decrease Throw Strike cd<br>• <u>LvL 3</u>: Decrease Throw Strike cd<br>• <u>LvL 4</u>: Decrease Throw Strike cd<br>• <u>LvL 5</u>: Decrease Throw Strike cd"), 14 = list("type" = "SolarFlare", "name" = "Solar Flare", "icon" = 'deftechtree.dmi', "iconState" = "14", "cost" = "1", "Txt" = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Learn Solar Flare<br>• <u>LvL 2</u>: Increase duration<br>• <u>LvL 3</u>: Increase duration<br>• <u>LvL 4</u>: Increase duration<br>• <u>LvL 5</u>: Increase duration"), 15 = list("type" = "SolarQuickness", "name" = "Solar Quickness", "icon" = 'deftechtree.dmi', "iconState" = "15", "cost" = "1", "Txt" = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Decrease Solar Flare cd<br>• <u>LvL 2</u>: Decrease Solar Flare cd<br>• <u>LvL 3</u>: Decrease Solar Flare cd<br>• <u>LvL 4</u>: Decrease Solar Flare cd<br>• <u>LvL 5</u>: Decrease Solar Flare cd"), 16 = "", 17 = list("type" = "Throw", "name" = "Throw", "icon" = 'deftechtree.dmi', "iconState" = "17", "cost" = "1", "Txt" = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Learn Throw<br>• <u>LvL 2</u>: Decrease cooldown<br>• <u>LvL 3</u>: Decrease cooldown<br>• <u>LvL 4</u>: Decrease cooldown<br>• <u>LvL 5</u>: Decrease cooldown"), 18 = "")
	var/list/myClothes = list()
	var/list/personal_chat_messages = list()
	var/list/game_log_messages = list()
	var/view_game_log
	var/cur_chat_mode = "World-Say"
	var/worldmute = 0
	var/earthwishtime = 0
	var/namekwishtime = 0
	var/list/categories = list("Interaction commands" = list("Casino Play" = "p", "Scouter Scan" = "", "Get" = "g", "Talk" = "x", "Body Swap" = "", "Body Return" = "", "HealMe" = "b", "LevelUp" = "n"), "Movement" = list("North" = "north", "South" = "south", "East" = "east", "West" = "west"), "Passive attacks" = list("Punch" = "q", "Fly" = "f", "Transform" = "", "Revert" = "", "Instant Transmission" = "", "Rest" = "v", "Power Up" = "c", "Kaioken" = "", "Sense" = "", "Meditate" = ""), "Ki attacks" = list("Ki Blast" = "", "Energy Dan" = "", "Crusher Ball" = "", "Kamehameha" = "", "Buster Cannon" = "", "Big Bang" = "", "Beam Cannon" = "", "Ki Sword" = "", "Ten X Kamehameha" = ""), "Melee attacks" = list("Focused Punch" = "", "Dash" = "", "Wolf Fang Fist" = "", "Zanzoken" = "", "Dragon Fist" = "", "Ki Punch" = "", "Dynamite Punch" = "", "Shock Wave" = "", "Golden Dragon Fist" = ""), "Def attacks" = list("Throw" = "", "Solar Flare" = "", "Confuse Wave" = "", "Energy Barrier" = "", "Energy Rings" = "", "Illusion" = "", "Energy Shield" = "", "Hana Gaeshi" = "", "Energy Ball" = ""))
	var/list/available_commands = list("Casino Play", "HealMe", "Scouter Scan", "Get", "Body Swap", "Body Return", "Talk", "Punch", "Fly", "Rest", "Transform", "Revert", "Instant Transmission", "Kaioken", "Sense", "Power Up", "Ki Blast", "Energy Dan", "Crusher Ball", "Kamehameha", "Buster Cannon", "Big Bang", "Beam Cannon", "Ki Sword", "Ten X Kamehameha", "Focused Punch", "Dash", "Wolf Fang Fist", "Zanzoken", "Dragon Fist", "Ki Punch", "Dynamite Punch", "Shock Wave", "Golden Dragon Fist", "Throw", "Solar Flare", "Confuse Wave", "Energy Barrier", "Energy Rings", "Energy Shield", "Hana Gaeshi", "Energy Ball", "Illusion")
	var/list/sagaKillsList = list("Sergeant Metallic" = "false", "Sergeant Purple" = "false", "General White" = "false", "General Blue" = "false", "Commander Red" = "false", "Dracula Man" = "false", "Invisible Man" = "false", "Mummy Man" = "false", "Devil Man" = "false", "Tao Pai" = "false", "King Piccolo" = "false", "Raditz" = "false", "Nappa" = "false", "Dodoria" = "false", "Zarbon" = "false", "Guldo" = "false", "Recoome" = "false", "Burter" = "false", "Jeice" = "false", "Captain Ginyu" = "false", "Frieza" = "false", "Cooler" = "false", "Android 13" = "false", "Android 14" = "false", "Android 15" = "false", "Android 16" = "false", "Android 17" = "false", "Android 18" = "false", "Android 19" = "false", "Cell" = "false", "Spopovich" = "false", "Yamu" = "false", "Pui Pui" = "false", "Dabura" = "false", "Babidi" = "false", "Buu" = "false", "Janemba" = "false", "General Rilldo" = "false", "Bebi" = "false", "Super 17" = "false")
	var/tmp/last_movement_time = 0
	var/tmp/current_dir
	var/tmp/movement_loop_active = 0
	var/tmp/list/active_auras = list()
	var/tmp/obj/AuraManager/aura_manager = new/obj/AuraManager()
	var/tmp/CharacterSheet_is_open = 0
	var/tmp/list/hud_elements = list()
	var/active_quest_id
	var/tmp/last_quest_direction
	var/list/quests = list()
	var/list/kills = list()
	var/list/inventory = list()
	var/tmp/datum/Quest/quest_ready_to_complete
	var/tmp/list/save_properties = list("myName", "race", "icon", "Gender", "dead", "level", "zenni", "bankedzenni", "planet", "kipower", "strength", "defense", "maxpowerlevel", "powerlevel", "maxki", "ki", "maxstamina", "stamina", "maxexp", "exp", "techniquePoints", "battlepoints", "critical", "dodge", "quests", "Kaioken", "bubblechought", "bubblegumchought", "gregoryhit", "energy", "maxenergy", "tail", "features", "eyes", "hair", "skin", "hairstyle", "electricity", "safezone", "questzone", "coins", "myClothes", "contents", "zanzoken_active", "guild", "guildname", "guildtag", "guildrank", "guildlevel", "guildinvites", "name", "admin", "admin_rank", "admin_tag", "mutereason", "mutetime", "muted", "originalmutetime", "originaljailtime", "jailed", "jailtime", "jailreason", "banned", "muted", "arena", "inspace", "joindate", "transformedlvl", "auraon", "tailon", "swapped", "arenakills", "arenadeaths", "energybarrier", "enter_cooldown", "PM", "BlockList", "active_quest_id", "categories", "sagaKillsList")
	var/tmp/slotSelected = 0
	var/tmp/Afk = 0
	var/tmp/Frozen = 0
	var/tmp/techTreeVisible = 0
	var/tmp/attacking = 0
	var/tmp/dashing = 0
	var/zanzoken_active = 0
	var/list/learnedTechniques = list()
	var/list/activeCooldowns = list()
	var/list/BlockList = list()
	var/race = 0
	var/skin = 0
	var/hair = 0
	var/hairstyle = 0
	var/tail = 0
	var/eyes = 0
	var/features = 0
	var/electricity = 0
	var/Gender = 0
	var/zenni = 0
	var/coins = 0
	var/bankedzenni = 0
	var/planet = 0
	var/maxki = 0
	var/ki = 0
	var/stamina = 0
	var/maxstamina = 0
	var/maxexp = 0
	var/exp = 0
	var/energy = 0
	var/maxenergy = 0
	var/PM = 1
	var/techniquePoints = 0
	var/battlepoints = 0
	var/questzone = 0
	var/safezone = 0
	var/bubblechought = 0
	var/bubblegumchought = 0
	var/gregoryhit = 0
	var/guild
	var/guildname
	var/guildtag
	var/guildrank
	var/guildlevel
	var/guildinvites = 1
	var/arena = 0
	var/inspace = 0
	var/joindate = 0
	var/arenakills = 0
	var/arenadeaths = 0
	var/swapped = 0
	var/energyshield = 0
	var/energybarrier = 0
	var/enter_cooldown = 0
	var/lastBagTab = "clothes-tab"
	var/tmp/tech_tree_hud
	var/tmp/tech_tree_is_open = 0
	var/tmp/active_tree = "kiMenu"
	var/tmp/tech_update_is_open = 0
	var/tmp/dash_duration = 7
	var/tmp/dash_effect_counter = 0
	var/tmp/image/meditate_hud
	var/tmp/meditating = 0
	var/tmp/image/powerup_hud
	var/tmp/correct_direction
	var/tmp/incorrect_attempts = 0
	var/tmp/max_incorrect_attempts = 2
	var/tmp/input_locked = 0
	var/tmp/poweruping = 0
	var/tmp/image/rest_hud
	var/tmp/resting = 0
	var/tmp/transformedlvl = 0
	var/tmp/auraon = 1
	var/tmp/tailon = 0
	var/tmp/transforming = 0
/mob/afterimage
/obj/Aura
	var/list/aura_parts = list()
/obj/AuraManager
/obj/Barber
	icon = 'White.dmi'
	density = 1
/obj/Battle
/obj/Casino_Items
	icon = 'ObjsCasino.dmi'
	density = 1
	var/list/Casinocombo = list()
	var/spinning = 0
/obj/ClothesShop
	icon = 'NPCs_1.dmi'
	icon_state = "Shop"
	density = 1
	var/list/ShopList = list()
/obj/Clothing
	var/worn = 0
	var/cost = 0
	var/Amount = 1
/obj/ConfuseEffect
	icon = 'Confused.dmi'
	layer = 5
	vis_flags = 12
	pixel_y = 8
/obj/DazeEffect
	icon = 'Daze.dmi'
	layer = 5
	vis_flags = 12
	pixel_y = 8
/obj/DisplayRaces
/obj/GoButton
	icon = 'Arena.dmi'
	icon_state = "gobutton"
	var/arena_id = 0
/obj/GuildBase
	icon = 'GuildBase_1.dmi'
	icon_state = "Terminal-Stop"
	density = 1
	var/Capping = 0
	var/Secure = 0
	var/tmp/code_challenge = 0
/obj/HUD
/obj/Hud
	layer = 100
	var/text_position = "3:-23,19:-13"
	var/hud_size = 1.5
	var/icon_base = "0"
/obj/HudArena
/obj/Indicators
/obj/Items
	var/cost
	var/Amount = 1
	var/usable = 0
/obj/MapFixes
/obj/NPC
/obj/Npcs
	icon = 'NPCs_1.dmi'
	density = 1
	var/PortretIcon
	var/npctext
	var/interaction_range
/obj/Open_Close
	icon = 'Arena.dmi'
	icon_state = "A1-Open"
	var/arena_id = 0
/obj/Planets
	icon = 'Obj_Planets.dmi'
	var/cost = 0
	var/target_x = 0
	var/target_y = 0
	var/target_z = 0
/obj/QuestItem
	density = 1
	var/tmp/text_ = ""
	var/tmp/text_questCompleted_ = ""
	var/tmp/text_questReward_ = ""
	var/tmp/text_questonGoing_ = ""
	var/tmp/questlvl = 1
	var/tmp/creationFunction
	var/tmp/QuestName
	var/tmp/PortretIcon
/obj/SpaceShips
	icon = 'Structure.dmi'
	icon_state = "launchpad"
	density = 1
	var/list/ShopList = list()
/obj/Stylist
	icon = 'NPCs_1.dmi'
	icon_state = "Stylist"
/obj/Technique
	var/cost = 0
	var/attackSpeed = 0
	var/cooldown = 0
	var/remaining_cooldown = 0
	var/tmp/cooldown_start_time = 0
	var/tmp/learncost = 0
	var/tmp/updateTxT = 0
	var/tmp/updateLevel = 0
	var/tmp/passive = 0
	var/tmp/fullcooldown = 0
	var/tmp/Length = 0
	var/tmp/last_decrement_time = 0
/obj/beams
	icon = 'Blasts.dmi'
	density = 1
	var/length = 10
	var/splash_radius = "non"
	var/power = 0
	var/in_use
	var/didexplosion = 0
	var/statspower = 0
	var/dontDelete = 0
	var/atom/movable/owner
	var/already_hit
	var/can_move = 1
	speed = 8
/obj/match
	icon = 'Arena.dmi'
	icon_state = "match"
	var/arena_id = 0
/obj/overlay
/obj/rdybutton
	icon = 'Arena.dmi'
	icon_state = "notready"
	var/arena_id = 0
/obj/shieldOverlay
	icon = 'GuildBase_1.dmi'
	icon_state = "PSShield-On"
/obj/zenni_Bag
	var/amount = 0
/turf/Arena
	icon = 'Arena.dmi'
	icon_state = "duelpad"
/turf/Barriers
	icon = 'GuildBase_1.dmi'
	icon_state = "DoorShield-On"
	density = 1
	var/shield_for_defender = 0
/turf/Guild_War
	icon = 'GuildBase_Turfs.dmi'
/turf/MapEffects
/turf/Planets
/turf/Warps
/datum/QuestObjective/CollectObjective
	target_type = /obj/QuestItem
/datum/QuestObjective/KillObjective
/datum/Reward/Experience
/datum/Reward/Zenni
/mob/Defenders/Defender1
	defender_index = 1
/mob/Defenders/Defender2
	defender_index = 2
/mob/Defenders/Defender3
	defender_index = 3
/mob/Defenders/Defender4
	defender_index = 4
/mob/Monsters/Ancient_Beast
	icon = 'Ancient Beast.dmi'
	speed = 1
	myName = "Ancient Beast"
	level = 30
	range_attack = list(/obj/beams/Acid)
	planet = "Vegeta"
/mob/Monsters/Android_13
	icon = 'Android 13.dmi'
	speed = 1
	myName = "Android 13"
	level = 70
	range_attack = list(/obj/beams/KiBlastAI)
	planet = "Earth"
	max_forms = 2
	form_data = list(list("icon" = 'Android 13.dmi', "level" = 70), list("icon" = 'Super Android 13.dmi', "level" = 71))
/mob/Monsters/Android_14
	icon = 'Android 14.dmi'
	speed = 1
	myName = "Android 14"
	level = 70
	range_attack = list(/obj/beams/KiBlastAI)
	planet = "Earth"
/mob/Monsters/Android_15
	icon = 'Android 15.dmi'
	speed = 1
	myName = "Android 15"
	level = 70
	range_attack = list(/obj/beams/KiBlastAI)
	planet = "Earth"
/mob/Monsters/Android_16
	icon = 'Android 16.dmi'
	speed = 1
	myName = "Android 16"
	level = 72
	range_attack = list(/obj/beams/KiBlastAI)
	planet = "Earth"
/mob/Monsters/Android_17
	icon = 'Android 17.dmi'
	speed = 1
	myName = "Android 17"
	level = 74
	range_attack = list(/obj/beams/KiBlastAI)
	planet = "Earth"
/mob/Monsters/Android_18
	icon = 'Android 18.dmi'
	speed = 1
	myName = "Android 18"
	level = 73
	range_attack = list(/obj/beams/KiBlastAI)
	planet = "Earth"
/mob/Monsters/Android_19
	icon = 'Android 19.dmi'
	speed = 1
	myName = "Android 19"
	level = 71
	range_attack = list(/obj/beams/KiBlastAI)
	planet = "Earth"
/mob/Monsters/Babidi
	icon = 'Babidi.dmi'
	speed = 1
	myName = "Babidi"
	level = 98
	range_attack = list(/obj/beams/KiBlastAI)
	planet = "Earth"
/mob/Monsters/Baby_Saibaman
	icon = 'Baby Saibaman.dmi'
	speed = 1
	myName = "Baby Saibaman"
	level = 3
	planet = "Earth"
/mob/Monsters/Bardock
	icon = 'White.dmi'
	speed = 1
	myName = "Bardock"
	level = 37
	range_attack = list(/obj/beams/KiBlastAI)
	planet = "Vegeta"
/mob/Monsters/Bebi
	icon = 'Bebi_2.dmi'
	speed = 1
	myName = "Bebi"
	level = 153
	range_attack = list(/obj/beams/KiBlastAI)
	planet = "Bebi"
	max_forms = 2
	form_data = list(list("icon" = 'Bebi_2.dmi', "level" = 155), list("icon" = 'Bebi_4.dmi', "level" = 155))
/mob/Monsters/Bebi_Earthling
	icon = 'White.dmi'
	is_wandering = 1
	myName = "Bebi Earthling"
	planet = "Bebi"
	level = 144
/mob/Monsters/Bio_Saibaman
	icon = 'Bio Saibaman.dmi'
	speed = 1
	myName = "Mutated Saibaman"
	range_attack = list(/obj/beams/Acid)
	level = 7
	planet = "Earth"
/mob/Monsters/Brolly
	icon = 'Brolly.dmi'
	speed = 1
	myName = "Brolly"
	level = 87
	range_attack = list(/obj/beams/KiBlastAI)
	planet = "Earth"
	max_forms = 3
	form_data = list(list("icon" = 'Brolly.dmi', "level" = 87), list("icon" = 'Brolly SSJ.dmi', "level" = 88), list("icon" = 'Brolly USSJ.dmi', "level" = 90))
/mob/Monsters/Burter
	icon = 'Burter.dmi'
	speed = 1
	myName = "Burter"
	level = 50
	range_attack = list(/obj/beams/KiBlastAI)
	planet = "Namek"
/mob/Monsters/Buu
	icon = 'Buu_1.dmi'
	speed = 1
	myName = "Majin"
	level = 105
	range_attack = list(/obj/beams/KiBlastAI)
	planet = "Earth"
	max_forms = 4
	form_data = list(list("icon" = 'Buu_1.dmi', "level" = 105), list("icon" = 'Buu_2.dmi', "level" = 107), list("icon" = 'Buu_3.dmi', "level" = 108), list("icon" = 'Buu_4.dmi', "level" = 110))
/mob/Monsters/Captain_Ginyu
	icon = 'Captain Ginyu.dmi'
	speed = 1
	myName = "Captain Ginyu"
	level = 52
	range_attack = list(/obj/beams/KiBlastAI)
	planet = "Namek"
/mob/Monsters/Cell
	icon = 'Cell 1.dmi'
	speed = 1
	myName = "Cell"
	level = 74
	range_attack = list(/obj/beams/KiBlastAI)
	planet = "Earth"
	max_forms = 4
/mob/Monsters/Cell_Jr
	icon = 'Cell Jr.dmi'
	speed = 1
	myName = "Cell Jr."
	level = 72
	range_attack = list(/obj/beams/KiBlastAI)
	planet = "Earth"
/mob/Monsters/Changling
	icon = 'Cooler_1.dmi'
	speed = 1
	myName = "Changling"
	level = 68
	range_attack = list(/obj/beams/KiBlastAI)
	planet = "Frieza 79"
/mob/Monsters/Citizen
	icon = 'White.dmi'
	is_wandering = 1
	myName = "Earthling"
	planet = "Earth"
	race = "Earthling"
	level = 2
/mob/Monsters/Commander_Red
	icon = 'Commander Red.dmi'
	speed = 1
	myName = "Commander Red"
	level = 19
	range_attack = list(/obj/beams/Knife)
	planet = "Earth"
/mob/Monsters/Cooler
	icon = 'Cooler_1.dmi'
	speed = 1
	myName = "Cooler"
	level = 68
	range_attack = list(/obj/beams/KiBlastAI)
	planet = "Frieza 79"
	max_forms = 4
	form_data = list(list("icon" = 'Cooler_1.dmi', "level" = 68), list("icon" = 'Cooler_2.dmi', "level" = 70), list("icon" = 'Cooler_3.dmi', "level" = 71), list("icon" = 'Cooler_5.dmi', "level" = 72))
/mob/Monsters/Cybernetic_Saibaman
	icon = 'Cybernetic Saibaman.dmi'
	speed = 1
	myName = "Cybernetic Saibaman"
	level = 118
	range_attack = list(/obj/beams/KiBlastAI)
	planet = "M2"
/mob/Monsters/Dabura
	icon = 'Dabura.dmi'
	speed = 1
	myName = "Dabura"
	level = 95
	range_attack = list(/obj/beams/KiBlastAI)
	planet = "Earth"
/mob/Monsters/Devil_Man
	icon = 'Devil Man.dmi'
	speed = 1
	myName = "Devil Man"
	level = 22
	range_attack = list(/obj/beams/KiBlastAI)
	planet = "Earth"
/mob/Monsters/Dodoria
	icon = 'Dodoria.dmi'
	speed = 1
	myName = "Dodoria"
	level = 45
	range_attack = list(/obj/beams/KiBlastAI)
	planet = "Namek"
/mob/Monsters/Dracula_Man
	icon = 'Dracula Man.dmi'
	speed = 1
	myName = "Dracula Man"
	level = 20
	range_attack = list(/obj/beams/KiBlastAI)
	planet = "Earth"
/mob/Monsters/Dummy
	icon = 'Monsters_1.dmi'
	icon_state = "Dummy"
	myName = "Dummy"
	planet = "Earth"
/mob/Monsters/Elite_Saibaman
	icon = 'Elite Saibaman.dmi'
	speed = 1
	myName = "Elite Saibaman"
	level = 152
	range_attack = list(/obj/beams/KiBlastAI)
	planet = "Bebi"
/mob/Monsters/Elite_Saiyan
	icon = 'White.dmi'
	speed = 1
	myName = "Saiyan Elite"
	level = 36
	range_attack = list(/obj/beams/KiBlastAI)
	planet = "Vegeta"
/mob/Monsters/Evil_Namek
	icon = 'Namek_3.dmi'
	speed = 1
	myName = "Evil Namek"
	level = 38
	range_attack = list(/obj/beams/KiBlastAI)
	planet = "Namek"
/mob/Monsters/Factory_Elite
	icon = 'Factory Elite.dmi'
	speed = 1
	myName = "Factory Elite"
	level = 135
	range_attack = list(/obj/beams/KiBlastAI)
	planet = "M2"
/mob/Monsters/Factory_Patroller
	icon = 'Factory Patroller.dmi'
	speed = 1
	myName = "Factory Patroller"
	level = 129
	range_attack = list(/obj/beams/KiBlastAI)
	planet = "M2"
/mob/Monsters/Fire_Demon
	icon = 'Fire Demon.dmi'
	speed = 1
	myName = "Fire Demon"
	level = 170
	range_attack = list(/obj/beams/KiBlastAI)
	planet = "Earth"
/mob/Monsters/Fire_Elemental
	icon = 'Fire Elemental.dmi'
	speed = 1
	myName = "Fire Elemental"
	level = 164
	range_attack = list(/obj/beams/KiBlastAI)
	planet = "Earth"
/mob/Monsters/Frieza
	icon = 'Frieza_1.dmi'
	speed = 1
	myName = "Frieza"
	level = 45
	range_attack = list(/obj/beams/KiBlastAI)
	planet = "Namek"
	max_forms = 4
	form_data = list(list("icon" = 'Frieza_1.dmi', "level" = 45), list("icon" = 'Frieza_2.dmi', "level" = 50), list("icon" = 'Frieza_3.dmi', "level" = 52), list("icon" = 'Frieza_4.dmi', "level" = 55))
/mob/Monsters/Frozen_Demon
	icon = 'Frozen Demon.dmi'
	speed = 1
	myName = "Frozen Demon"
	level = 86
	range_attack = list(/obj/beams/KiBlastAI)
	planet = "Earth"
/mob/Monsters/Frozen_Elemental
	icon = 'Frozen Elemental.dmi'
	speed = 1
	myName = "Frozen Elemental"
	level = 85
	range_attack = list(/obj/beams/KiBlastAI)
	planet = "Earth"
/mob/Monsters/Garlic_Junior
	icon = 'Garlic Junior.dmi'
	speed = 1
	myName = "Garlic Jr."
	level = 60
	range_attack = list(/obj/beams/KiBlastAI)
	planet = "Earth"
/mob/Monsters/General_Blue
	icon = 'General Blue.dmi'
	speed = 1
	myName = "General Blue"
	level = 18
	range_attack = list(/obj/beams/Knife)
	planet = "Earth"
/mob/Monsters/General_Rilldo
	icon = 'Rilldo 1.dmi'
	speed = 1
	myName = "General Rilldo"
	level = 140
	range_attack = list(/obj/beams/KiBlastAI)
	planet = "M2"
	max_forms = 3
	form_data = list(list("icon" = 'Rilldo 1.dmi', "level" = 140), list("icon" = 'Rilldo 2.dmi', "level" = 142), list("icon" = 'Rilldo 3.dmi', "level" = 145))
/mob/Monsters/General_White
	icon = 'General White.dmi'
	speed = 1
	myName = "General White"
	level = 15
	range_attack = list(/obj/beams/Knife)
	planet = "Earth"
/mob/Monsters/Ginyu_Recruit
	icon = 'Henchman 1.dmi'
	speed = 1
	myName = "Ginyu Recruit"
	level = 65
	range_attack = list(/obj/beams/KiBlastAI)
	planet = "Frieza 79"
/mob/Monsters/Guldo
	icon = 'Guldo.dmi'
	speed = 1
	myName = "Guldo"
	level = 48
	range_attack = list(/obj/beams/KiBlastAI)
	planet = "Namek"
/mob/Monsters/Henchman
	icon = 'Henchman 1.dmi'
	speed = 1
	myName = "Henchman"
	level = 40
	range_attack = list(/obj/beams/KiBlastAI)
	planet = "Namek"
/mob/Monsters/Ice_Demon
	icon = 'Ice Demon.dmi'
	speed = 1
	myName = "Ice Demon"
	level = 84
	range_attack = list(/obj/beams/KiBlastAI)
	planet = "Earth"
/mob/Monsters/Ice_Elemental
	icon = 'Ice Elemental.dmi'
	speed = 1
	myName = "Ice Elemental"
	level = 81
	range_attack = list(/obj/beams/KiBlastAI)
	planet = "Earth"
/mob/Monsters/Ice_Saibaman
	icon = 'Ice Saibaman.dmi'
	speed = 1
	myName = "Snow Saibaman"
	level = 9
	range_attack = list(/obj/beams/IceShardAI)
	planet = "Earth"
/mob/Monsters/Invisible_Man
	icon = 'Invisible Man.dmi'
	speed = 1
	myName = "Invisible Man"
	level = 19
	range_attack = list(/obj/beams/KiBlastAI)
	planet = "Earth"
/mob/Monsters/Janemba
	icon = 'Janemba.dmi'
	speed = 1
	myName = "Janemba"
	level = 105
	range_attack = list(/obj/beams/KiBlastAI)
	planet = "Kaioshin"
/mob/Monsters/Jeice
	icon = 'Jeice.dmi'
	speed = 1
	myName = "Jeice"
	level = 50
	range_attack = list(/obj/beams/KiBlastAI)
	planet = "Namek"
/mob/Monsters/King_Piccolo
	icon = 'King Piccolo.dmi'
	speed = 1
	myName = "King Piccolo"
	level = 24
	range_attack = list(/obj/beams/KiBlastAI)
	speacial_range_attack = list(/obj/beams/Trails/KamehamehaAI)
	special_attack = list("Zanzoken")
	specialRangeProb = 40
	ZanzokenAway = 5
	planet = "Earth"
/mob/Monsters/M2_Guard
	icon = 'M2 Guard.dmi'
	speed = 1
	myName = "M2 Guard"
	level = 110
	range_attack = list(/obj/beams/KiBlastAI)
	planet = "M2"
	speed = 1
	myName = "M2 Guard"
	level = 114
	range_attack = list(/obj/beams/KiBlastAI)
	planet = "M2"
/mob/Monsters/M2_Patroller
	icon = 'M2 Patroller.dmi'
	speed = 1
	myName = "M2 Patroller"
	level = 108
	range_attack = list(/obj/beams/KiBlastAI)
	planet = "M2"
/mob/Monsters/M2_Warrior
	icon = 'M2 Warrior.dmi'
	speed = 1
	myName = "M2_Warrior"
	level = 126
	range_attack = list(/obj/beams/KiBlastAI)
	planet = "M2"
/mob/Monsters/Majin
	icon = 'Buu_1.dmi'
	speed = 1
	myName = "Majin"
	level = 103
	range_attack = list(/obj/beams/KiBlastAI)
	planet = "Earth"
/mob/Monsters/Metal_Saibaman
	icon = 'Metal Saibaman.dmi'
	speed = 1
	myName = "Metal Saibaman"
	level = 26
	range_attack = list(/obj/beams/Acid)
	planet = "Vegeta"
/mob/Monsters/Mist_Earthling
	icon = 'White.dmi'
	speed = 1
	myName = "Mist Earthling"
	level = 57
	range_attack = list(/obj/beams/KiBlastAI)
	planet = "Earth"
/mob/Monsters/Mummy_Man
	icon = 'Mummy Man.dmi'
	speed = 1
	myName = "Mummy Man"
	level = 21
	range_attack = list(/obj/beams/KiBlastAI)
	planet = "Earth"
/mob/Monsters/Namek
	icon = 'Namek_3.dmi'
	speed = 1
	myName = "Namek"
	level = 40
	range_attack = list(/obj/beams/KiBlastAI)
	planet = "Namek"
	is_wandering = 1
/mob/Monsters/Nappa
	icon = 'Nappa.dmi'
	speed = 1
	myName = "Nappa"
	level = 36
	range_attack = list(/obj/beams/KiBlastAI)
	planet = "Earth"
/mob/Monsters/Penguin
	icon = 'Penguin.dmi'
	myName = "Penguin"
	level = 1
	is_wandering = 1
	planet = "Earth"
/mob/Monsters/Pilaf
	icon = 'Pilaf.dmi'
	speed = 1
	myName = "Pilaf"
	level = 9
	planet = "Earth"
/mob/Monsters/Pui_Pui
	icon = 'Pui Pui.dmi'
	speed = 1
	myName = "Pui Pui"
	level = 93
	range_attack = list(/obj/beams/KiBlastAI)
	planet = "Earth"
/mob/Monsters/Rabbit
	icon = 'Rabbit.dmi'
	is_wandering = 1
	myName = "Rabbit"
	planet = "Earth"
	level = 1
/mob/Monsters/Raditz
	icon = 'Raditz.dmi'
	speed = 1
	myName = "Raditz"
	level = 32
	range_attack = list(/obj/beams/KiBlastAI)
	planet = "Earth"
/mob/Monsters/Recoome
	icon = 'Recoome.dmi'
	speed = 1
	myName = "Recoome"
	level = 49
	range_attack = list(/obj/beams/KiBlastAI)
	planet = "Namek"
/mob/Monsters/Red_Ribbon_1
	icon = 'Red Ribbon 1.dmi'
	speed = 1
	myName = "Red Ribbon Solder"
	level = 14
	range_attack = list(/obj/beams/Knife)
	planet = "Earth"
/mob/Monsters/Red_Ribbon_Majors
	icon = 'Red Ribbon 4.dmi'
	speed = 1
	myName = "Red Ribbon Major"
	level = 17
	range_attack = list(/obj/beams/Knife)
	planet = "Earth"
/mob/Monsters/Robotic_Guard
	icon = 'Android_Gray.dmi'
	speed = 1
	myName = "Robotic Guard"
	range_attack = list(/obj/beams/Laser)
	level = 8
	planet = "Earth"
/mob/Monsters/Saibaman
	icon = 'Saibaman.dmi'
	speed = 1
	myName = "Saibaman"
	range_attack = list(/obj/beams/Acid)
	level = 4
	planet = "Earth"
/mob/Monsters/Saiyan
	icon = 'White.dmi'
	speed = 1
	myName = "Saiyan"
	level = 35
	range_attack = list(/obj/beams/KiBlastAI)
	planet = "Vegeta"
/mob/Monsters/Sergeant_Metallic
	icon = 'Sergeant Metallic.dmi'
	speed = 1
	myName = "Sergeant Metallic"
	level = 15
	range_attack = list(/obj/beams/Rocket)
	planet = "Earth"
/mob/Monsters/Sergeant_Purple
	icon = 'Sergeant Purple.dmi'
	speed = 1
	myName = "Sergeant Purple"
	level = 15
	range_attack = list(/obj/beams/Ninja_Star)
	planet = "Earth"
/mob/Monsters/Sergeant_Purple_Fake
	icon = 'Sergeant Purple.dmi'
	speed = 1
	myName = "Sergeant Purple Clone"
	level = 4
	range_attack = list(/obj/beams/Ninja_Star)
	planet = "Earth"
/mob/Monsters/Spopovich
	icon = 'Spopovich.dmi'
	speed = 1
	myName = "Spopovich"
	level = 92
	range_attack = list(/obj/beams/KiBlastAI)
	planet = "Earth"
/mob/Monsters/Super_17
	icon = 'Super 17.dmi'
	speed = 1
	myName = "Super 17"
	level = 160
	range_attack = list(/obj/beams/KiBlastAI)
	planet = "Earth"
/mob/Monsters/Tao_Pai_Pai
	icon = 'Tao Pai Pai2.dmi'
	speed = 1
	myName = "Tao Pai"
	level = 23
	range_attack = list(/obj/beams/KiBlastAI)
	speacial_range_attack = list(/obj/beams/Trails/Dodon_Ray)
	specialRangeProb = 60
	special_attack = list("Zanzoken")
	specialattackprob = 10
	ZanzokenAway = 12
	planet = "Earth"
/mob/Monsters/Yakon
	icon = 'Yakon.dmi'
	speed = 1
	myName = "Yakon"
	level = 95
	range_attack = list(/obj/beams/KiBlastAI)
	planet = "Earth"
/mob/Monsters/Yamu
	icon = 'Yamu.dmi'
	speed = 1
	myName = "Yamu"
	level = 92
	range_attack = list(/obj/beams/KiBlastAI)
	planet = "Earth"
/mob/Monsters/Zarbon
	icon = 'Zarbon.dmi'
	speed = 1
	myName = "Zarbon"
	level = 48
	range_attack = list(/obj/beams/KiBlastAI)
	planet = "Namek"
/mob/Player/Guild
/mob/Player/GuildAdmin
/mob/Player/tmp
	var/spamcheck = 0
	var/lastmsgcount = 0
	var/lastmsg
	var/spamming = 0
/obj/Aura/Part
	vis_flags = 92
	pixel_x = 0
	pixel_y = 0
/obj/Battle/Explosions
/obj/Casino_Items/Casino
	var/cost
/obj/Casino_Items/Combinations
/obj/Casino_Items/Jackpot
	icon_state = "Jackpot"
/obj/Casino_Items/Slot_Machine
	icon_state = "Machine"
/obj/Casino_Items/Spinning
	icon_state = "spinning"
/obj/ClothesShop/Boots_Clothing_Shopkeeper
	name = "BOOTS SHOPKEEPER"
/obj/ClothesShop/Capes_Clothing_Shopkeeper
	name = "CAPES SHOPKEEPER"
/obj/ClothesShop/Gi_Clothing_Shopkeeper
	name = "GI SHOPKEEPER"
/obj/ClothesShop/Gloves_Clothing_Shopkeeper
	name = "GLOVES SHOPKEEPER"
/obj/ClothesShop/Goggles_Shopkeeper
	name = "GOGGLES SHOPKEEPER"
/obj/ClothesShop/Guild_Shopkeeper
	name = "GUILD SHOPKEEPER"
/obj/ClothesShop/Headbands_Clothing_Shopkeeper
	name = "HEADBANDS SHOPKEEPER"
/obj/ClothesShop/Jackets_Clothing_Shopkeeper
	name = "JACKETS SHOPKEEPER"
/obj/ClothesShop/Junk
	name = "SELL SHOPKEEPER"
/obj/ClothesShop/Pants_Clothing_Shopkeeper
	name = "PANTS SHOPKEEPER"
/obj/ClothesShop/Underpants_Clothing_Shopkeeper
	name = "UNDERPANTS SHOPKEEPER"
/obj/ClothesShop/Vests_Clothing_Shopkeeper
	name = "VESTS SHOPKEEPER"
/obj/Clothing/Boots
	cost = 1
/obj/Clothing/Capes
	cost = 1
/obj/Clothing/Gi
	cost = 1300
/obj/Clothing/Gloves
	cost = 1100
/obj/Clothing/Goggles
	cost = 2000
/obj/Clothing/Hats
	cost = 2000
/obj/Clothing/Headbands
	cost = 1800
/obj/Clothing/Jackets
	cost = 2000
/obj/Clothing/Ninja_Gi
	cost = 3000
/obj/Clothing/Pants
	cost = 1500
/obj/Clothing/Saiyan_Armor
/obj/Clothing/Scouter
	cost = 15000
/obj/Clothing/Underclothing
	cost = 1750
/obj/Clothing/Vests
	cost = 1800
/obj/Clothing/Wings
	cost = 6000
/obj/DisplayRaces/Android
	icon = 'Race_Android.dmi'
/obj/DisplayRaces/Bebi
	icon = 'Race_Bebi.dmi'
/obj/DisplayRaces/BioAndroid
	icon = 'Race_Bio.dmi'
/obj/DisplayRaces/Changling
	icon = 'Race_Changling.dmi'
/obj/DisplayRaces/Earthling
	icon = 'Race_Earthling.dmi'
/obj/DisplayRaces/Kai
	icon = 'Race_Kai.dmi'
/obj/DisplayRaces/Majin
	icon = 'Race_Majin.dmi'
/obj/DisplayRaces/Namek
	icon = 'Race_Namek.dmi'
/obj/DisplayRaces/Saiyan
	icon = 'Race_Siyan.dmi'
/obj/HUD/Meditate_Arrow
	icon = 'Hud.dmi'
	screen_loc = "CENTER"
/obj/HUD/Powerup_Arrow
	icon = 'Hud.dmi'
	screen_loc = "CENTER"
/obj/HUD/Rest_Arrow
	icon = 'Hud.dmi'
	screen_loc = "CENTER"
/obj/Hud/Catch
	icon = 'Hud.dmi'
	icon_state = "catch"
	layer = 1
	text_position = "15,12"
/obj/Hud/Catch2
	icon = 'Hud.dmi'
	icon_state = "catch"
	layer = 1
	text_position = "15,12"
/obj/Hud/Hammer
	icon = 'Hud.dmi'
	icon_state = "hammer"
	layer = 1
	text_position = "15,12"
/obj/Hud/Net
	icon = 'Hud.dmi'
	icon_state = "Net"
	layer = 1
	text_position = "15,12"
/obj/HudArena/counter
	icon = 'Arena.dmi'
	icon_state = "counter"
	layer = 100
/obj/HudArena/shield
	icon = 'Shield.png'
	layer = 99
/obj/Indicators/Levelup
	icon = 'LvLUp.dmi'
	icon_state = "lvlup"
	layer = 100
	pixel_y = 32
/obj/Items/Crystals
	icon = 'ObjsCrystals.dmi'
	usable = 1
	Amount = 1
/obj/Items/Dragonballs
	var/db_type = ""
	usable = 1
/obj/Items/Guild_Objects
/obj/MapFixes/StatueofSatan
	icon = 'Statue of Satan.dmi'
	layer = 5
	pixel_x = 16
/obj/NPC/Banker
	icon = 'NPCs_1.dmi'
	icon_state = "Shop"
/obj/NPC/Bubble_Gum
	icon = 'NPCs_1.dmi'
	icon_state = "Bubble Gum"
	density = 1
	var/tmp/is_wandering = 0
	var/tmp/home_loc
	speed = 4
/obj/NPC/Bubbles
	icon = 'NPCs_1.dmi'
	icon_state = "Bubbles"
	density = 1
	var/tmp/is_wandering = 0
	var/tmp/home_loc
	speed = 3
/obj/NPC/Casino_Shopkeeper
	icon = 'NPCs_1.dmi'
	icon_state = "Shop"
	var/list/ShopList = list()
/obj/NPC/Gregory_Speed
	icon = 'NPCs_1.dmi'
	icon_state = "Gregory Speed"
	density = 1
	var/tmp/is_wandering = 0
	var/tmp/home_loc
	speed = 5
/obj/Npcs/Bora
	icon_state = "Bora"
	PortretIcon = 'Bora.png'
	npctext = "If you fly to the top of this tower, you will find the guardians of this planet."
/obj/Npcs/Bulma
	icon_state = "Bulma"
	PortretIcon = 'Bulma.png'
/obj/Npcs/ChiChi
	icon_state = "Chichi"
	PortretIcon = 'ChiChi.png'
	npctext = "Becareful outside, there are alot of dangerous monsters about."
/obj/Npcs/Doctor
	icon_state = "Doctor"
	PortretIcon = 'Doctor.png'
	npctext = "Hello! I would like to remind you that when your power level drops to zero, you die. In doing so, you also lose your zennis unless they are stored in the bank! Try using a power-up to heal yourself if your power level is too low. Good luck!"
	interaction_range = 1
/obj/Npcs/Doctor_Gero
	icon_state = "Dr Gero"
	PortretIcon = 'DoctorGero.png'
	npctext = "To become a great warrior you need to train hard. Defeating opponents is a good way to increase your fighting experience. You can even learn new techniques and become stronger from doing this by using your technique sheet and character sheet located in the upper left corner of your screen. Open the bag where you can locate your tehniques, put them on hotkey grid or simply macro it!"
/obj/Npcs/Ghost_Usher
	name = "GhostUsher"
	icon_state = "Ghost Usher"
	PortretIcon = 'GhostUsher.png'
	npctext = "he great Fortune Teller Baba can help you find what you need."
/obj/Npcs/Gohan
	icon_state = "Gohan"
	PortretIcon = 'Gohan.png'
	npctext = "Remember to trust in your instincts. Using your senses is a good way to determine if you can win a fight."
/obj/Npcs/Goten
	icon_state = "Goten"
	PortretIcon = 'Goten.png'
	npctext = "My dad is the greatest! He never loses!"
/obj/Npcs/Gregory
	icon_state = "Gregory"
	PortretIcon = 'Gregory.png'
/obj/Npcs/Kami
	icon_state = "Kami"
	layer = 4
	PortretIcon = 'Kami.png'
	npctext = "Welcome to my lookout. From here I can watch over the Earth!"
/obj/Npcs/KingYamma
	name = "King Yamma"
	icon = 'yemma.dmi'
	npctext = " Please choose who you want to visit!"
	PortretIcon = 'KingYemma.png'
	interaction_range = 1
/obj/Npcs/King_Kai
	icon_state = "King Kai"
	PortretIcon = 'KingKai.png'
/obj/Npcs/Korin
	icon_state = "Korin"
	layer = 4
	PortretIcon = 'Korin.png'
	npctext = "Senzu Beans can be found by killing the enemies. They restore half of your powerlevel, ki and stamina, however they are really rare!"
/obj/Npcs/Master_Roshi
	icon_state = "Master Roshi"
	PortretIcon = 'MasterRoshi.png'
	npctext = "I'm too old to be fighting anymore. Now if only I could get some ladies!"
/obj/Npcs/Mr_Satan
	icon_state = "Hercule"
	PortretIcon = 'MrSatan.png'
	npctext = "To become a great warrior you need to train hard. Defeating opponents is a good way to increase your fighting experience. You can even learn new techniques and become stronger from doing this by using your technique sheet and character sheet located in the upper left corner of your screen. Open the bag where you can locate your tehniques, put them on hotkey grid or simply macro it!"
/obj/Npcs/Nurse
	icon_state = "Nurse"
	PortretIcon = 'Nurse.png'
	npctext = " Greetings ! Did you know that resting helps you regenerate stamina and ki power? Meditation, on the other hand, helps increase your max stamina and max ki!"
/obj/Npcs/Popo
	icon_state = "Popo"
	layer = 4
	PortretIcon = 'MrPopo.png'
	npctext = "Our guardian created dragonballs that are all around the world. Collect them and the dragon will make your wish come true!"
/obj/Npcs/Son_Goku
	icon_state = "Goku"
	PortretIcon = 'SonGoku.png'
	npctext = "To become a great warrior you need to train hard. Defeating opponents is a good way to increase your fighting experience. You can even learn new techniques and become stronger from doing this by using your technique sheet and character sheet located in the upper left corner of your screen. Simply macro it and you are good to go!"
/obj/Planets/Bebi
/obj/Planets/Earth
/obj/Planets/Frieza_79
/obj/Planets/Kaioshin
/obj/Planets/M2
/obj/Planets/Namek
/obj/Planets/Vegeta
/obj/Planets/Yardrat
/obj/QuestItem/Cooler_Quest
	name = "Cooler"
	icon = 'NPCs_1.dmi'
	icon_state = "Cooler"
	text_questReward_ = "Good job, Frieza will be pleased to hear this!"
	text_questonGoing_ = "Defeat those stupid monkeys' leader"
	text_questCompleted_ = "Good job, Frieza will be pleased to hear this!"
	text_ = "Those Saiyan monkeys need to pay even more! Infiltrate their base and defeat their leader Bardock!"
	QuestName = "LeaderAssasinationQuest"
	PortretIcon = 'Coolerp.png'
	questlvl = 34
	creationFunction = /proc/CreateLeaderAssasinationQuest
/obj/QuestItem/Dende
	icon = 'NPCs_1.dmi'
	icon_state = "Dende"
	text_questReward_ = "Thank you for the help, Guru will be pleased with your courage."
	text_questonGoing_ = "You still need to defeat more henchmen"
	text_questCompleted_ = "Thank you for the help, Guru will be pleased with your courage."
	text_ = "The evil tyrant known as Frieza has begun to occupy this planet. Please defeat 30 of his henchmen that have been terrorizing our village."
	QuestName = "FriezasHenchmenQuest"
	PortretIcon = 'Dende.png'
	questlvl = 45
	creationFunction = /proc/CreateFrizeaHenchmenQuest
/obj/QuestItem/Eskimo1
	name = "Eskimo Oliver"
	icon = 'NPCs_1.dmi'
	icon_state = "Eskimo 1"
	text_questReward_ = "Thank you for the help, everyone in the village is grateful."
	text_questonGoing_ = "Please defeat those Ice Elementals."
	text_questCompleted_ = "Thank you for the help, everyone in the village is grateful."
	text_ = "This area was once peaceful but something deep within the ice cave to the north has been attracting evil beings. Please help this village by defeating 35 Ice Elementals"
	QuestName = "ColdEvilQuest"
	PortretIcon = 'Eskimo1.png'
	questlvl = 82
	creationFunction = /proc/CreateColdEvilQuest
/obj/QuestItem/Eskimo2
	name = "Eskimo Leo"
	icon = 'NPCs_1.dmi'
	icon_state = "Eskimo 3"
	text_questReward_ = "Thank you for the help, everyone in the village is grateful."
	text_questonGoing_ = "Please defeat those Ice Demons."
	text_questCompleted_ = "Thank you for the help, everyone in the village is grateful."
	text_ = "It seems that the Ice Elementals are not the only problem. Deep within the cave lurks Ice Demons, please defeat 40 of them to help protect the village."
	QuestName = "IceTerrorQuest"
	PortretIcon = 'Eskimo2.png'
	questlvl = 83
	creationFunction = /proc/CreateIceTerrorQuest
/obj/QuestItem/Eskimo3
	name = "Eskimo Emma"
	icon = 'NPCs_1.dmi'
	icon_state = "Eskimo 2"
	text_questReward_ = "Thank you for the help, everyone in the village is grateful."
	text_questonGoing_ = "Please, defeat both the Frozen Elemental and the Frozen Demon for my village."
	text_questCompleted_ = "Thank you for the help, everyone in the village is grateful."
	text_ = "It seems that the source of the Ice Elementals and the Ice Demons within the cave are two evil beings known as the Frozen Overlords. Please defeat the Frozen Elemental and then the Frozen Demon so that my village can be at peace once again. Please defeat them in order!"
	QuestName = "FrozenOverlordsQuest"
	PortretIcon = 'Eskimo3.png'
	questlvl = 86
	creationFunction = /proc/CreateFrozenOverlordsQuest
/obj/QuestItem/Future_Teller_Baba
	name = "Furtune Teller Baba"
	icon = 'NPCs_1.dmi'
	icon_state = "Baba"
	text_questReward_ = "I see you have managed to defeat my fighters, very well I shall assist your spirit friend in returning to the otherworld."
	text_questonGoing_ = "You still need to defeat my fighters, come back when you are done."
	text_questCompleted_ = "Your spirit friend can now rest in peace."
	text_ = "So a spirit needs my assistance in going to the otherworld? I will help you but only if you are able to defeat my fighters to prove your worthiness. Defeat them in the order from left to right and then I will consider helping you."
	QuestName = "FutureTellerBabaQuest"
	PortretIcon = 'Baba.png'
	questlvl = 20
	creationFunction = /proc/CreateFutureTellerBabaQuest
/obj/QuestItem/Kaioshin
	icon = 'NPCs_1.dmi'
	icon_state = "Kaioshin"
	text_questReward_ = "Thank you for the help, planet Earth and the universe is safe."
	text_questonGoing_ = "You still need to defeat more majin followers."
	text_questCompleted_ = "Thank you for the help, planet Earth and the universe is safe"
	text_ = "The evil wizard Babidi has been trying to corrupt the innocents of Earth. He has managed to create other Majins and has also corrupted innocents. It is unfortunate but they must be put to a stop, defeat 40 and then return to me."
	QuestName = "MajinFollowersQuest"
	PortretIcon = 'Kaioshin.png'
	questlvl = 97
	creationFunction = /proc/CreateMajinFollowersQuest
/obj/QuestItem/King_Cold_Quest
	name = "King Cold"
	icon = 'NPCs_1.dmi'
	icon_state = "KingCold"
	text_questReward_ = "Mwahahahaha, those Saiyan monkeys never saw what was coming!"
	text_questonGoing_ = "Makes those Saiyans pay!"
	text_questCompleted_ = "Good job, Frieza will be pleased to hear this!"
	text_ = "Those stupid Saiyan monkeys have somehow managed to survive despite the efforts of sun lord Frieza. Destroy 30 Saiyans and bring me back their tails as proof. Show those monkeys who is boss!"
	QuestName = "SaiyanGenocideQuest"
	PortretIcon = 'KingKold.png'
	questlvl = 30
	creationFunction = /proc/CreateSaiyanGenocideQuest
/obj/QuestItem/Krillin
	icon = 'NPCs_1.dmi'
	icon_state = "Krillin"
	text_questReward_ = "Thanks again for the help."
	text_questonGoing_ = "You still need to defeat Emperor Pilaf."
	text_questCompleted_ = "Thanks again for the help."
	text_ = "The fiend who bothered Goku and myself when we were young has returned and has rebuilt his castle in the desert to the east of here. He is planning an evil scheme and needs to be stopped before it is too late. Be careful though, robotic guards protect his castle."
	QuestName = "PilafQuest"
	PortretIcon = 'Krillin.png'
	questlvl = 6
	creationFunction = /proc/CreatePilafQuest
/obj/QuestItem/Military
	icon = 'NPCs_1.dmi'
	icon_state = "Military"
	text_questReward_ = "Good job soldier, our planet is safe once again."
	text_questonGoing_ = "You still need to defeat the Cyborg Overlord."
	text_questCompleted_ = "Heck of a job, we showed them whose boss!"
	text_ = "Now that we know what they were planning and have put a stop to their device, we must take the offensive. The only way that we are going to stop any further plans that they may have is to take out their leader! Venture once more into their planet and find the Cyborg Overlord and defeat him."
	QuestName = "CyborgAssassination"
	PortretIcon = 'Military.png'
	questlvl = 195
	creationFunction = /proc/CreateMetalShardQuest
/obj/QuestItem/Miner
	icon = 'NPCs_1.dmi'
	icon_state = "Miner"
	text_questReward_ = "Thanks for the help, now I will be able to return to exploring the cave."
	text_questonGoing_ = "Defeat that mutated saibaman for me so that I can explore the cave again."
	text_questCompleted_ = "Thanks for defeating that mutated saibaman, I have been enjoying exploring the cave."
	text_ = "Recently I was exploring a cave when I was attacked by a saibaman that was unlike any I have seen before. The darned thing made me break some of my equipment and now the cave is overrun by saibaman and I can't explore it anymore. Please go and defeat this saibaman so that I can return to exploring the cave."
	QuestName = "MutatedSaibamenQuest"
	PortretIcon = 'Miner.png'
	questlvl = 4
	creationFunction = /proc/CreateMutatedSibamanQuest
/obj/QuestItem/Moori
	icon = 'NPCs_1.dmi'
	icon_state = "Moori"
	text_questReward_ = "Thank you for the help, the people of Namek are grateful for your courage."
	text_questonGoing_ = "You still need to defeat Frieza."
	text_questCompleted_ = "Thank you for the help, the people of Namek are grateful for your courage."
	text_ = "The evil tyrant known as Frieza has brought a depression upon this planet. His devastating power will shatter the foundations of our planet if he is not put to a stop. Please defeat Frieza and bring his wrath to an end."
	QuestName = "FriezaWrathQuest"
	PortretIcon = 'Moori.png'
	questlvl = 55
	creationFunction = /proc/CreateFriezaWrathQuest
/obj/QuestItem/Neil
	name = "Nail"
	icon = 'NPCs_1.dmi'
	icon_state = "Nail"
	text_questReward_ = "Thank you for the help, the people of Namek are grateful for your courage."
	text_questonGoing_ = "You still need to defeat members of the Ginyu Force."
	text_questCompleted_ = "Thank you for the help, the people of Namek are grateful for your courage."
	text_ = "The evil tyrant known as Frieza has summoned an evil force to this planet known as the Ginyu Force. This group has devastating power that will shatter the foundations of our planet. Please defeat the members of the Ginyu Force. You must defeat them starting with the weakest, I will update the next member you need to defeat as you progress."
	QuestName = "GinyuForceQuest"
	PortretIcon = 'Nail.png'
	questlvl = 50
	creationFunction = /proc/CreateGinyuForceQuest
/obj/QuestItem/Oolong
	icon = 'NPCs_1.dmi'
	icon_state = "Oolong"
	text_questReward_ = "Thank you for the help, hopefully all that you have done will put a stop to the Red Ribbon Army."
	text_questonGoing_ = "Defeat the Red Ribbon Army members and bring me back 20 badges."
	text_questCompleted_ = "Hopefully all that you have done will put a stop to the Red Ribbon Army from spreading any further."
	text_ = "An evil coalition known as the Red Ribbon Army has setup various bases to the north. I am worried that if something is not done they may try to take over this town. Lets send them a message by taking out some of their loyal followers; bring me back 20 of their medals as proof. This will be a treacherous task so I suggest taking out some of their newer members located on the island to the north west, however I do not recommend entering their buildings."
	QuestName = "RedRibbonBadgeQuest"
	PortretIcon = 'Oolong.png'
	questlvl = 15
	creationFunction = /proc/CreateRedRibbonBadgeQuest
/obj/QuestItem/Piccolo
	icon = 'NPCs_1.dmi'
	icon_state = "Piccolo"
	text_questReward_ = "Your assistance was much needed, thank you."
	text_questonGoing_ = "You still need to defeat Garlic Junior."
	text_questCompleted_ = "Thank you for the help, the Earth is safe once again."
	text_ = "The evil being known as Garlic Junior has managed to connect his prison known as the Dead Zone to our world. If this continues he will infect all of mankind. Enter into the Dead Zone through the portal and defeat Garlic Junior."
	QuestName = "DeadZoneInvasionQuest"
	PortretIcon = 'Piccolo.png'
	questlvl = 60
	creationFunction = /proc/CreateDeadZoneInvasionQuest
/obj/QuestItem/PoliceMan
	name = "Policeman"
	icon = 'White.dmi'
	text_questReward_ = "Thanks for the help, I'll be sure to find these critters a good home."
	text_questonGoing_ = "You still need to capture those rabbits for me."
	text_questCompleted_ = "Hey again, those rabbits are doing well in their new home all thanks to you!"
	text_ = "If you haven’t noticed, the area is overrun with rabbits. Instead of harming them, we need your help to capture 10 of them so we can relocate them to a safer habitat. However, be careful—some of the rabbits might turn aggressive during the capture. Stay alert!"
	QuestName = "PolicemanQuest"
	PortretIcon = 'Policeman.png'
	questlvl = 1
	creationFunction = /proc/CreatePolicemanQuest
/obj/QuestItem/Puar
	icon = 'NPCs_1.dmi'
	icon_state = "Puar"
	text_questReward_ = "Thank you for the help, hopefully all that you have done will put a stop to the Red Ribbon Army."
	text_questonGoing_ = "Defeat Commander Red in the main building on the island to the north west."
	text_questCompleted_ = "Thank you so much, the village is in great debt to your kindness."
	text_ = "I need you to put a stop to red ribbon recruitment once and for all by defeating Commander Red. He can be found in the main building on the island to the north west although I hear he is heavily guarded!"
	QuestName = "RedRibbonCommanderRedQuest"
	PortretIcon = 'Puar.png'
	questlvl = 17
	creationFunction = /proc/CreateRedRibbonCommanderRedQuest
/obj/QuestItem/ScientistBebi1
	name = "Scientist"
	icon = 'NPCs_1.dmi'
	icon_state = "Scientist 1"
	text_questReward_ = "Thanks for the help!"
	text_questonGoing_ = "You still need to collect more spores."
	text_questCompleted_ = "Thanks again for the help! Here is your reward"
	text_ = "A mysterious planet has recently appeared in the sky that resembles Earth. When we sent researchers to inspect it, they were attacked by people who seemed to be under some kind of control. One of our researchers returned and we found some strange spores on his gear but they were too little in number. Head to the planet collect 40 samples of spores from the people."
	QuestName = "MysteriousSpores"
	PortretIcon = 'Scientist.png'
	questlvl = 142
	creationFunction = /proc/CreateMysteriousSporesQuest
/obj/QuestItem/ScientistBebi2
	name = "Scientist"
	icon = 'NPCs_1.dmi'
	icon_state = "Scientist 2"
	text_questReward_ = "Thanks for the help!"
	text_questonGoing_ = "You still need to collect more food rations."
	text_questCompleted_ = "Thanks again for the help! Here is your reward"
	text_ = "My colleague and I were sent here to explore this planet, but the aggressive people on this planet stole our food rations. We won't be able to continue exploring if we have no food. Please get our food rations back, 50 were stolen from us."
	QuestName = "StolenFoodQuest"
	PortretIcon = 'Scientist.png'
	questlvl = 143
	creationFunction = /proc/CreateStolenFoodQuest
/obj/QuestItem/ScientistBebi3
	name = "Scientist"
	icon = 'NPCs_1.dmi'
	icon_state = "Scientist 3"
	text_questReward_ = "Thanks for the help!"
	text_questonGoing_ = "You still need to collect more scales."
	text_questCompleted_ = "Thanks again for the help! Here is your reward"
	text_ = "I was exploring this planet to document the creatures on it when Elite Saibamen attacked me. These Saibamen are stronger than any that I have ever seen before and have powerful armor. I cannot leave until I have a way to protect myself from them. Perhaps if you collect some of their scales so that I can construct armor for myself, I will be able to escape. Please hurry."
	QuestName = "ScaleArmorQuest"
	PortretIcon = 'Scientist.png'
	questlvl = 150
	creationFunction = /proc/CreateScaleArmorQuest
/obj/QuestItem/ScientistM2
	name = "Scientist"
	icon = 'NPCs_1.dmi'
	icon_state = "Scientist 1"
	text_questReward_ = "Thanks for the help, I will research the properties of power cores."
	text_questonGoing_ = "You still need to collect more power cores."
	text_questCompleted_ = "Thanks again for the help, I am still doing research on the properties of the power cores you brought me."
	text_ = "This planet was once all forest but it was recently taken over by a robotic nemesis known as General Rilldo. His robots have been draining our power and we will soon be unable to support our outpost. Collect 45 power cores from the robots that you find on this planet so we can restore our power."
	QuestName = "PowerCoreQuest"
	PortretIcon = 'Scientist.png'
	questlvl = 103
	creationFunction = /proc/CreatePowerCoreQuest
/obj/QuestItem/ScientistM22
	name = "Scientist"
	icon = 'NPCs_1.dmi'
	icon_state = "Scientist 2"
	text_questReward_ = "Thanks for the help, I will work on the Antenna now."
	text_questonGoing_ = "Have you managed to find the Antenna yet?"
	text_questCompleted_ = "Thanks again for the help, I am still doing research on the Antenna."
	text_ = "I was working on a signal that could possibly reprogram the robots however a team of them attacked the outpost and stole my antenna, which I need to transmit it. I am not sure which one stole it so it could take a while to find. Please try and locate it for me though there is no telling what robot may have it."
	QuestName = "LostDishQuest"
	PortretIcon = 'Scientist.png'
	questlvl = 108
	creationFunction = /proc/CreateLostDishQuest
/obj/QuestItem/ScientistM23
	name = "Scientist"
	icon = 'NPCs_1.dmi'
	icon_state = "Scientist 3"
	text_questReward_ = "Thanks for the help!."
	text_questonGoing_ = "You still need to collect more metal scraps."
	text_questCompleted_ = "Thanks again for the help!"
	text_ = "While experimenting on Metal Saibamen in my lab to help program them to defeat the robots on this planet a disaster occurred. The metal in the planet bonded with them causing them to mutate into Cybernetic Saibamen. Their power has multiplied drastically and now they pose a threat. I need to harness this power so I can use it against the robots, collect 40 metal scraps from them for me."
	QuestName = "CyberneticSaibamenQuest"
	PortretIcon = 'Scientist.png'
	questlvl = 115
	creationFunction = /proc/CreateCyberneticSaibamenQuest
/obj/QuestItem/ScientistM24
	name = "Scientist"
	icon = 'NPCs_1.dmi'
	icon_state = "Scientist 4"
	text_questReward_ = "Thanks for the help!"
	text_questonGoing_ = "You still need to collect more factory parts."
	text_questCompleted_ = "Thanks again for the help!"
	text_ = "If you can't tell, this outpost is in need of repairs to help fortify our defenses against the robots. The factory robots carry lots of scrap pieces with them. If you could somehow manage to collect 50 factory parts for me, that should cover the materials needed to make the repairs."
	QuestName = "FactoryRepairQuest"
	PortretIcon = 'Scientist.png'
	questlvl = 121
	creationFunction = /proc/CreateFactoryRepairQuest
/obj/QuestItem/ScientistM25
	name = "Scientist"
	icon = 'NPCs_1.dmi'
	icon_state = "Scientist 5"
	text_questReward_ = "Thanks for the help!"
	text_questonGoing_ = "You still need to collect more plants."
	text_questCompleted_ = "Thanks again for the help!"
	text_ = "This planet was once coated in dense jungle, now there is little that remains. There was once a special plant that could be used as an energy source. The robots have since harvested it for its power. Could you try to locate 45 samples of this plants from the robots for me so I can try to regrow it."
	QuestName = "FlowerOfHopeQuest"
	PortretIcon = 'Scientist.png'
	questlvl = 127
	creationFunction = /proc/CreateFlowerOfHopeQuest
/obj/QuestItem/ScientistM26
	name = "Scientist"
	icon = 'NPCs_1.dmi'
	icon_state = "Scientist 2"
	text_questReward_ = "Thanks for the help! My friend is saved thanks to you."
	text_questonGoing_ = "Have you managed to find the Metalisizer Ray yet?"
	text_questCompleted_ = "Thanks again for the help!"
	text_ = "The evil General Rilldo has created a ray that turns organic matter into metal. My friend here was unfortunately caught in the path and now is stuck in this form. If you find the ray in the factory I could possibly reverse the polarity and return him to normal."
	QuestName = "MetalFriendQuest"
	PortretIcon = 'Scientist.png'
	questlvl = 133
	creationFunction = /proc/CreateMetalFriendQuest
/obj/QuestItem/ScientistM27
	name = "Scientist"
	icon = 'NPCs_1.dmi'
	icon_state = "Scientist 3"
	text_questReward_ = "Thanks for the help! You saved this planet."
	text_questonGoing_ = "You still need to defeat General Rilldo."
	text_questCompleted_ = "Thanks again for the help!"
	text_ = "The evil metallic ruler of this planet, General Rilldo, needs to be put to a stop. You can find him deep within the Factory where they produce the robots that have ravaged this planet. Please defeat him and then return to me."
	QuestName = "MetalicRulerQuest"
	PortretIcon = 'Scientist.png'
	questlvl = 140
	creationFunction = /proc/CreateMetalicRulerQuest
/obj/QuestItem/ScientistMiner
	name = "Scientist"
	icon = 'NPCs_1.dmi'
	icon_state = "Scientist 1"
	text_questReward_ = "Thanks for the help!"
	text_questonGoing_ = "You still need to collect more volcanic ember."
	text_questCompleted_ = "Thanks again for the help! Here is your reward"
	text_ = "While my mining team was digging inside this Volcano we seem to have unleashed some kind of evil power. Now the volcano is filled with volcanic monsters that have put our mining to a halt. These monsters seem to be powered by the volcano itself, and if we could collect it maybe we could harness it as well. Collect 65 volcanic embers off of the monsters for me."
	QuestName = "VolcanicEmberQuest"
	PortretIcon = 'Scientist.png'
	questlvl = 156
	creationFunction = /proc/CreateVolcanicEmberQuest
/obj/QuestItem/ScientistMiner2
	name = "Scientist"
	icon = 'NPCs_1.dmi'
	icon_state = "Scientist 1"
	text_questReward_ = "Thanks for the help!"
	text_questonGoing_ = "You still need to collect more demonic cores."
	text_questCompleted_ = "Thanks again for the help! Here is your reward"
	text_ = "It seems even more powerful creatures have released into the volcano. These new demonic creatures are very powerful and are covered with flames. Please defeat them and collect 70 of their demonic cores for me so that I may study them."
	QuestName = "DemonicCoreQuest"
	PortretIcon = 'Scientist.png'
	questlvl = 168
	creationFunction = /proc/CreateDemonicCoreQuest
/obj/QuestItem/ScientistOnyx
	name = "Scientist"
	icon = 'NPCs_1.dmi'
	icon_state = "Scientist 2"
	text_questReward_ = "Thanks for the help!"
	text_questonGoing_ = "Have you managed to locate any data yet?"
	text_questCompleted_ = "This data is very interesting, it seems to be plans for a device and other information. I will construct this device for you now. Our specialist will start working on decrypting the other information, speak to him when he finishes."
	text_ = "This cybernetic planet that we discovered, also known as Onyx, has technology far beyond what we have ever seen. We need you to use the teleporter and travel to the planet for us. We tried to travel ourselves but the beings on the planet seem to be hostile. Try to find any possible data about them that you can and bring it back, perhaps from a computer or some other device. Here are the authorization codes that you will need to use the teleporter."
	QuestName = "CyberneticFear"
	PortretIcon = 'Scientist.png'
	questlvl = 174
	creationFunction = /proc/CreateMetalShardQuest
/obj/QuestItem/ScientistOnyx2
	name = "Scientist"
	icon = 'NPCs_1.dmi'
	icon_state = "Scientist 1"
	text_questReward_ = "Thanks for the help!"
	text_questonGoing_ = "You still need to collect more microchips."
	text_questCompleted_ = "Thanks again for the help! Here is your reward"
	text_ = "Here is the device, it seems that it is capable of being upgraded with microchips, which those cyborgs should be carrying. The next upgrade will take 25 microchips, bring them to me when you finish collecting them."
	QuestName = "MicrochipDevice"
	PortretIcon = 'Scientist.png'
	questlvl = 178
	creationFunction = /proc/CreateMetalShardQuest
/obj/QuestItem/ScientistOnyx3
	name = "Scientist"
	icon = 'NPCs_1.dmi'
	icon_state = "Scientist 3"
	text_questReward_ = "Thank goodness, we have managed to stop the invasion."
	text_questonGoing_ = "Hurry up and find those Ion Rods before it is too late!"
	text_questCompleted_ = "Thank goodness, we have managed to stop the invasion."
	text_ = "This is horrible! We must act quickly! It seems that the information that you downloaded for us was actually plans for an invasion on Earth. They seem to have somehow gained access to our plans for the teleportation device and are now building their own for a massive invasion. In order for them to do so they will need to use Ion Rods to power the teleporter. You must collect 50 of their ion rods to stop them before it is too late. There is no telling which cyborgs may be carrying the Ion Rods so hurry!"
	QuestName = "OnyxInvasion"
	PortretIcon = 'Scientist.png'
	questlvl = 185
	creationFunction = /proc/CreateMetalShardQuest
/obj/QuestItem/Scientist_1
	name = "Scientist"
	icon = 'NPCs_1.dmi'
	icon_state = "Scientist 1"
	text_questReward_ = "Thanks for the help, I will research the properties of these shards."
	text_questonGoing_ = "You still need to collect metal shards for me."
	text_questCompleted_ = "Thanks again for the help, I am still doing research on the properties of the metal shards you brought me."
	text_ = "The Saiyans that live on this planet have developed a new type of Saibaman using the natural metals of this planet. These Metal Saibamen are said to be far more powerful than regular saibamen due to special traits found in the metal used for their armor. Collect 22 metal shards from the Metal Saibamen, although I've been told the metal is difficult to break."
	QuestName = "MetalShardQuest"
	PortretIcon = 'Scientist.png'
	questlvl = 25
	creationFunction = /proc/CreateMetalShardQuest
/obj/QuestItem/Scientist_2
	name = "Scientist"
	icon = 'NPCs_1.dmi'
	icon_state = "Scientist 2"
	text_questReward_ = "Thanks for the help, I will research the properties of these ears."
	text_questonGoing_ = "You still need to collect more ears."
	text_questCompleted_ = "Thanks again for the help, I am still doing research on the properties of the ears you brought me."
	text_ = "This planet was once occupied by ancient creatures of great power. It seems that they now live beneath the surface. Collect 25 of their ears so that I may study them."
	QuestName = "AncientBeastQuest"
	PortretIcon = 'Scientist.png'
	questlvl = 28
	creationFunction = /proc/CreateAncientBeastQuest
/obj/QuestItem/Snow
	icon = 'NPCs_1.dmi'
	icon_state = "Snow"
	text_questReward_ = "Thanks for the help, this necklace will be so pretty."
	text_questonGoing_ = "Find those ice crystals for me so I can make a necklace."
	text_questCompleted_ = "My necklace is so pretty, thank you again."
	text_ = "There are beautiful ice crystals that grow around this area, but it seems the Snow Saibamen have been using them as weapons and so you can't find them on the ground any more. Collect 22 ice crystals for me so I can make a pretty necklace."
	QuestName = "SnowQuest"
	PortretIcon = 'Snow.png'
	questlvl = 8
	creationFunction = /proc/CreateSnowQuest
/obj/QuestItem/Space_Man
	icon = 'NPCs_1.dmi'
	icon_state = "Space Man"
	text_questReward_ = "Thanks for the help, I will see to it that these shards are destroyed."
	text_questonGoing_ = "You still need to collect power shards for me."
	text_questCompleted_ = "Thank you for the help, this evil power will never tempt any of their fellow Nameks again.!"
	text_ = "A rogue group of Nameks have betrayed their people and have been using ancient crystals of power that form within the Namek Temple to the north west. These nameks have become corrupt with power and no longer can be trusted. We must destroy the power shards that they carry in order to release them from this evil hold. Collect 30 of these power shards and bring them to me."
	QuestName = "PowerShardsQuest"
	PortretIcon = 'SpaceMan.png'
	questlvl = 39
	creationFunction = /proc/CreatePowerShardsQuest
/obj/QuestItem/Space_Man2_Frieza
	name = "Space Man Joe"
	icon = 'NPCs_1.dmi'
	icon_state = "Space Man"
	text_questReward_ = "This should put a stop to those tyrants! Thank you."
	text_questonGoing_ = "You still need to defeat more Changlings."
	text_questCompleted_ = "Thank you for the help, this will likely prevent possible invasion."
	text_ = "The Changlings are a fierce race that have always sought to conquer others. They will likely use their forces to conquer other planets. You must put a stop to them, please defeat 35 Changlings."
	QuestName = "SpaceFearQuest"
	PortretIcon = 'SpaceMan.png'
	questlvl = 69
	creationFunction = /proc/CreateSpaceFearQuest
/obj/QuestItem/Space_Man3_Frieza
	name = "Space Man Jack"
	icon = 'NPCs_1.dmi'
	icon_state = "Space Man"
	text_questReward_ = "This should put a stop to those tyrants! Thank you."
	text_questonGoing_ = "You still need to defeat Cooler."
	text_questCompleted_ = "Thank you for the help, this will likely prevent possible invasion."
	text_ = "The evil tyrant known as Cooler rules over this planet while Frieza is conquering Namek. His devastating power will shatter the foundations of the universe if he is not put to a stop. Please defeat Cooler and bring his wrath to an end."
	QuestName = "TyrantCooler"
	PortretIcon = 'SpaceMan.png'
	questlvl = 70
	creationFunction = /proc/CreateTyrantCoolerQuest
/obj/QuestItem/Space_Man_Frieza
	name = "Space Man Mark"
	icon = 'NPCs_1.dmi'
	icon_state = "Space Man"
	text_questReward_ = "This should put a stop to those Changling tyrants! Thank you."
	text_questonGoing_ = "You still need to defeat more recruits."
	text_questCompleted_ = "Thank you for the help, this will likely prevent possible invasion."
	text_ = "The Changlings on this planet have been training new recruits for their elite force known as the Ginyu Force. They will likely use these recruits to conquer other planets. You must put a stop to them, please defeat 35 Ginyu Force Recruits."
	QuestName = "GinyuRecruitsQuest"
	PortretIcon = 'SpaceMan.png'
	questlvl = 65
	creationFunction = /proc/CreateGinyuRecruitsQuest
/obj/QuestItem/Tien
	icon = 'NPCs_1.dmi'
	icon_state = "Tien"
	text_questReward_ = "Thank you for the help, Earth is saved from that monster Cell."
	text_questonGoing_ = "You still need to defeat Cell!"
	text_questCompleted_ = "Thank you for the help, Earth is saved from those monsters."
	text_ = "Cell  have been created recently by Dr.Gero and is posing a huge threat to Planet earth. May you assist me and defeat cell in a quick time frame and end his wrath on earth so that less people will be placed in a harm. You will be rewarded for your end result."
	QuestName = "BiologicalWeaponQuest"
	PortretIcon = 'Tien.png'
	questlvl = 76
	creationFunction = /proc/CreateBiologicalWeaponQuest
/obj/QuestItem/Trunks
	icon = 'NPCs_1.dmi'
	icon_state = "Trunks"
	text_questReward_ = "Thank you for the help, Earth is saved from those monsters."
	text_questonGoing_ = "You still need to defeat those androids!"
	text_questCompleted_ = "Thank you for the help, Earth is saved from those monsters."
	text_ = "Evil Scientist, Dr. Gero has arrived to Earth with his ultimate lab in constructing indestructible Android that would help him conquer the world. He soon constructed Android 16,17,18 and 19. He is now setting up a big plan to destroy Earth, as they set off for Earth. Please Destroy Android 16,17,18 and 19 to prevent this disaster from happening. You need to destroy them in order!"
	QuestName = "FearFromTheFutureQuest"
	PortretIcon = 'Trunks.png'
	questlvl = 72
	creationFunction = /proc/CreateFearFromTheFutureQuest
/obj/QuestItem/Vegeta
	icon = 'NPCs_1.dmi'
	icon_state = "Vegeta"
	text_questReward_ = "Thank you, that wizzard was annoying."
	text_questonGoing_ = "You still need to defeat Babidi"
	text_questCompleted_ = "Thank you, that wizzard was annoying."
	text_ = "Babidi has caused so much disaster and tragedy since it have arrived here on Earth. The longer he is on this Earth, the more harm and disaster us Earthlings will be facing. Survival is also hard. Please destroy Babidi and his wrath immediately."
	QuestName = "GreatWizzardQuest"
	PortretIcon = 'Vegeta.png'
	questlvl = 93
	creationFunction = /proc/CreateGreatWizzardQuest
/obj/QuestItem/Village_Chief
	icon = 'NPCs_1.dmi'
	icon_state = "Village Chief"
	text_questReward_ = "Thank you for the help, hopefully my village will be able to live in harmony now."
	text_questonGoing_ = "Defeat General White, you can find him in the tower to the north east at the very top."
	text_questCompleted_ = "Thank you so much, the village is in great debt to your kindness."
	text_ = "I am guessing you have heard of the Red Ribbon Army. Lately they have formed an outpost on this island located to the north east. The leader of the Red Ribbon Army, General White, can be found at the very top level of their main base known as Muscle Tower. Lately some of the Red Ribbon members have been coming to our village and harassing our people, please you must help us defeat General White and put an end to his tyranny."
	QuestName = "MuscleTowerQuest"
	PortretIcon = 'VillageChief.png'
	questlvl = 14
	creationFunction = /proc/CreateMuscleTowerQuest
/obj/QuestItem/Yamcha
	icon = 'NPCs_1.dmi'
	icon_state = "Yamcha"
	text_questReward_ = "Thanks for the help, I hope this will stop them from spreading into town."
	text_questonGoing_ = "You still need to defeat Saibamen for me."
	text_questCompleted_ = "Thanks again for the help, it seems it has stopped the Saibamen from spreading into town."
	text_ = "There are reports of a group of Saibamen hanging around the outskirts of town and I am worried that they may overrun the town soon if we don't take some form of precaution. Please help me keep the town safe by taking action now and collecting 15 of their claws."
	QuestName = "SaibamenQuest"
	PortretIcon = 'Yamcha.png'
	questlvl = 3
	creationFunction = /proc/CreateSibamanQuest
/obj/SpaceShips/BebiLunchPad
/obj/SpaceShips/EarthLunchPad
/obj/SpaceShips/Frieza_79LunchPad
/obj/SpaceShips/KaioshinLunchPad
/obj/SpaceShips/M2LunchPad
/obj/SpaceShips/NamekLunchPad
/obj/SpaceShips/VegetaLunchPad
/obj/SpaceShips/YardratLunchPad
/obj/Technique/BeamCannon
	name = "Beam Cannon"
	icon = 'kitechtree.dmi'
	icon_state = "3"
	cost = 2
	attackSpeed = 5
	cooldown = 5
	learncost = "3"
	updateTxT = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Learn Beam Cannon<br>• <u>LvL 2</u>: Increase damage<br>• <u>LvL 3</u>: Increase damage<br>• <u>LvL 4</u>: Increase damage<br>• <u>LvL 5</u>: Increase damage"
/obj/Technique/BigBang
	name = "Big Bang"
	icon = 'kitechtree.dmi'
	icon_state = "7"
	cost = 40
	attackSpeed = 5
	Length = 8
	cooldown = 12
	learncost = "2"
	updateTxT = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Learn Big Bang<br>• <u>LvL 2</u>: Increase damage<br>• <u>LvL 3</u>: Increase damage<br>• <u>LvL 4</u>: Increase damage<br>• <u>LvL 5</u>: Increase damage"
/obj/Technique/BodyReturn
	name = "Body Return"
	icon = 'TechList.dmi'
	icon_state = "Body Return"
	cost = 0
	cooldown = 5
/obj/Technique/BodySwap
	name = "Body Swap"
	icon = 'TechList.dmi'
	icon_state = "Body Swap"
	cost = 0
	cooldown = 5
/obj/Technique/BusterCannon
	name = "Buster Cannon"
	icon = 'kitechtree.dmi'
	icon_state = "9"
	cost = 35
	attackSpeed = 4
	cooldown = 5
	learncost = "2"
	updateTxT = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Learn Buster Cannon<br>• <u>LvL 2</u>: Increase damage <br>• <u>LvL 3</u>: Increase damage<br>• <u>LvL 4</u>: Increase damage<br>• <u>LvL 5</u>: Increase damage"
/obj/Technique/ConfuseWave
	name = "Confuse Wave"
	icon = 'deftechtree.dmi'
	icon_state = "11"
	cost = 1
	cooldown = 55
	learncost = "2"
	updateTxT = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Learn Confuse Wave<br>• <u>LvL 2</u>: Increase damage<br>• <u>LvL 3</u>: Increase damage<br>• <u>LvL 4</u>: Increase damage<br>• <u>LvL 5</u>: Increase damage"
/obj/Technique/CrusherBall
	name = "Crusher Ball"
	icon = 'kitechtree.dmi'
	icon_state = "11"
	cost = 25
	attackSpeed = 4
	cooldown = 10
	Length = 4
	learncost = "2"
	updateTxT = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Learn Crusher Ball<br>• <u>LvL 2</u>: Increase damage<br>• <u>LvL 3</u>: Increase damage<br>• <u>LvL 4</u>: Increase damage<br>• <u>LvL 5</u>: Increase damage"
/obj/Technique/Dash
	icon = 'meleetechtree.dmi'
	icon_state = "14"
	cost = 0
	cooldown = 6
	learncost = "1"
	updateTxT = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Learn Dash<br>• <u>LvL 2</u>: Decrease cooldown<br>• <u>LvL 3</u>: Decrease cooldown<br>• <u>LvL 4</u>: Decrease cooldown<br>• <u>LvL 5</u>: Decrease cooldown"
/obj/Technique/DazingStrike
	name = "Dazing Strike"
	icon = 'meleetechtree.dmi'
	icon_state = "10"
	cost = 0
	passive = 1
	learncost = "2"
	updateTxT = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Increase daze chance to 8%<br>• <u>LvL 2</u>: Increase daze chance to 10%<br>• <u>LvL 3</u>: Increase daze chance to 12%<br>• <u>LvL 4</u>: Increase daze chance to 14%<br>• <u>LvL 5</u>: Increase daze chance to 16%"
/obj/Technique/Deflect
	icon = 'deftechtree.dmi'
	icon_state = "5"
	cost = 1
	passive = 1
	cooldown = 2
	learncost = "3"
	updateTxT = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Increase Deflect to 2%<br>• <u>LvL 2</u>: Increase Deflect to 5%<br>• <u>LvL 3</u>: Increase Deflect to 7%<br>• <u>LvL 4</u>: Increase Deflect to 9%<br>• <u>LvL 5</u>: Increase Deflect to 11%"
/obj/Technique/DragonFist
	name = "Dragon Fist"
	icon = 'meleetechtree.dmi'
	icon_state = "7"
	cost = 0
	attackSpeed = 3
	cooldown = 25
	learncost = "2"
	updateTxT = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Learn Dragon Fist<br>• <u>LvL 2</u>: Increase damage<br>• <u>LvL 3</u>: Increase damage<br>• <u>LvL 4</u>: Increase damage<br>• <u>LvL 5</u>: Increase damage"
/obj/Technique/DynamitePunch
	name = "Dynamite Punch"
	icon = 'meleetechtree.dmi'
	icon_state = "2"
	cost = 80
	attackSpeed = 3
	Length = 8
	cooldown = 35
	learncost = "3"
	updateTxT = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Learn Dynamite Punch<br>• <u>LvL 2</u>: Increase damage<br>• <u>LvL 3</u>: Increase damage<br>• <u>LvL 4</u>: Increase damage<br>• <u>LvL 5</u>: Increase damage"
/obj/Technique/Endurance
	icon = 'deftechtree.dmi'
	icon_state = "10"
	cost = 1
	passive = 1
	cooldown = 2
	learncost = "2"
	updateTxT = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Increase Confuse Wave damage<br>• <u>LvL 2</u>: Increase Confuse Wave damage<br>• <u>LvL 3</u>: Increase Confuse Wave damage<br>• <u>LvL 4</u>: Increase Confuse Wave damage<br>• <u>LvL 5</u>: Increase Confuse Wave damage"
/obj/Technique/EnergyBall
	name = "Energy Ball"
	icon = 'deftechtree.dmi'
	icon_state = "1"
	cost = 1
	cooldown = 15
	Length = 48
	learncost = "3"
	updateTxT = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Learn Energy Ball<br>• <u>LvL 2</u>: Increase duration<br>• <u>LvL 3</u>: Increase duration<br>• <u>LvL 4</u>: Increase duration<br>• <u>LvL 5</u>: Increase duration"
/obj/Technique/EnergyBarrier
	name = "Energy Barrier"
	icon = 'deftechtree.dmi'
	icon_state = "9"
	cost = 1
	cooldown = 2
	learncost = "2"
	updateTxT = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Learn Energy Barrier<br>• <u>LvL 2</u>: Increase duration<br>• <u>LvL 3</u>: Increase duration<br>• <u>LvL 4</u>: Increase duration<br>• <u>LvL 5</u>: Increase duration"
/obj/Technique/EnergyDan
	name = "Energy Dan"
	icon = 'kitechtree.dmi'
	icon_state = "14"
	cost = 10
	Length = 3
	attackSpeed = 4
	cooldown = 3
	learncost = "1"
	updateTxT = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Learn Energy Dan<br>• <u>LvL 2</u>: Increase damage <br>• <u>LvL 3</u>: Increase damage<br>• <u>LvL 4</u>: Increase damage<br>• <u>LvL 5</u>: Increase damage"
/obj/Technique/EnergyRings
	icon = 'deftechtree.dmi'
	icon_state = "7"
	cost = 1
	cooldown = 17
	Length = 48
	learncost = "2"
	updateTxT = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Learn Energy Rings<br>• <u>LvL 2</u>: Increase duration<br>• <u>LvL 3</u>: Increase duration<br>• <u>LvL 4</u>: Increase duration<br>• <u>LvL 5</u>: Increase duration"
/obj/Technique/EnergyShield
	name = "Energy Shield"
	icon = 'deftechtree.dmi'
	icon_state = "3"
	cost = 1
	cooldown = 2
	learncost = "3"
	updateTxT = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Learn Energy Shield<br>• <u>LvL 2</u>: Increase duration<br>• <u>LvL 3</u>: Increase duration<br>• <u>LvL 4</u>: Increase duration<br>• <u>LvL 5</u>: Increase duration"
/obj/Technique/Evasion
	icon = 'deftechtree.dmi'
	icon_state = "12"
	cost = 1
	passive = 1
	cooldown = 2
	learncost = "1"
	updateTxT = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Decrease Confuse Wave cd<br>• <u>LvL 2</u>: Decrease Confuse Wave cd<br>• <u>LvL 3</u>: Decrease Confuse Wave cd<br>• <u>LvL 4</u>: Decrease Confuse Wave cd<br>• <u>LvL 5</u>: Decrease Confuse Wave cd"
/obj/Technique/Fly
	icon = 'TechList.dmi'
	icon_state = "Fly"
	cost = 0
	cooldown = 10
/obj/Technique/FocusStrike
	name = "Focus Strike"
	icon = 'meleetechtree.dmi'
	icon_state = "6"
	cost = 1
	passive = 1
	learncost = "3"
	updateTxT = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Increase length for Ki Punch<br>• <u>LvL 2</u>: Increase length for Ki Punch<br>• <u>LvL 3</u>: Increase length for Ki Punch<br>• <u>LvL 4</u>: Decrease cd for Ki Punch<br>• <u>LvL 5</u>: Decrease cd for Ki Punch"
/obj/Technique/FocusedPunch
	name = "Focused Punch"
	icon = 'meleetechtree.dmi'
	icon_state = "17"
	cooldown = 5
	cost = 20
	attackSpeed = 3
	learncost = "1"
	updateTxT = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Learn Focused Punch<br>• <u>LvL 2</u>: Increase damage<br>• <u>LvL 3</u>: Increase damage<br>• <u>LvL 4</u>: Increase damage<br>• <u>LvL 5</u>: Increase damage"
/obj/Technique/Fortitude
	icon = 'deftechtree.dmi'
	icon_state = "6"
	cost = 1
	passive = 1
	cooldown = 2
	learncost = "3"
	updateTxT = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Decrease Energy Barrier cd<br>• <u>LvL 2</u>: Decrease Energy Barrier cd<br>• <u>LvL 3</u>: Decrease Energy Barrier cd<br>• <u>LvL 4</u>: Decrease Energy Barrier cd<br>• <u>LvL 5</u>: Decrease Energy Barrier cd"
/obj/Technique/GoldenDragonFist
	name = "Golden Dragon Fist"
	icon = 'meleetechtree.dmi'
	icon_state = "1"
	cost = 150
	attackSpeed = 3
	cooldown = 16
	learncost = "3"
	updateTxT = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Learn Golden Dragon Fist<br>• <u>LvL 2</u>: Increase damage<br>• <u>LvL 3</u>: Increase damage<br>• <u>LvL 4</u>: Increase damage<br>• <u>LvL 5</u>: Increase damage"
/obj/Technique/HanaGaeshi
	name = "Hana Gaeshi"
	icon = 'deftechtree.dmi'
	icon_state = "2"
	cost = 1
	cooldown = 2
	learncost = "3"
	updateTxT = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Learn Hana Gaeshi<br>• <u>LvL 2</u>: Increase duration<br>• <u>LvL 3</u>: Increase duration<br>• <u>LvL 4</u>: Increase duration<br>• <u>LvL 5</u>: Increase duration"
/obj/Technique/Illusion
	icon = 'deftechtree.dmi'
	icon_state = "8"
	cost = 1
	cooldown = 2
	learncost = "2"
	updateTxT = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Learn Illusion<br>• <u>LvL 2</u>: Add +1 Illusion<br>• <u>LvL 3</u>: Add +1 Illusion<br>• <u>LvL 4</u>: Add +1 Illusion<br>• <u>LvL 5</u>: Add +1 Illusion"
/obj/Technique/InstantTransmission
	name = "Instant Transmission"
	icon = 'TechList.dmi'
	icon_state = "Instant Transmission"
	cost = 0
	attackSpeed = 25
/obj/Technique/Kaioken
	icon = 'TechList.dmi'
	icon_state = "Kaioken"
	cost = 0
	cooldown = 45
/obj/Technique/Kamehameha
	icon = 'kitechtree.dmi'
	icon_state = "8"
	cost = 30
	attackSpeed = 5
	cooldown = 10
	learncost = "2"
	updateTxT = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Learn Kamehameha<br>• <u>LvL 2</u>: Increase damage<br>• <u>LvL 3</u>: Increase damage<br>• <u>LvL 4</u>: Increase damage<br>• <u>LvL 5</u>: Increase damage"
/obj/Technique/KiBlast
	name = "Ki Blast"
	icon = 'kitechtree.dmi'
	icon_state = "17"
	cost = 8
	attackSpeed = 4
	Length = 4
	cooldown = 2
	learncost = "1"
	updateTxT = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Learn Ki Blast<br>• <u>LvL 2</u>: Increase damage<br>• <u>LvL 3</u>: Increase damage<br>• <u>LvL 4</u>: Increase damage<br>• <u>LvL 5</u>: Increase damage"
/obj/Technique/KiCapacity
	name = "Ki Capacity"
	icon = 'kitechtree.dmi'
	icon_state = "12"
	cost = 2
	passive = 1
	learncost = "2"
	updateTxT = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Increase max ki by 50<br>• <u>LvL 2</u>: Increase max ki by 100<br>• <u>LvL 3</u>: Increase max ki by 150<br>• <u>LvL 4</u>: Increase max ki by 200<br>• <u>LvL 5</u>: Increase max ki by 250"
/obj/Technique/KiFire
	name = "Ki Fire"
	icon = 'kitechtree.dmi'
	icon_state = "13"
	cost = 2
	passive = 1
	learncost = "1"
	updateTxT = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Increase length for Ki Blast<br>• <u>LvL 2</u>: Increase length for Ki Blast<br>• <u>LvL 3</u>: Increase length for Energy Dan<br>• <u>LvL 4</u>: Increase length for Energy Dan<br>• <u>LvL 5</u>: Increase length for Energy Dan"
/obj/Technique/KiFocus
	name = "Ki Focus"
	icon = 'kitechtree.dmi'
	icon_state = "6"
	cost = 2
	passive = 1
	learncost = "3"
	updateTxT = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Decrease cd for Buster Cannon<br>• <u>LvL 2</u>: Decrease cd for Buster Cannon<br>• <u>LvL 3</u>: Decrease cd for Buster Cannon<br>• <u>LvL 4</u>: Decrease cd for Buster Cannon<br>• <u>LvL 5</u>: Decrease cd for Buster Cannon"
/obj/Technique/KiForce
	name = "Ki Force"
	icon = 'kitechtree.dmi'
	icon_state = "4"
	cost = 2
	passive = 1
	learncost = "3"
	updateTxT = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Decrease cd for Big Bang<br>• <u>LvL 2</u>: Decrease cd for Big Bang<br>• <u>LvL 3</u>: Decrease cd for Big Bang<br>• <u>LvL 4</u>: Decrease cd for Big Bang<br>• <u>LvL 5</u>: Decrease cd for Big Bang"
/obj/Technique/KiManipulation
	name = "Ki Manipulation"
	icon = 'kitechtree.dmi'
	icon_state = "15"
	cost = 2
	passive = 1
	learncost = "1"
	updateTxT = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Decrease cd for Ki Blast<br>• <u>LvL 2</u>: Decrease cd for Ki Blast<br>• <u>LvL 3</u>: Decrease cd for Energy Dan<br>• <u>LvL 4</u>: Decrease cd for Energy Dan<br>• <u>LvL 5</u>: Decrease cd for Energy Dan"
/obj/Technique/KiPunch
	name = "Ki Punch"
	icon = 'meleetechtree.dmi'
	icon_state = "9"
	cost = 45
	attackSpeed = 3
	cooldown = 12
	learncost = "2"
	updateTxT = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Learn Ki Punch<br>• <u>LvL 2</u>: Increase damage<br>• <u>LvL 3</u>: Increase damage<br>• <u>LvL 4</u>: Increase damage<br>• <u>LvL 5</u>: Increase damage"
/obj/Technique/KiStrike
	name = "Ki Strike"
	icon = 'kitechtree.dmi'
	icon_state = "10"
	cost = 2
	passive = 1
	learncost = "2"
	updateTxT = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Decrease cd for Crusher Ball<br>• <u>LvL 2</u>: Decrease cd for Crusher Ball<br>• <u>LvL 3</u>: Decrease cd for Crusher Ball<br>• <u>LvL 4</u>: Increase length for Crusher Ball<br>• <u>LvL 5</u>: Increase length for Crusher Ball"
/obj/Technique/KiSwiftness
	name = "Ki Swiftness"
	icon = 'kitechtree.dmi'
	icon_state = "5"
	cost = 2
	passive = 1
	learncost = "3"
	updateTxT = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Decrease cd for Kamehameha<br>• <u>LvL 2</u>: Decrease cd for Kamehameha<br>• <u>LvL 3</u>: Decrease cd for Kamehameha<br>• <u>LvL 4</u>: Decrease cd for Kamehameha<br>• <u>LvL 5</u>: Decrease cd for Kamehameha"
/obj/Technique/KiSword
	name = "Ki Sword"
	icon = 'kitechtree.dmi'
	icon_state = "2"
	cost = 90
	attackSpeed = 5
	cooldown = 11
	learncost = "3"
	updateTxT = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Learn Ki Sword<br>• <u>LvL 2</u>: Increase damage<br>• <u>LvL 3</u>: Increase damage<br>• <u>LvL 4</u>: Increase damage<br>• <u>LvL 5</u>: Increase damage"
/obj/Technique/Meditate
	icon = 'TechList.dmi'
	icon_state = "Meditate"
	cost = 0
	cooldown = 15
/obj/Technique/PowerStrike
	name = "Power Strike"
	icon = 'meleetechtree.dmi'
	icon_state = "4"
	cost = 2
	passive = 1
	learncost = "3"
	updateTxT = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Increase len for Dragon Punch<br>• <u>LvL 2</u>: Increase len for Dragon Punch<br>• <u>LvL 3</u>: Increase len for Dragon Punch<br>• <u>LvL 4</u>: Decrease cd for Dragon Punch<br>• <u>LvL 5</u>: Decrease cd for Dragon Punch"
/obj/Technique/PowerUp
	name = "Power Up"
	icon = 'TechList.dmi'
	icon_state = "Power Up"
	cost = 0
	cooldown = 15
/obj/Technique/Punch
	icon = 'TechList.dmi'
	icon_state = "Punch"
	cost = 0
	attackSpeed = 4
/obj/Technique/Quickness
	icon = 'deftechtree.dmi'
	icon_state = "4"
	cost = 1
	passive = 1
	cooldown = 2
	learncost = "3"
	updateTxT = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Decrease Energy Rings cd<br>• <u>LvL 2</u>: Decrease Energy Rings cd<br>• <u>LvL 3</u>: Decrease Energy Rings cd<br>• <u>LvL 4</u>: Decrease Energy Rings cd<br>• <u>LvL 5</u>: Decrease Energy Rings cd"
/obj/Technique/RapidStrike
	name = "Rapid Strike"
	icon = 'meleetechtree.dmi'
	icon_state = "15"
	cost = 1
	passive = 1
	learncost = "1"
	updateTxT = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Decrease cd for Focused Punch<br>• <u>LvL 2</u>: Decrease cd for Focused Punch<br>• <u>LvL 3</u>: Decrease cd for Focused Punch<br>• <u>LvL 4</u>: Decrease cd for Focused Punch<br>• <u>LvL 5</u>: Decrease cd for Focused Punch"
/obj/Technique/Rest
	icon = 'TechList.dmi'
	icon_state = "Rest"
	cost = 0
	cooldown = 15
/obj/Technique/Revert
	icon = 'TechList.dmi'
	icon_state = "Revert"
	cost = 0
	cooldown = 5
/obj/Technique/Sense
	icon = 'TechList.dmi'
	icon_state = "Sense"
	cost = 0
	cooldown = 10
/obj/Technique/ShockWave
	name = "Shock Wave"
	icon = 'meleetechtree.dmi'
	icon_state = "3"
	cost = 70
	attackSpeed = 3
	Length = 8
	learncost = "3"
	updateTxT = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Learn Shock Wave<br>• <u>LvL 2</u>: Increase damage<br>• <u>LvL 3</u>: Increase damage<br>• <u>LvL 4</u>: Increase damage<br>• <u>LvL 5</u>: Increase damage"
/obj/Technique/SolarFlare
	name = "Solar Flare"
	icon = 'deftechtree.dmi'
	icon_state = "14"
	cost = 1
	cooldown = 39
	learncost = "1"
	updateTxT = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Learn Solar Flare<br>• <u>LvL 2</u>: Increase duration<br>• <u>LvL 3</u>: Increase duration<br>• <u>LvL 4</u>: Increase duration<br>• <u>LvL 5</u>: Increase duration"
/obj/Technique/SolarQuickness
	name = "Solar Quickness"
	icon = 'deftechtree.dmi'
	icon_state = "15"
	cost = 1
	cooldown = 2
	passive = 1
	learncost = "1"
	updateTxT = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Decrease Solar Flare cd<br>• <u>LvL 2</u>: Decrease Solar Flare cd<br>• <u>LvL 3</u>: Decrease Solar Flare cd<br>• <u>LvL 4</u>: Decrease Solar Flare cd<br>• <u>LvL 5</u>: Decrease Solar Flare cd"
/obj/Technique/SwiftArms
	name = "Swift Arms"
	icon = 'meleetechtree.dmi'
	icon_state = "11"
	cost = 1
	passive = 1
	learncost = "2"
	updateTxT = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Increase dmg for Focused Punch<br>• <u>LvL 2</u>: Increase dmg for Focused Punch<br>• <u>LvL 3</u>: Increase dmg for Focused Punch<br>• <u>LvL 4</u>: Increase dmg for Focused Punch<br>• <u>LvL 5</u>: Increase dmg for Focused Punch"
/obj/Technique/SwiftStrike
	name = "Swift Strike"
	icon = 'meleetechtree.dmi'
	icon_state = "5"
	cost = 1
	passive = 1
	learncost = "3"
	updateTxT = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Increase dmg for Focused Punch<br>• <u>LvL 2</u>: Increase dmg for Focused Punch<br>• <u>LvL 3</u>: Increase dmg for Focused Punch<br>• <u>LvL 4</u>: Increase dmg for Focused Punch<br>• <u>LvL 5</u>: Increase dmg for Focused Punch"
/obj/Technique/TenXKamehameha
	name = "Ten X Kamehameha"
	icon = 'kitechtree.dmi'
	icon_state = "1"
	cost = 120
	attackSpeed = 5
	cooldown = 5
	Length = 15
	learncost = "3"
	updateTxT = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Learn Ten X Kamehameha<br>• <u>LvL 2</u>: Increase damage<br>• <u>LvL 3</u>: Increase damage<br>• <u>LvL 4</u>: Increase damage<br>• <u>LvL 5</u>: Increase damage"
/obj/Technique/Throw
	icon = 'deftechtree.dmi'
	icon_state = "17"
	cost = 1
	cooldown = 18
	learncost = "1"
	updateTxT = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Learn Throw<br>• <u>LvL 2</u>: Decrease cooldown<br>• <u>LvL 3</u>: Decrease cooldown<br>• <u>LvL 4</u>: Decrease cooldown<br>• <u>LvL 5</u>: Decrease cooldown"
/obj/Technique/ThrowStrike
	name = "Throw Strike"
	icon = 'deftechtree.dmi'
	icon_state = "13"
	cost = 1
	passive = 1
	cooldown = 2
	learncost = "1"
	updateTxT = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Decrease Throw Strike cd<br>• <u>LvL 2</u>: Decrease Throw Strike cd<br>• <u>LvL 3</u>: Decrease Throw Strike cd<br>• <u>LvL 4</u>: Decrease Throw Strike cd<br>• <u>LvL 5</u>: Decrease Throw Strike cd"
/obj/Technique/Transform
	icon = 'TechList.dmi'
	icon_state = "Transform"
	cost = 0
	cooldown = 10
/obj/Technique/WindStrike
	name = "Wind Strike"
	icon = 'meleetechtree.dmi'
	icon_state = "13"
	cost = 1
	passive = 1
	learncost = "1"
	updateTxT = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Increase len for Focused Punch<br>• <u>LvL 2</u>: Increase len for Focused Punch<br>• <u>LvL 3</u>: Increase len for Focused Punch<br>• <u>LvL 4</u>: Increase len for Focused Punch<br>• <u>LvL 5</u>: Increase len for Focused Punch"
/obj/Technique/WolfFangFist
	name = "Wolf Fang Fist"
	icon = 'meleetechtree.dmi'
	icon_state = "12"
	cost = 30
	attackSpeed = 3
	Length = 20
	cooldown = 11
	learncost = "2"
	updateTxT = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Learn Wolf Fang Fist<br>• <u>LvL 2</u>: Increase damage<br>• <u>LvL 3</u>: Increase damage<br>• <u>LvL 4</u>: Increase damage<br>• <u>LvL 5</u>: Increase damage"
/obj/Technique/Zanzoken
	icon = 'meleetechtree.dmi'
	icon_state = "8"
	cost = 0
	cooldown = 10
	learncost = "2"
	updateTxT = "<b><u>TECHNIQUE UPDATES: </u><br>• <u>LvL 1</u>: Learn Zanzoken<br>• <u>LvL 2</u>: Decrease cooldown<br>• <u>LvL 3</u>: Decrease cooldown<br>• <u>LvL 4</u>: Decrease cooldown<br>• <u>LvL 5</u>: Decrease cooldown"
/obj/beams/Acid
	icon = 'Monster_Blasts.dmi'
	icon_state = "Acid"
/obj/beams/Buster_Cannon
	icon_state = "Buster Cannon"
	splash_radius = "non"
/obj/beams/Confuse_Wave
	icon_state = "Confuse Wave"
	layer = 4.1
	density = 0
	splash_radius = "non"
/obj/beams/CrusherBall
	icon_state = "Crusher Ball"
	splash_radius = "non"
/obj/beams/Dynamite_Punch
	icon_state = "Dynamite Punch"
	splash_radius = "non"
/obj/beams/EnergyDan
	icon_state = "Energy Dan"
	splash_radius = "non"
/obj/beams/Energy_Ball
	icon_state = "Energy Ball"
	splash_radius = "non"
/obj/beams/Energy_Rings
	icon_state = "Energy Rings"
	splash_radius = "non"
/obj/beams/Focused_Punch
	icon_state = "Focused Punch"
	splash_radius = "non"
/obj/beams/IceShardAI
	icon = 'Monster_Blasts.dmi'
	icon_state = "Ice Shard"
/obj/beams/KiBlast
	icon_state = "Ki Blast"
	splash_radius = "non"
	power = 2
/obj/beams/KiBlastAI
	icon = 'Monster_Blasts.dmi'
	icon_state = "Ki Blast"
/obj/beams/Ki_Punch
	icon_state = "Ki Punch"
	layer = 4.1
	density = 0
	var/list/hit_mobs = list()
	splash_radius = "non"
/obj/beams/Knife
	icon = 'Monster_Blasts.dmi'
	icon_state = "Knife"
/obj/beams/Laser
	icon = 'Monster_Blasts.dmi'
	icon_state = "Laser"
/obj/beams/MutantAcid
	icon = 'Monster_Blasts.dmi'
	icon_state = "MutantAcid"
/obj/beams/Ninja_Star
	icon = 'Monster_Blasts.dmi'
	icon_state = "Ninja Star"
/obj/beams/Rocket
	icon = 'Monster_Blasts.dmi'
	icon_state = "Rocket"
	splash_radius = 1
/obj/beams/Shock_Wave
	icon_state = "Shock Wave"
	layer = 4.1
	density = 0
	var/list/hit_mobs = list()
	splash_radius = "non"
/obj/beams/TrailSegment
	name = "Beam Trail"
	icon = 'Trails.dmi'
	density = 0
	mouse_opacity = 0
/obj/beams/Trails
	icon = 'Beams.dmi'
	var/list/trails = list()
	var/max_trails = 10
/obj/beams/Wolf_Fang_Fist
	icon_state = "Wolf Fang Fist"
	splash_radius = "non"
/obj/overlay/Afk
	icon = 'AFK.dmi'
	layer = -2
/obj/overlay/halo
	icon = 'Halo.dmi'
	layer = 0
/obj/zenni_Bag/zenni_Pouch
	name = "Zenni"
	icon = 'ObjsMisc.dmi'
	icon_state = "Zenni1"
/turf/Barriers/barrier2
	shield_for_defender = 2
/turf/Barriers/barrier3
	shield_for_defender = 3
/turf/Barriers/barrier4
	shield_for_defender = 4
/turf/Barriers/barrier5
	shield_for_defender = 5
/turf/Guild_War/Door
	icon_state = "Door"
/turf/Guild_War/Fence1
	icon_state = "Fence1"
	density = 1
/turf/Guild_War/Fence2
	icon_state = "Fence2"
	density = 1
/turf/Guild_War/Fence3
	icon_state = "Fence3"
	density = 1
/turf/Guild_War/FenceTop1
	icon_state = "FenceTop1"
	density = 1
/turf/Guild_War/FenceTop2
	icon_state = "FenceTop2"
	density = 1
/turf/Guild_War/FenceTop3
	icon_state = "FenceTop3"
	density = 1
/turf/Guild_War/FenceTop4
	icon_state = "FenceTop4"
	density = 1
/turf/Guild_War/FenceTop5
	icon_state = "FenceTop5"
	density = 1
/turf/Guild_War/FenceTop6
	icon_state = "FenceTop6"
	density = 1
/turf/Guild_War/FenceTop7
	icon_state = "FenceTop7"
	density = 1
/turf/Guild_War/FenceTop8
	icon_state = "FenceTop8"
	density = 1
/turf/Guild_War/FenceTop9
	icon_state = "FenceTop9"
	density = 1
/turf/Guild_War/Floor
	icon_state = "Floor"
/turf/Guild_War/IWall1
	icon_state = "IWall1"
	density = 1
/turf/Guild_War/IWall2
	icon_state = "IWall2"
	density = 1
/turf/Guild_War/IWall3
	icon_state = "IWall3"
	density = 1
/turf/Guild_War/IWallTop1
	icon_state = "IWallTop1"
	density = 1
/turf/Guild_War/IWallTop2
	icon_state = "IWallTop2"
	density = 1
/turf/Guild_War/IWallTop3
	icon_state = "IWallTop3"
	density = 1
/turf/Guild_War/InsideRoofE
	icon_state = "InsideRoof-E"
	density = 1
/turf/Guild_War/InsideRoofN
	icon_state = "InsideRoof-N"
	density = 1
/turf/Guild_War/InsideRoofNE
	icon_state = "InsideRoof-NE"
	density = 1
/turf/Guild_War/InsideRoofNEC
	icon_state = "InsideRoof-NEC"
	density = 1
/turf/Guild_War/InsideRoofNW
	icon_state = "InsideRoof-NW"
	density = 1
/turf/Guild_War/InsideRoofNWC
	icon_state = "InsideRoof-NWC"
	density = 1
/turf/Guild_War/InsideRoofS
	icon_state = "InsideRoof-S"
	density = 1
/turf/Guild_War/InsideRoofSE
	icon_state = "InsideRoof-SE"
	density = 1
/turf/Guild_War/InsideRoofSEC
	icon_state = "InsideRoof-SEC"
	density = 1
/turf/Guild_War/InsideRoofSW
	icon_state = "InsideRoof-SW"
	density = 1
/turf/Guild_War/InsideRoofSWC
	icon_state = "InsideRoof-SWC"
	density = 1
/turf/Guild_War/InsideRoofW
	icon_state = "InsideRoof-W"
	density = 1
/turf/Guild_War/Pipe
	icon_state = "Pipe"
	density = 1
/turf/Guild_War/Pipes1
	icon_state = "Pipes1"
	density = 1
/turf/Guild_War/Pipes2
	icon_state = "Pipes2"
	density = 1
/turf/Guild_War/Roof
	icon_state = "Roof"
	density = 1
/turf/Guild_War/RoofE
	icon_state = "Roof-E"
	density = 1
/turf/Guild_War/RoofN
	icon_state = "Roof-N"
	density = 1
/turf/Guild_War/RoofNE
	icon_state = "Roof-NE"
	density = 1
/turf/Guild_War/RoofNW
	icon_state = "Roof-NW"
	density = 1
/turf/Guild_War/RoofS
	icon_state = "Roof-S"
	density = 1
/turf/Guild_War/RoofSE
	icon_state = "Roof-SE"
	density = 1
/turf/Guild_War/RoofSW
	icon_state = "Roof-SW"
	density = 1
/turf/Guild_War/RoofW
	icon_state = "Roof-W"
	density = 1
/turf/Guild_War/Table1
	icon_state = "Table1"
	density = 1
/turf/Guild_War/Table2
	icon_state = "Table2"
	density = 1
/turf/Guild_War/Table3
	icon_state = "Table3"
	density = 1
/turf/Guild_War/Table4
	icon_state = "Table4"
	density = 1
/turf/Guild_War/Table5
	icon_state = "Table5"
	density = 1
/turf/Guild_War/Table6
	icon_state = "Table6"
	density = 1
/turf/Guild_War/Wall1
	icon_state = "Wall1"
	density = 1
/turf/Guild_War/Wall2
	icon_state = "Wall2"
	density = 1
/turf/Guild_War/Wall3
	icon_state = "Wall3"
	density = 1
/turf/Guild_War/WallTop1
	icon_state = "WallTop1"
	density = 1
/turf/Guild_War/WallTop2
	icon_state = "WallTop2"
	density = 1
/turf/Guild_War/WallTop3
	icon_state = "WallTop3"
	density = 1
/turf/MapEffects/Blasting
/turf/MapEffects/CanWalk
	icon = 'box.dmi'
	icon_state = "green"
/turf/MapEffects/CantWalk
	icon = 'box.dmi'
	layer = 10
	density = 1
/turf/MapEffects/Darkness
	icon = 'Darkness.dmi'
	layer = 6
/turf/MapEffects/NoEnter
	icon = 'Void.dmi'
	layer = 5
	density = 1
/turf/MapEffects/NoEnter2
	icon = 'box.dmi'
	icon_state = "green"
	density = 1
/turf/MapEffects/Void
	icon = 'Void.dmi'
	opacity = 1
/turf/MapEffects/blind
	icon = 'Hud.dmi'
	icon_state = "blind"
	layer = 6
	alpha = 150
/turf/Planets/Earth
/turf/Planets/Frieza_79_Turfs
	icon = 'Frieza_Turfs.dmi'
/turf/Planets/Namek_Turfs
/turf/Planets/Onyx
	icon = 'Onyx.dmi'
/turf/Planets/Other_World
	icon = 'OtherWorld.dmi'
/turf/Planets/Space
	icon = 'space.dmi'
	layer = 10
/turf/Planets/Turf_Yardrat
	icon = 'Yardrat_Turfs.dmi'
	layer = 3.1
/turf/Planets/Turfs_M2
	icon = 'Turfs_M2.dmi'
/turf/Planets/Vegeta_Turfs
	icon = 'Vegeta_Turfs.dmi'
/turf/Warps/Earth
/turf/Warps/Frieza79
/turf/Warps/Kaioshin
/turf/Warps/M2
/turf/Warps/Namek
/turf/Warps/Vegeta
/turf/Warps/otherWorld
/obj/Battle/Explosions/Fire
	icon = 'Explosions.dmi'
	icon_state = "Fire"
	layer = 16
	var/life = 5
	var/animation_length = 4
	var/frame_delay = 1
/obj/Casino_Items/Casino/Boots_Buy
	name = "Casino Boots"
	icon_state = "Casino Boots"
	cost = 5000
/obj/Casino_Items/Casino/Capes_Buy
	name = "Casino Capes"
	icon_state = "Casino Cape"
	cost = 15000
/obj/Casino_Items/Casino/Casino_Saiyan_Armor_buy
	name = "Casino Saiyan Armor"
	icon_state = "Casino Armor"
	cost = 400000
/obj/Casino_Items/Casino/Casino_Wings_Buy
	name = "Casino Wings"
	icon_state = "Casino Wings"
	cost = 650000
/obj/Casino_Items/Casino/Coins_Buy
	name = "Casino Coins"
	icon_state = "Casino Coins"
	cost = 2
/obj/Casino_Items/Casino/Gi_Buy
	name = "Casino Gi"
	icon_state = "Casino Gi"
	cost = 25000
/obj/Casino_Items/Casino/Gloves_Buy
	name = "Casino Gloves"
	icon_state = "Casino Gloves"
	cost = 12000
/obj/Casino_Items/Casino/Goggles_Buy
	name = "Casino Goggles"
	icon_state = "Casino Goggles"
	cost = 45000
/obj/Casino_Items/Casino/Hats_Buy
	name = "Casino Headgear"
	icon_state = "Casino Headgear"
	cost = 60000
/obj/Casino_Items/Casino/Headband_Buy
	name = "Casino Headband"
	icon_state = "Casino Headband"
	cost = 40000
/obj/Casino_Items/Casino/Jackets_Buy
	name = "Casino Jackets"
	icon_state = "Casino Jacket"
	cost = 30000
/obj/Casino_Items/Casino/Ninja_Gi_Buy
	name = "Casino Ninja Gi"
	icon_state = "Casino Ninja Gi"
	cost = 55000
/obj/Casino_Items/Casino/Outfit_Buy
	name = "Casino Outfit"
	icon_state = "Casino Outfit"
	cost = 75000
/obj/Casino_Items/Casino/Pants_Buy
	name = "Casino Pants"
	icon_state = "Casino Pants"
	cost = 10000
/obj/Casino_Items/Casino/Underclothing_Buy
	name = "Casino Underclothing"
	icon_state = "Casino Underclothing"
	cost = 15000
/obj/Casino_Items/Casino/Vest_Buy
	name = "Casino Vest"
	icon_state = "Casino Vest"
	cost = 15000
/obj/Casino_Items/Combinations/a1
	icon_state = "a1"
/obj/Casino_Items/Combinations/a2
	icon_state = "a2"
/obj/Casino_Items/Combinations/a3
	icon_state = "a3"
/obj/Casino_Items/Combinations/b1
	icon_state = "b1"
/obj/Casino_Items/Combinations/b2
	icon_state = "b2"
/obj/Casino_Items/Combinations/b3
	icon_state = "b3"
/obj/Casino_Items/Combinations/c1
	icon_state = "c1"
/obj/Casino_Items/Combinations/c2
	icon_state = "c2"
/obj/Casino_Items/Combinations/c3
	icon_state = "c3"
/obj/Clothing/Boots/Aqua_Boots
	icon = 'Aqua_Boots.dmi'
/obj/Clothing/Boots/Black_Boots
	icon = 'Black_Boots.dmi'
/obj/Clothing/Boots/Blue_Boots
	icon = 'Blue_Boots.dmi'
/obj/Clothing/Boots/Dark_Blue_Boots
	icon = 'Dark_Blue_Boots.dmi'
/obj/Clothing/Boots/Dark_Green_Boots
	icon = 'Dark_Green_Boots.dmi'
/obj/Clothing/Boots/Dark_Red_Boots
	icon = 'Dark_Red_Boots.dmi'
/obj/Clothing/Boots/Gold_Boots
	icon = 'Gold_Boots.dmi'
/obj/Clothing/Boots/Green_Boots
	icon = 'Green_Boots.dmi'
/obj/Clothing/Boots/Lime_Boots
	icon = 'Lime_Boots.dmi'
/obj/Clothing/Boots/Orange_Boots
	icon = 'Orange_Boots.dmi'
/obj/Clothing/Boots/Pink_Boots
	icon = 'Pink_Boots.dmi'
/obj/Clothing/Boots/Purple_Boots
	icon = 'Purple_Boots.dmi'
/obj/Clothing/Boots/Red_Boots
	icon = 'Red_Boots.dmi'
/obj/Clothing/Boots/Silver_Boots
	icon = 'Silver_Boots.dmi'
/obj/Clothing/Boots/Turquoise_Boots
	icon = 'Turquoise_Boots.dmi'
/obj/Clothing/Boots/White_Boots
	icon = 'White_Boots.dmi'
/obj/Clothing/Boots/Yellow_Boots
	icon = 'Yellow_Boots.dmi'
/obj/Clothing/Capes/Aqua_Cape
	icon = 'Aqua_Cape.dmi'
/obj/Clothing/Capes/Black_Cape
	icon = 'Black_Cape.dmi'
/obj/Clothing/Capes/Blue_Cape
	icon = 'Blue_Cape.dmi'
/obj/Clothing/Capes/Dark_Blue_Cape
	icon = 'Dark_Blue_Cape.dmi'
/obj/Clothing/Capes/Dark_Green_Cape
	icon = 'Dark_Green_Cape.dmi'
/obj/Clothing/Capes/Dark_Red_Cape
	icon = 'Dark_Red_Cape.dmi'
/obj/Clothing/Capes/Gold_Cape
	icon = 'Gold_Cape.dmi'
/obj/Clothing/Capes/Green_Cape
	icon = 'Green_Cape.dmi'
/obj/Clothing/Capes/Lime_Cape
	icon = 'Lime_Cape.dmi'
/obj/Clothing/Capes/Orange_Cape
	icon = 'Orange_Cape.dmi'
/obj/Clothing/Capes/Pink_Cape
	icon = 'Pink_Cape.dmi'
/obj/Clothing/Capes/Purple_Cape
	icon = 'Purple_Cape.dmi'
/obj/Clothing/Capes/Red_Cape
	icon = 'Red_Cape.dmi'
/obj/Clothing/Capes/Silver_Cape
	icon = 'Silver_Cape.dmi'
/obj/Clothing/Capes/Turquoise_Cape
	icon = 'Turquoise_Cape.dmi'
/obj/Clothing/Capes/White_Cape
	icon = 'White_Cape.dmi'
/obj/Clothing/Capes/Yellow_Cape
	icon = 'Yellow_Cape.dmi'
/obj/Clothing/Gi/Aqua_Gi
	icon = 'Aqua_Gi.dmi'
/obj/Clothing/Gi/Black_Gi
	icon = 'Black_Gi.dmi'
/obj/Clothing/Gi/Blue_Gi
	icon = 'Blue_Gi.dmi'
/obj/Clothing/Gi/Dark_Blue_Gi
	icon = 'Dark_Blue_Gi.dmi'
/obj/Clothing/Gi/Dark_Green_Gi
	icon = 'Dark_Green_Gi.dmi'
/obj/Clothing/Gi/Dark_Red_Gi
	icon = 'Dark_Red_Gi.dmi'
/obj/Clothing/Gi/Gold_Gi
	icon = 'Gold_Gi.dmi'
/obj/Clothing/Gi/Green_Gi
	icon = 'Green_Gi.dmi'
/obj/Clothing/Gi/Lime_Gi
	icon = 'Lime_Gi.dmi'
/obj/Clothing/Gi/Orange_Gi
	icon = 'Orange_Gi.dmi'
/obj/Clothing/Gi/Outfit_BrollyGi
	icon = 'Outfit_BrollyGi.dmi'
/obj/Clothing/Gi/Outfit_Gogeta_Vest
	icon = 'Outfit_GogetaVest.dmi'
/obj/Clothing/Gi/Outfit_GohanGi
	icon = 'Outfit_GohanGi.dmi'
/obj/Clothing/Gi/Outfit_GokuGi
	icon = 'Outfit_GokuGi.dmi'
/obj/Clothing/Gi/Outfit_GokuJrGi
	icon = 'Outfit_GokuJrGi.dmi'
/obj/Clothing/Gi/Outfit_Gotenks_Vest
	icon = 'Outfit_GotenksVest.dmi'
/obj/Clothing/Gi/Outfit_Kai_Gi
	icon = 'Outfit_KaiGi.dmi'
/obj/Clothing/Gi/Outfit_KrillinGi
	icon = 'Outfit_KrillinGi.dmi'
/obj/Clothing/Gi/Outfit_Luigi_Gi
	icon = 'Outfit_LuigiGi.dmi'
/obj/Clothing/Gi/Outfit_Mario_Gi
	icon = 'Outfit_MarioGi.dmi'
/obj/Clothing/Gi/Outfit_Megaman
	icon = 'Outfit_Megaman.dmi'
/obj/Clothing/Gi/Outfit_Trunks_Gi
	icon = 'Outfit_TrunksGi.dmi'
/obj/Clothing/Gi/Outfit_Vegeta_GT_Gi
	icon = 'Vegeta_GT_Gi.dmi'
/obj/Clothing/Gi/Outfit_Waluigi_Gi
	icon = 'Outfit_WaluigiGi.dmi'
/obj/Clothing/Gi/Outfit_Wario_Gi
	icon = 'Outfit_WarioGi.dmi'
/obj/Clothing/Gi/Outfit_Yardrat_Gi
	icon = 'Outfit_YardratGi.dmi'
/obj/Clothing/Gi/Pink_Gi
	icon = 'Pink_Gi.dmi'
/obj/Clothing/Gi/Purple_Gi
	icon = 'Purple_Gi.dmi'
/obj/Clothing/Gi/Red_Gi
	icon = 'Red_Gi.dmi'
/obj/Clothing/Gi/Silver_Gi
	icon = 'Silver_Gi.dmi'
/obj/Clothing/Gi/Turquoise_Gi
	icon = 'Turquoise_Gi.dmi'
/obj/Clothing/Gi/White_Gi
	icon = 'White_Gi.dmi'
/obj/Clothing/Gi/Yellow_Gi
	icon = 'Yellow_Gi.dmi'
/obj/Clothing/Gloves/Aqua_Gloves
	icon = 'Aqua_Gloves.dmi'
/obj/Clothing/Gloves/Black_Gloves
	icon = 'Black_Gloves.dmi'
/obj/Clothing/Gloves/Blue_Gloves
	icon = 'Blue_Gloves.dmi'
/obj/Clothing/Gloves/Dark_Blue_Gloves
	icon = 'Dark_Blue_Gloves.dmi'
/obj/Clothing/Gloves/Dark_Green_Gloves
	icon = 'Dark_Green_Gloves.dmi'
/obj/Clothing/Gloves/Dark_Red_Gloves
	icon = 'Dark_Red_Gloves.dmi'
/obj/Clothing/Gloves/Gold_Gloves
	icon = 'Gold_Gloves.dmi'
/obj/Clothing/Gloves/Green_Gloves
	icon = 'Green_Gloves.dmi'
/obj/Clothing/Gloves/Lime_Gloves
	icon = 'Lime_Gloves.dmi'
/obj/Clothing/Gloves/Orange_Gloves
	icon = 'Orange_Gloves.dmi'
/obj/Clothing/Gloves/Pink_Gloves
	icon = 'Pink_Gloves.dmi'
/obj/Clothing/Gloves/Purple_Gloves
	icon = 'Purple_Gloves.dmi'
/obj/Clothing/Gloves/Red_Gloves
	icon = 'Red_Gloves.dmi'
/obj/Clothing/Gloves/Silver_Gloves
	icon = 'Silver_Gloves.dmi'
/obj/Clothing/Gloves/Turquoise_Gloves
	icon = 'Turquoise_Gloves.dmi'
/obj/Clothing/Gloves/White_Gloves
	icon = 'White_Gloves.dmi'
/obj/Clothing/Gloves/Yellow_Gloves
	icon = 'Yellow_Gloves.dmi'
/obj/Clothing/Goggles/Aqua_Goggles
	icon = 'Aqua_Goggles.dmi'
/obj/Clothing/Goggles/Black_Goggles
	icon = 'Black_Goggles.dmi'
/obj/Clothing/Goggles/Blue_Goggles
	icon = 'Blue_Goggles.dmi'
/obj/Clothing/Goggles/Dark_Blue_Goggles
	icon = 'Dark_Blue_Goggles.dmi'
/obj/Clothing/Goggles/Dark_Green_Goggles
	icon = 'Dark_Green_Goggles.dmi'
/obj/Clothing/Goggles/Dark_Red_Goggles
	icon = 'Dark_Red_Goggles.dmi'
/obj/Clothing/Goggles/Gold_Goggles
	icon = 'Gold_Goggles.dmi'
/obj/Clothing/Goggles/Green_Goggles
	icon = 'Green_Goggles.dmi'
/obj/Clothing/Goggles/Lime_Goggles
	icon = 'Lime_Goggles.dmi'
/obj/Clothing/Goggles/Orange_Goggles
	icon = 'Orange_Goggles.dmi'
/obj/Clothing/Goggles/Pink_Goggles
	icon = 'Pink_Goggles.dmi'
/obj/Clothing/Goggles/Purple_Goggles
	icon = 'Purple_Goggles.dmi'
/obj/Clothing/Goggles/Red_Goggles
	icon = 'Red_Goggles.dmi'
/obj/Clothing/Goggles/Silver_Goggles
	icon = 'Silver_Goggles.dmi'
/obj/Clothing/Goggles/Turquoise_Goggles
	icon = 'Turquoise_Goggles.dmi'
/obj/Clothing/Goggles/White_Goggles
	icon = 'White_Goggles.dmi'
/obj/Clothing/Goggles/Yellow_Goggles
	icon = 'Yellow_Goggles.dmi'
/obj/Clothing/Hats/Hat_Android_15
	icon = 'Hat_Android15.dmi'
/obj/Clothing/Hats/Hat_Android_19
	icon = 'Hat_Android19.dmi'
/obj/Clothing/Hats/Hat_Bass
	icon = 'Hat_Bass.dmi'
/obj/Clothing/Hats/Hat_Batman_1
	icon = 'Hat_Batman_1.dmi'
/obj/Clothing/Hats/Hat_Batman_2
	icon = 'Hat_Batman_2.dmi'
/obj/Clothing/Hats/Hat_Black
	icon = 'Hat_Black.dmi'
/obj/Clothing/Hats/Hat_CC_Blue
	icon = 'Hat_CC_Blue.dmi'
/obj/Clothing/Hats/Hat_CC_Green
	icon = 'Hat_CC_Green.dmi'
/obj/Clothing/Hats/Hat_CC_Orange
	icon = 'Hat_CC_Orange.dmi'
/obj/Clothing/Hats/Hat_CC_Red
	icon = 'Hat_CC_Red.dmi'
/obj/Clothing/Hats/Hat_Luigi
	icon = 'Hat_Luigi.dmi'
/obj/Clothing/Hats/Hat_Mario
	icon = 'Hat_Mario.dmi'
/obj/Clothing/Hats/Hat_Megaman
	icon = 'Hat_Megaman.dmi'
/obj/Clothing/Hats/Hat_MetaKnight
	icon = 'Hat_MetaKnight.dmi'
/obj/Clothing/Hats/Hat_Mushroom
	icon = 'Hat_Mushroom.dmi'
/obj/Clothing/Hats/Hat_Mushroom_B
	icon = 'Hat_Mushroom_B.dmi'
/obj/Clothing/Hats/Hat_Mushroom_G
	icon = 'Hat_Mushroom_G.dmi'
/obj/Clothing/Hats/Hat_Mushroom_P
	icon = 'Hat_Mushroom_P.dmi'
/obj/Clothing/Hats/Hat_Mushroom_R
	icon = 'Hat_Mushroom_R.dmi'
/obj/Clothing/Hats/Hat_Oozaru
	icon = 'Hat_Oozaru.dmi'
/obj/Clothing/Hats/Hat_OxKing_1
	icon = 'Hat_OxKing_1.dmi'
/obj/Clothing/Hats/Hat_OxKing_2
	icon = 'Hat_OxKing_2.dmi'
/obj/Clothing/Hats/Hat_Pirate
	icon = 'Hat_Pirate.dmi'
/obj/Clothing/Hats/Hat_Police
	icon = 'Hat_Police.dmi'
/obj/Clothing/Hats/Hat_Red_Ribbon
	icon = 'Hat_RedRibbon.dmi'
/obj/Clothing/Hats/Hat_Sunglasses
	icon = 'Hat_Sunglasses.dmi'
/obj/Clothing/Hats/Hat_Turben
	icon = 'Hat_Turben.dmi'
/obj/Clothing/Hats/Hat_Waluigi
	icon = 'Hat_Waluigi.dmi'
/obj/Clothing/Hats/Hat_Wario
	icon = 'Hat_Wario.dmi'
/obj/Clothing/Hats/Hat_Zero
	icon = 'Hat_Zero.dmi'
/obj/Clothing/Headbands/Aqua_Headband
	icon = 'Aqua_Headband.dmi'
/obj/Clothing/Headbands/Black_Headband
	icon = 'Black_Headband.dmi'
/obj/Clothing/Headbands/Blue_Headband
	icon = 'Blue_Headband.dmi'
/obj/Clothing/Headbands/Dark_Blue_Headband
	icon = 'Dark_Blue_Headband.dmi'
/obj/Clothing/Headbands/Dark_Green_Headband
	icon = 'Dark_Green_Headband.dmi'
/obj/Clothing/Headbands/Dark_Red_Headband
	icon = 'Dark_Red_Headband.dmi'
/obj/Clothing/Headbands/Gold_Headband
	icon = 'Gold_Headband.dmi'
/obj/Clothing/Headbands/Green_Headband
	icon = 'Green_Headband.dmi'
/obj/Clothing/Headbands/Lime_Headband
	icon = 'Lime_Headband.dmi'
/obj/Clothing/Headbands/Orange_Headband
	icon = 'Orange_Headband.dmi'
/obj/Clothing/Headbands/Pink_Headband
	icon = 'Pink_Headband.dmi'
/obj/Clothing/Headbands/Purple_Headband
	icon = 'Purple_Headband.dmi'
/obj/Clothing/Headbands/Red_Headband
	icon = 'Red_Headband.dmi'
/obj/Clothing/Headbands/Silver_Headband
	icon = 'Silver_Headband.dmi'
/obj/Clothing/Headbands/Turquoise_Headband
	icon = 'Turquoise_Headband.dmi'
/obj/Clothing/Headbands/White_Headband
	icon = 'White_Headband.dmi'
/obj/Clothing/Headbands/Yellow_Headband
	icon = 'Yellow_Headband.dmi'
/obj/Clothing/Jackets/Aqua_Jacket
	icon = 'Aqua_Jacket.dmi'
/obj/Clothing/Jackets/Black_Jacket
	icon = 'Black_Jacket.dmi'
/obj/Clothing/Jackets/Blue_Jacket
	icon = 'Blue_Jacket.dmi'
/obj/Clothing/Jackets/Dark_Blue_Jacket
	icon = 'Dark_Blue_Jacket.dmi'
/obj/Clothing/Jackets/Dark_Green_Jacket
	icon = 'Dark_Green_Jacket.dmi'
/obj/Clothing/Jackets/Dark_Red_Jacket
	icon = 'Dark_Red_Jacket.dmi'
/obj/Clothing/Jackets/Gold_Jacket
	icon = 'Gold_Jacket.dmi'
/obj/Clothing/Jackets/Green_Jacket
	icon = 'Green_Jacket.dmi'
/obj/Clothing/Jackets/Lime_Jacket
	icon = 'Lime_Jacket.dmi'
/obj/Clothing/Jackets/Orange_Jacket
	icon = 'Orange_Jacket.dmi'
/obj/Clothing/Jackets/Pink_Jacket
	icon = 'Pink_Jacket.dmi'
/obj/Clothing/Jackets/Purple_Jacket
	icon = 'Purple_Jacket.dmi'
/obj/Clothing/Jackets/Red_Jacket
	icon = 'Red_Jacket.dmi'
/obj/Clothing/Jackets/Silver_Jacket
	icon = 'Silver_Jacket.dmi'
/obj/Clothing/Jackets/Turquoise_Jacket
	icon = 'Turquoise_Jacket.dmi'
/obj/Clothing/Jackets/White_Jacket
	icon = 'White_Jacket.dmi'
/obj/Clothing/Jackets/Yellow_Jacket
	icon = 'Yellow_Jacket.dmi'
/obj/Clothing/Ninja_Gi/Aqua_Ninja_Gi_1
	icon = 'Aqua_Ninja_Gi_1.dmi'
/obj/Clothing/Ninja_Gi/Aqua_Ninja_Gi_2
	icon = 'Aqua_Ninja_Gi_2.dmi'
/obj/Clothing/Ninja_Gi/Black_Ninja_Gi_1
	icon = 'Black_Ninja_Gi_1.dmi'
/obj/Clothing/Ninja_Gi/Black_Ninja_Gi_2
	icon = 'Black_Ninja_Gi_2.dmi'
/obj/Clothing/Ninja_Gi/Blue_Ninja_Gi_1
	icon = 'Blue_Ninja_Gi_1.dmi'
/obj/Clothing/Ninja_Gi/Blue_Ninja_Gi_2
	icon = 'Blue_Ninja_Gi_2.dmi'
/obj/Clothing/Ninja_Gi/Dark_Blue_Ninja_Gi_1
	icon = 'Dark_Blue_Ninja_Gi_1.dmi'
/obj/Clothing/Ninja_Gi/Dark_Blue_Ninja_Gi_2
	icon = 'Dark_Blue_Ninja_Gi_2.dmi'
/obj/Clothing/Ninja_Gi/Dark_Green_Ninja_Gi_1
	icon = 'Dark_Green_Ninja_Gi_1.dmi'
/obj/Clothing/Ninja_Gi/Dark_Green_Ninja_Gi_2
	icon = 'Dark_Green_Ninja_Gi_2.dmi'
/obj/Clothing/Ninja_Gi/Dark_Red_Ninja_Gi_1
	icon = 'Dark_Red_Ninja_Gi_1.dmi'
/obj/Clothing/Ninja_Gi/Dark_Red_Ninja_Gi_2
	icon = 'Dark_Red_Ninja_Gi_2.dmi'
/obj/Clothing/Ninja_Gi/Gold_Ninja_Gi_1
	icon = 'Gold_Ninja_Gi_1.dmi'
/obj/Clothing/Ninja_Gi/Gold_Ninja_Gi_2
	icon = 'Gold_Ninja_Gi_2.dmi'
/obj/Clothing/Ninja_Gi/Green_Ninja_Gi_1
	icon = 'Green_Ninja_Gi_1.dmi'
/obj/Clothing/Ninja_Gi/Green_Ninja_Gi_2
	icon = 'Green_Ninja_Gi_2.dmi'
/obj/Clothing/Ninja_Gi/Lime_Ninja_Gi_1
	icon = 'Lime_Ninja_Gi_1.dmi'
/obj/Clothing/Ninja_Gi/Lime_Ninja_Gi_2
	icon = 'Lime_Ninja_Gi_2.dmi'
/obj/Clothing/Ninja_Gi/Orange_Ninja_Gi_1
	icon = 'Orange_Ninja_Gi_1.dmi'
/obj/Clothing/Ninja_Gi/Orange_Ninja_Gi_2
	icon = 'Orange_Ninja_Gi_2.dmi'
/obj/Clothing/Ninja_Gi/Pink_Ninja_Gi_1
	icon = 'Pink_Ninja_Gi_1.dmi'
/obj/Clothing/Ninja_Gi/Pink_Ninja_Gi_2
	icon = 'Pink_Ninja_Gi_2.dmi'
/obj/Clothing/Ninja_Gi/Purple_Ninja_Gi_1
	icon = 'Purple_Ninja_Gi_1.dmi'
/obj/Clothing/Ninja_Gi/Purple_Ninja_Gi_2
	icon = 'Purple_Ninja_Gi_2.dmi'
/obj/Clothing/Ninja_Gi/Red_Ninja_Gi_1
	icon = 'Red_Ninja_Gi_1.dmi'
/obj/Clothing/Ninja_Gi/Red_Ninja_Gi_2
	icon = 'Red_Ninja_Gi_2.dmi'
/obj/Clothing/Ninja_Gi/Silver_Ninja_Gi_1
	icon = 'Silver_Ninja_Gi_1.dmi'
/obj/Clothing/Ninja_Gi/Silver_Ninja_Gi_2
	icon = 'Silver_Ninja_Gi_2.dmi'
/obj/Clothing/Ninja_Gi/Turquoise_Ninja_Gi_1
	icon = 'Turquoise_Ninja_Gi_1.dmi'
/obj/Clothing/Ninja_Gi/Turquoise_Ninja_Gi_2
	icon = 'Turquoise_Ninja_Gi_2.dmi'
/obj/Clothing/Ninja_Gi/White_Ninja_Gi_1
	icon = 'White_Ninja_Gi_1.dmi'
/obj/Clothing/Ninja_Gi/White_Ninja_Gi_2
	icon = 'White_Ninja_Gi_2.dmi'
/obj/Clothing/Ninja_Gi/Yellow_Ninja_Gi_1
	icon = 'Yellow_Ninja_Gi_1.dmi'
/obj/Clothing/Ninja_Gi/Yellow_Ninja_Gi_2
	icon = 'Yellow_Ninja_Gi_2.dmi'
/obj/Clothing/Pants/Aqua_Pants
	icon = 'Aqua_Pants.dmi'
/obj/Clothing/Pants/Black_Pants
	icon = 'Black_Pants.dmi'
/obj/Clothing/Pants/Blue_Pants
	icon = 'Blue_Pants.dmi'
/obj/Clothing/Pants/Dark_Blue_Pants
	icon = 'Dark_Blue_Pants.dmi'
/obj/Clothing/Pants/Dark_Green_Pants
	icon = 'Dark_Green_Pants.dmi'
/obj/Clothing/Pants/Dark_Red_Pants
	icon = 'Dark_Red_Pants.dmi'
/obj/Clothing/Pants/Gold_Pants
	icon = 'Gold_Pants.dmi'
/obj/Clothing/Pants/Green_Pants
	icon = 'Green_Pants.dmi'
/obj/Clothing/Pants/Lime_Pants
	icon = 'Lime_Pants.dmi'
/obj/Clothing/Pants/Orange_Pants
	icon = 'Orange_Pants.dmi'
/obj/Clothing/Pants/Pink_Pants
	icon = 'Pink_Pants.dmi'
/obj/Clothing/Pants/Purple_Pants
	icon = 'Purple_Pants.dmi'
/obj/Clothing/Pants/Red_Pants
	icon = 'Red_Pants.dmi'
/obj/Clothing/Pants/Silver_Pants
	icon = 'Silver_Pants.dmi'
/obj/Clothing/Pants/Turquoise_Pants
	icon = 'Turquoise_Pants.dmi'
/obj/Clothing/Pants/White_Pants
	icon = 'White_Pants.dmi'
/obj/Clothing/Pants/Yellow_Pants
	icon = 'Yellow_Pants.dmi'
/obj/Clothing/Saiyan_Armor/Aqua_Elite_Saiyan_Armor
	icon = 'Aqua_Elite_Saiyan_Armor.dmi'
/obj/Clothing/Saiyan_Armor/Aqua_Royal_Saiyan_Armor
	icon = 'Aqua_Royal_Saiyan_Armor.dmi'
/obj/Clothing/Saiyan_Armor/Aqua_Saiyan_Armor
	icon = 'Aqua_Saiyan_Armor.dmi'
/obj/Clothing/Saiyan_Armor/Bardock_Armor
	icon = 'Bardock_Armor.dmi'
/obj/Clothing/Saiyan_Armor/Black_Elite_Saiyan_Armor
	icon = 'Black_Elite_Saiyan_Armor.dmi'
/obj/Clothing/Saiyan_Armor/Black_Royal_Saiyan_Armor
	icon = 'Black_Royal_Saiyan_Armor.dmi'
/obj/Clothing/Saiyan_Armor/Black_Saiyan_Armor
	icon = 'Black_Saiyan_Armor.dmi'
/obj/Clothing/Saiyan_Armor/Blue_Elite_Saiyan_Armor
	icon = 'Blue_Elite_Saiyan_Armor.dmi'
/obj/Clothing/Saiyan_Armor/Blue_Royal_Saiyan_Armor
	icon = 'Blue_Royal_Saiyan_Armor.dmi'
/obj/Clothing/Saiyan_Armor/Blue_Saiyan_Armor
	icon = 'Blue_Saiyan_Armor.dmi'
/obj/Clothing/Saiyan_Armor/Dark_Blue_Elite_Saiyan_Armor
	icon = 'Dark_Blue_Elite_Saiyan_Armor.dmi'
/obj/Clothing/Saiyan_Armor/Dark_Blue_Royal_Saiyan_Armor
	icon = 'Dark_Blue_Royal_Saiyan_Armor.dmi'
/obj/Clothing/Saiyan_Armor/Dark_Blue_Saiyan_Armor
	icon = 'Dark_Blue_Saiyan_Armor.dmi'
/obj/Clothing/Saiyan_Armor/Dark_Green_Elite_Saiyan_Armor
	icon = 'Dark_Green_Elite_Saiyan_Armor.dmi'
/obj/Clothing/Saiyan_Armor/Dark_Green_Royal_Saiyan_Armor
	icon = 'Dark_Green_Royal_Saiyan_Armor.dmi'
/obj/Clothing/Saiyan_Armor/Dark_Green_Saiyan_Armor
	icon = 'Dark_Green_Saiyan_Armor.dmi'
/obj/Clothing/Saiyan_Armor/Dark_Red_Elite_Saiyan_Armor
	icon = 'Dark_Red_Elite_Saiyan_Armor.dmi'
/obj/Clothing/Saiyan_Armor/Dark_Red_Royal_Saiyan_Armor
	icon = 'Dark_Red_Royal_Saiyan_Armor.dmi'
/obj/Clothing/Saiyan_Armor/Dark_Red_Saiyan_Armor
	icon = 'Dark_Red_Saiyan_Armor.dmi'
/obj/Clothing/Saiyan_Armor/Frieza_Armor
	icon = 'Frieza_Armor.dmi'
/obj/Clothing/Saiyan_Armor/Gold_Elite_Saiyan_Armor
	icon = 'Gold_Elite_Saiyan_Armor.dmi'
/obj/Clothing/Saiyan_Armor/Gold_Royal_Saiyan_Armor
	icon = 'Gold_Royal_Saiyan_Armor.dmi'
/obj/Clothing/Saiyan_Armor/Gold_Saiyan_Armor
	icon = 'Gold_Saiyan_Armor.dmi'
/obj/Clothing/Saiyan_Armor/Green_Elite_Saiyan_Armor
	icon = 'Green_Elite_Saiyan_Armor.dmi'
/obj/Clothing/Saiyan_Armor/Green_Royal_Saiyan_Armor
	icon = 'Green_Royal_Saiyan_Armor.dmi'
/obj/Clothing/Saiyan_Armor/Green_Saiyan_Armor
	icon = 'Green_Saiyan_Armor.dmi'
/obj/Clothing/Saiyan_Armor/Lime_Elite_Saiyan_Armor
	icon = 'Lime_Elite_Saiyan_Armor.dmi'
/obj/Clothing/Saiyan_Armor/Lime_Royal_Saiyan_Armor
	icon = 'Lime_Royal_Saiyan_Armor.dmi'
/obj/Clothing/Saiyan_Armor/Lime_Saiyan_Armor
	icon = 'Lime_Saiyan_Armor.dmi'
/obj/Clothing/Saiyan_Armor/Orange_Elite_Saiyan_Armor
	icon = 'Orange_Elite_Saiyan_Armor.dmi'
/obj/Clothing/Saiyan_Armor/Orange_Royal_Saiyan_Armor
	icon = 'Orange_Royal_Saiyan_Armor.dmi'
/obj/Clothing/Saiyan_Armor/Orange_Saiyan_Armor
	icon = 'Orange_Saiyan_Armor.dmi'
/obj/Clothing/Saiyan_Armor/Pink_Elite_Saiyan_Armor
	icon = 'Pink_Elite_Saiyan_Armor.dmi'
/obj/Clothing/Saiyan_Armor/Pink_Royal_Saiyan_Armor
	icon = 'Pink_Royal_Saiyan_Armor.dmi'
/obj/Clothing/Saiyan_Armor/Pink_Saiyan_Armor
	icon = 'Pink_Saiyan_Armor.dmi'
/obj/Clothing/Saiyan_Armor/Prince_Vegeta_Armor
	icon = 'Prince_Vegeta_Armor.dmi'
/obj/Clothing/Saiyan_Armor/Purple_Elite_Saiyan_Armor
	icon = 'Purple_Elite_Saiyan_Armor.dmi'
/obj/Clothing/Saiyan_Armor/Purple_Royal_Saiyan_Armor
	icon = 'Purple_Royal_Saiyan_Armor.dmi'
/obj/Clothing/Saiyan_Armor/Purple_Saiyan_Armor
	icon = 'Purple_Saiyan_Armor.dmi'
/obj/Clothing/Saiyan_Armor/Red_Elite_Saiyan_Armor
	icon = 'Red_Elite_Saiyan_Armor.dmi'
/obj/Clothing/Saiyan_Armor/Red_Royal_Saiyan_Armor
	icon = 'Red_Royal_Saiyan_Armor.dmi'
/obj/Clothing/Saiyan_Armor/Red_Saiyan_Armor
	icon = 'Red_Saiyan_Armor.dmi'
/obj/Clothing/Saiyan_Armor/Saiyan_Armor_Basic
	icon = 'Saiyan_Armor_Basic.dmi'
/obj/Clothing/Saiyan_Armor/Saiyan_Armor_Basic_Blue
	icon = 'Saiyan_Armor_Basic_Blue.dmi'
/obj/Clothing/Saiyan_Armor/Saiyan_Armor_Basic_Green
	icon = 'Saiyan_Armor_Basic_Green.dmi'
/obj/Clothing/Saiyan_Armor/Saiyan_Armor_Basic_Purple
	icon = 'Saiyan_Armor_Basic_Purple.dmi'
/obj/Clothing/Saiyan_Armor/Saiyan_Armor_Basic_Red
	icon = 'Saiyan_Armor_Basic_Red.dmi'
/obj/Clothing/Saiyan_Armor/Saiyan_Armor_Elite
	icon = 'Saiyan_Armor_Elite.dmi'
/obj/Clothing/Saiyan_Armor/Saiyan_Armor_Elite_Black
	icon = 'Saiyan_Armor_Elite_Black.dmi'
/obj/Clothing/Saiyan_Armor/Saiyan_Armor_Elite_Blue
	icon = 'Blue_Elite_Saiyan_Armor.dmi'
/obj/Clothing/Saiyan_Armor/Saiyan_Armor_Elite_Green
	icon = 'Green_Elite_Saiyan_Armor.dmi'
/obj/Clothing/Saiyan_Armor/Saiyan_Armor_Elite_Purple
	icon = 'Frieza_Armor.dmi'
/obj/Clothing/Saiyan_Armor/Saiyan_Armor_Elite_Red
	icon = 'Red_Elite_Saiyan_Armor.dmi'
/obj/Clothing/Saiyan_Armor/Silver_Elite_Saiyan_Armor
	icon = 'Silver_Elite_Saiyan_Armor.dmi'
/obj/Clothing/Saiyan_Armor/Silver_Royal_Saiyan_Armor
	icon = 'Silver_Royal_Saiyan_Armor.dmi'
/obj/Clothing/Saiyan_Armor/Silver_Saiyan_Armor
	icon = 'Silver_Saiyan_Armor.dmi'
/obj/Clothing/Saiyan_Armor/Turquoise_Elite_Saiyan_Armor
	icon = 'Turquoise_Elite_Saiyan_Armor.dmi'
/obj/Clothing/Saiyan_Armor/Turquoise_Royal_Saiyan_Armor
	icon = 'Turquoise_Royal_Saiyan_Armor.dmi'
/obj/Clothing/Saiyan_Armor/Turquoise_Saiyan_Armor
	icon = 'Turquoise_Saiyan_Armor.dmi'
/obj/Clothing/Saiyan_Armor/White_Elite_Saiyan_Armor
	icon = 'White_Elite_Saiyan_Armor.dmi'
/obj/Clothing/Saiyan_Armor/White_Royal_Saiyan_Armor
	icon = 'White_Royal_Saiyan_Armor.dmi'
/obj/Clothing/Saiyan_Armor/White_Saiyan_Armor
	icon = 'White_Saiyan_Armor.dmi'
/obj/Clothing/Saiyan_Armor/Yellow_Elite_Saiyan_Armor
	icon = 'Yellow_Elite_Saiyan_Armor.dmi'
/obj/Clothing/Saiyan_Armor/Yellow_Royal_Saiyan_Armor
	icon = 'Yellow_Royal_Saiyan_Armor.dmi'
/obj/Clothing/Saiyan_Armor/Yellow_Saiyan_Armor
	icon = 'Yellow_Saiyan_Armor.dmi'
/obj/Clothing/Scouter/Aqua_Scouter
	icon = 'Aqua_Scouter.dmi'
/obj/Clothing/Scouter/Black_Scouter
	icon = 'Black_Scouter.dmi'
/obj/Clothing/Scouter/Blue_Scouter
	icon = 'Blue_Scouter.dmi'
/obj/Clothing/Scouter/Dark_Blue_Scouter
	icon = 'Dark_Blue_Scouter.dmi'
/obj/Clothing/Scouter/Dark_Green_Scouter
	icon = 'Dark_Green_Scouter.dmi'
/obj/Clothing/Scouter/Dark_Red_Scouter
	icon = 'Dark_Red_Scouter.dmi'
/obj/Clothing/Scouter/Gold_Scouter
	icon = 'Gold_Scouter.dmi'
/obj/Clothing/Scouter/Green_Scouter
	icon = 'Green_Scouter.dmi'
/obj/Clothing/Scouter/Lime_Scouter
	icon = 'Lime_Scouter.dmi'
/obj/Clothing/Scouter/Orange_Scouter
	icon = 'Orange_Scouter.dmi'
/obj/Clothing/Scouter/Pink_Scouter
	icon = 'Pink_Scouter.dmi'
/obj/Clothing/Scouter/Purple_Scouter
	icon = 'Purple_Scouter.dmi'
/obj/Clothing/Scouter/Red_Scouter
	icon = 'Red_Scouter.dmi'
/obj/Clothing/Scouter/Silver_Scouter
	icon = 'Silver_Scouter.dmi'
/obj/Clothing/Scouter/Turquoise_Scouter
	icon = 'Turquoise_Scouter.dmi'
/obj/Clothing/Scouter/White_Scouter
	icon = 'White_Scouter.dmi'
/obj/Clothing/Scouter/Yellow_Scouter
	icon = 'Yellow_Scouter.dmi'
/obj/Clothing/Underclothing/Aqua_Underclothing
	icon = 'Aqua_Underclothing.dmi'
/obj/Clothing/Underclothing/Black_Underclothing
	icon = 'Black_Underclothing.dmi'
/obj/Clothing/Underclothing/Blue_Underclothing
	icon = 'Blue_Underclothing.dmi'
/obj/Clothing/Underclothing/Dark_Blue_Underclothing
	icon = 'Dark_Blue_Underclothing.dmi'
/obj/Clothing/Underclothing/Dark_Green_Underclothing
	icon = 'Dark_Green_Underclothing.dmi'
/obj/Clothing/Underclothing/Dark_Red_Underclothing
	icon = 'Dark_Red_Underclothing.dmi'
/obj/Clothing/Underclothing/Gold_Underclothing
	icon = 'Gold_Underclothing.dmi'
/obj/Clothing/Underclothing/Green_Underclothing
	icon = 'Green_Underclothing.dmi'
/obj/Clothing/Underclothing/Lime_Underclothing
	icon = 'Lime_Underclothing.dmi'
/obj/Clothing/Underclothing/Orange_Underclothing
	icon = 'Orange_Underclothing.dmi'
/obj/Clothing/Underclothing/Pink_Underclothing
	icon = 'Pink_Underclothing.dmi'
/obj/Clothing/Underclothing/Purple_Underclothing
	icon = 'Purple_Underclothing.dmi'
/obj/Clothing/Underclothing/Red_Underclothing
	icon = 'Red_Underclothing.dmi'
/obj/Clothing/Underclothing/Silver_Underclothing
	icon = 'Silver_Underclothing.dmi'
/obj/Clothing/Underclothing/Turquoise_Underclothing
	icon = 'Turquoise_Underclothing.dmi'
/obj/Clothing/Underclothing/White_Underclothing
	icon = 'White_Underclothing.dmi'
/obj/Clothing/Underclothing/Yellow_Underclothing
	icon = 'Yellow_Underclothing.dmi'
/obj/Clothing/Vests/Aqua_Vest
	icon = 'Aqua_Vest.dmi'
/obj/Clothing/Vests/Black_Vest
	icon = 'Black_Vest.dmi'
/obj/Clothing/Vests/Blue_Vest
	icon = 'Blue_Vest.dmi'
/obj/Clothing/Vests/Dark_Blue_Vest
	icon = 'Dark_Blue_Vest.dmi'
/obj/Clothing/Vests/Dark_Green_Vest
	icon = 'Dark_Green_Vest.dmi'
/obj/Clothing/Vests/Dark_Red_Vest
	icon = 'Dark_Red_Vest.dmi'
/obj/Clothing/Vests/Gold_Vest
	icon = 'Gold_Vest.dmi'
/obj/Clothing/Vests/Green_Vest
	icon = 'Green_Vest.dmi'
/obj/Clothing/Vests/Lime_Vest
	icon = 'Lime_Vest.dmi'
/obj/Clothing/Vests/Orange_Vest
	icon = 'Orange_Vest.dmi'
/obj/Clothing/Vests/Pink_Vest
	icon = 'Pink_Vest.dmi'
/obj/Clothing/Vests/Purple_Vest
	icon = 'Purple_Vest.dmi'
/obj/Clothing/Vests/Red_Vest
	icon = 'Red_Vest.dmi'
/obj/Clothing/Vests/Silver_Vest
	icon = 'Silver_Vest.dmi'
/obj/Clothing/Vests/Turquoise_Vest
	icon = 'Turquoise_Vest.dmi'
/obj/Clothing/Vests/White_Vest
	icon = 'White_Vest.dmi'
/obj/Clothing/Vests/Yellow_Vest
	icon = 'Yellow_Vest.dmi'
/obj/Clothing/Wings/Aqua_Shenron_Wings
	icon = 'Aqua_Shenron_Wings.dmi'
/obj/Clothing/Wings/Blue_Shenron_Wings
	icon = 'Blue_Shenron_Wings.dmi'
/obj/Clothing/Wings/Dark_Blue_Shenron_Wings
	icon = 'Dark_Blue_Shenron_Wings.dmi'
/obj/Clothing/Wings/Dark_Green_Shenron_Wings
	icon = 'Dark_Green_Shenron_Wings.dmi'
/obj/Clothing/Wings/Dark_Red_Shenron_Wings
	icon = 'Dark_Red_Shenron_Wings.dmi'
/obj/Clothing/Wings/Green_Shenron_Wings
	icon = 'Green_Shenron_Wings.dmi'
/obj/Clothing/Wings/Lime_Shenron_Wings
	icon = 'Lime_Shenron_Wings.dmi'
/obj/Clothing/Wings/Orange_Shenron_Wings
	icon = 'Orange_Shenron_Wings.dmi'
/obj/Clothing/Wings/Pink_Shenron_Wings
	icon = 'Pink_Shenron_Wings.dmi'
/obj/Clothing/Wings/Purple_Shenron_Wings
	icon = 'Purple_Shenron_Wings.dmi'
/obj/Clothing/Wings/Red_Shenron_Wings
	icon = 'Red_Shenron_Wings.dmi'
/obj/Clothing/Wings/Turquoise_Shenron_Wings
	icon = 'Turquoise_Shenron_Wings.dmi'
/obj/Clothing/Wings/White_Shenron_Wings
	icon = 'White_Shenron_Wings.dmi'
/obj/Clothing/Wings/Yellow_Shenron_Wings
	icon = 'Yellow_Shenron_Wings.dmi'
/obj/Items/Crystals/ExpCrystal
	name = "Exp Crystal"
	icon_state = "Exp Crystal"
/obj/Items/Crystals/KiCrystal
	name = "Ki Crystal"
	icon_state = "Ki Crystal"
/obj/Items/Crystals/SenzuBean
	name = "Senzu Bean"
	icon_state = "Senzu"
/obj/Items/Crystals/StaminaCrystal
	name = "Stamina Crystal"
	icon_state = "Stamina Crystal"
/obj/Items/Crystals/ZenniCrystal
	name = "Zenni Crystal"
	icon_state = "Exp Crystal"
/obj/Items/Guild_Objects/Guild_Approved
	icon = 'ObjsMisc.dmi'
	icon_state = "Guild"
	var/tmp/background = "#000000"
	var/tmp/textcolor = "#FFFFFF"
	var/title = "N/A"
	var/leader
	var/list/coleaders = list()
	var/list/members = list()
	var/guild_points = 0
	var/guild_owned = 0
	var/list/guild_chat = list()
/obj/Items/Guild_Objects/Guild_Unapproved
	name = "GUILD CHARTER"
	icon = 'ObjsMisc.dmi'
	icon_state = "Guild Application"
	cost = 150000
	usable = 1
/obj/beams/Trails/BeamCannon
	icon_state = "BeamCannon"
	splash_radius = 1
	length = 20
/obj/beams/Trails/Big_Bang
	icon_state = "BigBang"
	splash_radius = 1
	length = 20
/obj/beams/Trails/Dodon_Ray
	icon_state = "Dodon Ray"
	splash_radius = 1
	length = 8
/obj/beams/Trails/Dragon_Fist
	icon_state = "Dragon Fist"
	length = 20
/obj/beams/Trails/Golden_Dragon_Fist
	icon_state = "Golden Dragon Fist"
	length = 20
/obj/beams/Trails/Kamehameha
	icon_state = "Kamehameha"
	splash_radius = 1
	length = 20
/obj/beams/Trails/KamehamehaAI
	icon_state = "Kamehameha"
	splash_radius = 1
	length = 8
/obj/beams/Trails/KiSword
	icon_state = "Ki Sword"
	layer = 5
	density = 0
	var/list/hit_mobs = list()
	splash_radius = "non"
	length = 20
	dontDelete = 1
/obj/beams/Trails/TenXKamehameha
	icon_state = "Ten X Kamehameha"
	splash_radius = 2
	length = 20
/turf/Planets/Earth/Clifs
	name = "Cliffs"
	icon = 'EarthTurfs.dmi'
	layer = 3
/turf/Planets/Earth/Clifs2
	name = "Cliffs"
	icon = 'Corrections.dmi'
	layer = 2.5
/turf/Planets/Earth/DeadZone
	icon = 'DeadZone.dmi'
/turf/Planets/Earth/Desert
	icon = 'Desert.dmi'
/turf/Planets/Earth/Environment
	name = "grass"
	icon = 'Environment.dmi'
	layer = 3.1
/turf/Planets/Earth/Floor
	icon = 'Floor.dmi'
/turf/Planets/Earth/Furniture
	icon = 'Furniture.dmi'
/turf/Planets/Earth/GohanShrine
	icon = 'GohanShrine.dmi'
/turf/Planets/Earth/Graphics
/turf/Planets/Earth/Grass
	name = "Grass"
	icon = 'EarthTurfs.dmi'
/turf/Planets/Earth/Ground
	icon = 'Ground.dmi'
/turf/Planets/Earth/Iceland
	icon = 'Turfs_Earth3.dmi'
/turf/Planets/Earth/JellyBeans
	icon = 'JellyBeans.dmi'
	layer = 3
	density = 1
/turf/Planets/Earth/KamiPalace
	icon = 'KamiPalace.dmi'
/turf/Planets/Earth/Lava
	name = "Water"
	icon = 'EarthTurfs.dmi'
	icon_state = "Lava"
/turf/Planets/Earth/Misc
	icon = 'Misc.dmi'
	layer = 3
/turf/Planets/Earth/Mountains
	icon = 'EarthTurfs2.dmi'
	layer = 3.1
	density = 1
/turf/Planets/Earth/MuscleTower
	icon = 'MuscleTower.dmi'
/turf/Planets/Earth/PilafCastle
	icon = 'PilafCastle.dmi'
/turf/Planets/Earth/SideWalk
	icon = 'Sidewalks.dmi'
/turf/Planets/Earth/Structure
	icon = 'Structure.dmi'
/turf/Planets/Earth/Trees
	icon = 'EarthTurfs.dmi'
/turf/Planets/Earth/Volcano
	icon = 'Dirt.dmi'
/turf/Planets/Earth/water
	name = "Water"
	icon = 'EarthTurfs.dmi'
	icon_state = "water"
/turf/Planets/Frieza_79_Turfs/Cliff1
	icon_state = "cliff1"
/turf/Planets/Frieza_79_Turfs/Cliff10
	icon_state = "cliff10"
/turf/Planets/Frieza_79_Turfs/Cliff11
	icon_state = "cliff11"
/turf/Planets/Frieza_79_Turfs/Cliff12
	icon_state = "cliff12"
/turf/Planets/Frieza_79_Turfs/Cliff13
	icon_state = "cliff13"
/turf/Planets/Frieza_79_Turfs/Cliff14
	icon_state = "cliff14"
/turf/Planets/Frieza_79_Turfs/Cliff15
	icon_state = "cliff15"
/turf/Planets/Frieza_79_Turfs/Cliff16
	icon_state = "cliff16"
/turf/Planets/Frieza_79_Turfs/Cliff17
	icon_state = "cliff17"
/turf/Planets/Frieza_79_Turfs/Cliff18
	icon_state = "cliff18"
/turf/Planets/Frieza_79_Turfs/Cliff19
	icon_state = "cliff19"
/turf/Planets/Frieza_79_Turfs/Cliff2
	icon_state = "cliff2"
/turf/Planets/Frieza_79_Turfs/Cliff3
	icon_state = "cliff3"
/turf/Planets/Frieza_79_Turfs/Cliff4
	icon_state = "cliff4"
/turf/Planets/Frieza_79_Turfs/Cliff5
	icon_state = "cliff5"
/turf/Planets/Frieza_79_Turfs/Cliff6
	icon_state = "cliff6"
/turf/Planets/Frieza_79_Turfs/Cliff7
	icon_state = "cliff7"
/turf/Planets/Frieza_79_Turfs/Cliff8
	icon_state = "cliff8"
/turf/Planets/Frieza_79_Turfs/Cliff9
	icon_state = "cliff9"
/turf/Planets/Frieza_79_Turfs/GrassEdge1
	icon_state = "GrassEdge1"
/turf/Planets/Frieza_79_Turfs/GrassEdge10
	icon_state = "GrassEdge10"
/turf/Planets/Frieza_79_Turfs/GrassEdge11
	icon_state = "GrassEdge11"
/turf/Planets/Frieza_79_Turfs/GrassEdge12
	icon_state = "GrassEdge12"
/turf/Planets/Frieza_79_Turfs/GrassEdge2
	icon_state = "GrassEdge2"
/turf/Planets/Frieza_79_Turfs/GrassEdge3
	icon_state = "GrassEdge3"
/turf/Planets/Frieza_79_Turfs/GrassEdge4
	icon_state = "GrassEdge4"
/turf/Planets/Frieza_79_Turfs/GrassEdge5
	icon_state = "GrassEdge5"
/turf/Planets/Frieza_79_Turfs/GrassEdge6
	icon_state = "GrassEdge6"
/turf/Planets/Frieza_79_Turfs/GrassEdge7
	icon_state = "GrassEdge7"
/turf/Planets/Frieza_79_Turfs/GrassEdge8
	icon_state = "GrassEdge8"
/turf/Planets/Frieza_79_Turfs/GrassEdge9
	icon_state = "GrassEdge9"
/turf/Planets/Frieza_79_Turfs/Rock
	icon_state = "rock"
	density = 1
/turf/Planets/Frieza_79_Turfs/Water
	name = "Water"
	icon_state = "water"
/turf/Planets/Frieza_79_Turfs/grass
	icon_state = "grass"
/turf/Planets/Namek_Turfs/Namek
	icon = 'Turfs_Namek.dmi'
/turf/Planets/Onyx/spaceplace1
	icon_state = "spaceplace1"
/turf/Planets/Onyx/spaceplace10
	icon_state = "spaceplace10"
	density = 1
/turf/Planets/Onyx/spaceplace11
	icon_state = "spaceplace12"
	density = 1
/turf/Planets/Onyx/spaceplace2
	icon_state = "spaceplace2"
	density = 1
/turf/Planets/Onyx/spaceplace3
	icon_state = "spaceplace3"
	density = 1
/turf/Planets/Onyx/spaceplace4
	icon_state = "spaceplace4"
/turf/Planets/Onyx/spaceplace5
	icon_state = "spaceplace5"
	density = 1
/turf/Planets/Onyx/spaceplace6
	icon_state = "spaceplace6"
	density = 1
/turf/Planets/Onyx/spaceplace7
	icon_state = "spaceplace7"
	density = 1
/turf/Planets/Onyx/spaceplace8
	icon_state = "spaceplace8"
	density = 1
/turf/Planets/Onyx/spaceplace9
	icon_state = "spaceplace9"
	density = 1
/turf/Planets/Other_World/airplane
	icon = 'airplane.png'
	density = 1
/turf/Planets/Other_World/clouds
	icon_state = "clouds"
	density = 1
/turf/Planets/Other_World/clouds1
	icon_state = "clouds1"
	density = 1
/turf/Planets/Other_World/clouds2
	icon_state = "clouds2"
	density = 1
/turf/Planets/Other_World/clouds3
	icon_state = "clouds3"
	density = 1
/turf/Planets/Other_World/clouds4
	icon_state = "clouds4"
	density = 1
/turf/Planets/Other_World/clouds_white
	icon_state = "clouds white"
	density = 1
/turf/Planets/Other_World/fenceleft
	icon_state = "fenceleft"
/turf/Planets/Other_World/fencelefttop
	icon_state = "fencelefttop"
/turf/Planets/Other_World/fenceleftturn
	icon_state = "fenceleftturn"
	layer = 5
/turf/Planets/Other_World/fenceleftup
	icon_state = "fenceleftup"
/turf/Planets/Other_World/fenceright
	icon_state = "fenceright"
	layer = 5
/turf/Planets/Other_World/fencerighttop
	icon_state = "fencerighttop"
/turf/Planets/Other_World/fencerightturn
	icon_state = "fencerightturn"
	layer = 5
/turf/Planets/Other_World/fencerightup
	icon_state = "fencerightup"
/turf/Planets/Other_World/fencerightupper
	icon_state = "fencerightupper"
/turf/Planets/Other_World/floor
	icon_state = "floor"
/turf/Planets/Other_World/kingyemma
	icon = 'yemma.dmi'
	density = 1
/turf/Planets/Other_World/kkoutline1
	icon_state = "kkoutline1"
/turf/Planets/Other_World/kkoutline2
	icon_state = "kkoutline2"
/turf/Planets/Other_World/kkoutline3
	icon_state = "kkoutline3"
/turf/Planets/Other_World/kkoutline4
	icon_state = "kkoutline4"
/turf/Planets/Other_World/kkoutline5
	icon_state = "kkoutline5"
/turf/Planets/Other_World/kkoutline6
	icon_state = "kkoutline6"
/turf/Planets/Other_World/kkoutline7
	icon_state = "kkoutline7"
/turf/Planets/Other_World/kkoutline8
	icon_state = "kkoutline8"
/turf/Planets/Other_World/kkpath
	icon_state = "kkpath"
/turf/Planets/Other_World/roof
	icon_state = "roof"
	layer = 5
/turf/Planets/Other_World/sbottom
	icon_state = "sbottom"
/turf/Planets/Other_World/sebottom
	icon_state = "sebottom"
/turf/Planets/Other_World/sefloor
	icon_state = "sefloor"
/turf/Planets/Other_World/sfloor
	icon_state = "sfloor"
/turf/Planets/Other_World/snake
/turf/Planets/Other_World/stairs
	icon_state = "stairs"
/turf/Planets/Other_World/sw1
	icon_state = "sw1"
/turf/Planets/Other_World/sw1_layered
	icon_state = "sw1"
	layer = 6
/turf/Planets/Other_World/sw2
	icon_state = "sw2"
	density = 1
/turf/Planets/Other_World/sw3
	icon_state = "sw3"
	density = 1
/turf/Planets/Other_World/sw4
	icon_state = "sw4"
	density = 1
/turf/Planets/Other_World/swbot1
	icon_state = "swbot1"
/turf/Planets/Other_World/swbot2
	icon_state = "swbot2"
	density = 1
/turf/Planets/Other_World/swbot3
	icon_state = "swbot3"
/turf/Planets/Other_World/swbottom
	icon_state = "swbottom"
/turf/Planets/Other_World/swfloor
	icon_state = "swfloor"
/turf/Planets/Other_World/swpath
	icon_state = "swpath"
/turf/Planets/Other_World/yemmafloor
	icon_state = "yemmafloor"
/turf/Planets/Space/aura1
	icon_state = "aura1"
/turf/Planets/Space/aura2
	icon_state = "aura2"
/turf/Planets/Space/aura3
	icon_state = "aura3"
/turf/Planets/Space/ship
	icon_state = "ship"
/turf/Planets/Turf_Yardrat/grass
	name = "Grass"
	icon_state = "grass"
/turf/Planets/Turf_Yardrat/grasspath1
	icon_state = "grasspath1"
/turf/Planets/Turf_Yardrat/grasspath10
	icon_state = "grasspath10"
/turf/Planets/Turf_Yardrat/grasspath11
	icon_state = "grasspath11"
/turf/Planets/Turf_Yardrat/grasspath12
	icon_state = "grasspath12"
/turf/Planets/Turf_Yardrat/grasspath13
	icon_state = "grasspath13"
/turf/Planets/Turf_Yardrat/grasspath14
	icon_state = "grasspath14"
/turf/Planets/Turf_Yardrat/grasspath15
	icon_state = "grasspath15"
/turf/Planets/Turf_Yardrat/grasspath16
	icon_state = "grasspath16"
/turf/Planets/Turf_Yardrat/grasspath17
	icon_state = "grasspath17"
/turf/Planets/Turf_Yardrat/grasspath18
	icon_state = "grasspath18"
/turf/Planets/Turf_Yardrat/grasspath19
	icon_state = "grasspath19"
/turf/Planets/Turf_Yardrat/grasspath2
	icon_state = "grasspath2"
/turf/Planets/Turf_Yardrat/grasspath3
	icon_state = "grasspath3"
/turf/Planets/Turf_Yardrat/grasspath4
	icon_state = "grasspath4"
/turf/Planets/Turf_Yardrat/grasspath5
	icon_state = "grasspath5"
/turf/Planets/Turf_Yardrat/grasspath6
	icon_state = "grasspath6"
/turf/Planets/Turf_Yardrat/grasspath7
	icon_state = "grasspath7"
/turf/Planets/Turf_Yardrat/grasspath8
	icon_state = "grasspath8"
/turf/Planets/Turf_Yardrat/grasspath9
	icon_state = "grasspath9"
/turf/Planets/Turf_Yardrat/water
	name = "Water"
	icon_state = "water"
/turf/Planets/Turfs_M2/Gen1Off
	icon_state = "Gen-1-Off"
	density = 1
/turf/Planets/Turfs_M2/Gen1On
	icon_state = "Gen-1-On"
	density = 1
/turf/Planets/Turfs_M2/Gen2Off
	icon_state = "Gen-2-Off"
/turf/Planets/Turfs_M2/Gen2On
	icon_state = "Gen-2-On"
	density = 1
/turf/Planets/Turfs_M2/Gen3Off
	icon_state = "Gen-3-Off"
	density = 1
/turf/Planets/Turfs_M2/Gen3On
	icon_state = "Gen-3-On"
	density = 1
/turf/Planets/Turfs_M2/door
	icon_state = "door"
/turf/Planets/Turfs_M2/floor1
	icon_state = "floor1"
/turf/Planets/Turfs_M2/floor2
	icon_state = "floor2"
/turf/Planets/Turfs_M2/floor3
	icon_state = "floor3"
/turf/Planets/Turfs_M2/floor4
	icon_state = "floor4"
/turf/Planets/Turfs_M2/grass
	icon_state = "grass"
/turf/Planets/Turfs_M2/grassedge1
	icon_state = "GrassEdge1"
/turf/Planets/Turfs_M2/grassedge10
	icon_state = "GrassEdge10"
/turf/Planets/Turfs_M2/grassedge11
	icon_state = "GrassEdge11"
/turf/Planets/Turfs_M2/grassedge12
	icon_state = "GrassEdge12"
/turf/Planets/Turfs_M2/grassedge2
	icon_state = "GrassEdge2"
/turf/Planets/Turfs_M2/grassedge3
	icon_state = "GrassEdge3"
/turf/Planets/Turfs_M2/grassedge4
	icon_state = "GrassEdge4"
/turf/Planets/Turfs_M2/grassedge5
	icon_state = "GrassEdge5"
/turf/Planets/Turfs_M2/grassedge6
	icon_state = "GrassEdge6"
/turf/Planets/Turfs_M2/grassedge7
	icon_state = "GrassEdge7"
/turf/Planets/Turfs_M2/grassedge8
	icon_state = "GrassEdge8"
/turf/Planets/Turfs_M2/grassedge9
	icon_state = "GrassEdge9"
/turf/Planets/Turfs_M2/metal1
	icon_state = "metal1"
/turf/Planets/Turfs_M2/metal2
	icon_state = "metal2"
/turf/Planets/Turfs_M2/metal3
	icon_state = "metal3"
/turf/Planets/Turfs_M2/metaltree1
	icon_state = "metaltree1"
	density = 1
/turf/Planets/Turfs_M2/metaltree2
	icon_state = "metaltree2"
	density = 1
/turf/Planets/Turfs_M2/metaltree3
	icon_state = "metaltree3"
	layer = 5
/turf/Planets/Turfs_M2/normaltree1
	icon_state = "normaltree1"
	density = 1
/turf/Planets/Turfs_M2/normaltree2
	icon_state = "normaltree2"
	density = 1
/turf/Planets/Turfs_M2/normaltree3
	icon_state = "normaltree3"
	layer = 5
/turf/Planets/Turfs_M2/partmetaltree3
	icon_state = "partmetaltree3"
	layer = 5
/turf/Planets/Turfs_M2/pipe
	icon_state = "pipe"
	density = 1
/turf/Planets/Turfs_M2/roof1
	icon_state = "roof1"
	density = 1
/turf/Planets/Turfs_M2/table1
	icon_state = "table1"
	density = 1
/turf/Planets/Turfs_M2/table2
	icon_state = "table2"
	density = 1
/turf/Planets/Turfs_M2/table3
	icon_state = "table3"
	density = 1
/turf/Planets/Turfs_M2/tank1
	icon_state = "tank1"
	density = 1
/turf/Planets/Turfs_M2/tank2
	icon_state = "tank2"
	density = 1
/turf/Planets/Turfs_M2/wall1
	icon_state = "wall1"
	density = 1
/turf/Planets/Turfs_M2/wall1a
	icon_state = "wall1a"
	density = 1
/turf/Planets/Turfs_M2/wall1b
	icon_state = "wall1b"
	density = 1
/turf/Planets/Turfs_M2/wall2
	icon_state = "wall2"
	density = 1
/turf/Planets/Turfs_M2/wall2a
	icon_state = "wall2a"
	density = 1
/turf/Planets/Turfs_M2/wall2b
	icon_state = "wall2b"
	density = 1
/turf/Planets/Vegeta_Turfs/Cliff1
	icon_state = "cliff1"
/turf/Planets/Vegeta_Turfs/Cliff10
	icon_state = "cliff10"
/turf/Planets/Vegeta_Turfs/Cliff11
	icon_state = "cliff11"
/turf/Planets/Vegeta_Turfs/Cliff12
	icon_state = "cliff12"
/turf/Planets/Vegeta_Turfs/Cliff13
	icon_state = "cliff13"
/turf/Planets/Vegeta_Turfs/Cliff14
	icon_state = "cliff14"
/turf/Planets/Vegeta_Turfs/Cliff15
	icon_state = "cliff15"
/turf/Planets/Vegeta_Turfs/Cliff16
	icon_state = "cliff16"
/turf/Planets/Vegeta_Turfs/Cliff17
	icon_state = "cliff17"
/turf/Planets/Vegeta_Turfs/Cliff18
	icon_state = "cliff18"
/turf/Planets/Vegeta_Turfs/Cliff19
	icon_state = "cliff19"
/turf/Planets/Vegeta_Turfs/Cliff2
	icon_state = "cliff2"
/turf/Planets/Vegeta_Turfs/Cliff3
	icon_state = "cliff3"
/turf/Planets/Vegeta_Turfs/Cliff4
	icon_state = "cliff4"
/turf/Planets/Vegeta_Turfs/Cliff5
	icon_state = "cliff5"
/turf/Planets/Vegeta_Turfs/Cliff6
	icon_state = "cliff6"
/turf/Planets/Vegeta_Turfs/Cliff7
	icon_state = "cliff7"
/turf/Planets/Vegeta_Turfs/Cliff8
	icon_state = "cliff8"
/turf/Planets/Vegeta_Turfs/Cliff9
	icon_state = "cliff9"
/turf/Planets/Vegeta_Turfs/grass
	icon_state = "grass"
/turf/Planets/Vegeta_Turfs/water
	name = "Water"
	icon_state = "water"
/turf/Warps/Earth/EnterArena
/turf/Warps/Earth/EnterBabaHouse
/turf/Warps/Earth/EnterBabidi
/turf/Warps/Earth/EnterBank
/turf/Warps/Earth/EnterBuuHouse
/turf/Warps/Earth/EnterCapsuleCorp
/turf/Warps/Earth/EnterCasino1
/turf/Warps/Earth/EnterCasino2
/turf/Warps/Earth/EnterCave
/turf/Warps/Earth/EnterDabura
/turf/Warps/Earth/EnterDeadZone
/turf/Warps/Earth/EnterDevilMan
/turf/Warps/Earth/EnterDraculaMan
/turf/Warps/Earth/EnterGeroLab
/turf/Warps/Earth/EnterGohanShrine
/turf/Warps/Earth/EnterGokuHouse
/turf/Warps/Earth/EnterGuildBase
/turf/Warps/Earth/EnterHospital
/turf/Warps/Earth/EnterIceCave1
/turf/Warps/Earth/EnterIceCave2
/turf/Warps/Earth/EnterInvisibleMan
/turf/Warps/Earth/EnterMummyMan
/turf/Warps/Earth/EnterMuscleTower1
/turf/Warps/Earth/EnterMuscleTower2
/turf/Warps/Earth/EnterMuscleTower3
/turf/Warps/Earth/EnterOnyx
/turf/Warps/Earth/EnterPilaf
/turf/Warps/Earth/EnterPuiPui
/turf/Warps/Earth/EnterRRBase1
/turf/Warps/Earth/EnterRRBase2
/turf/Warps/Earth/EnterRRHouse1
/turf/Warps/Earth/EnterRRHouse2
/turf/Warps/Earth/EnterRRHouse3
/turf/Warps/Earth/EnterRRHouse4
/turf/Warps/Earth/EnterRRHouse5
/turf/Warps/Earth/EnterVolcano
/turf/Warps/Earth/EnterYakon
/turf/Warps/Earth/EnterZmart1
/turf/Warps/Earth/EnterZmart2
/turf/Warps/Earth/ExitArena
/turf/Warps/Earth/ExitBabaHouse
/turf/Warps/Earth/ExitBabidi
/turf/Warps/Earth/ExitBank
/turf/Warps/Earth/ExitBuuHouse
/turf/Warps/Earth/ExitCapsuleCorp
/turf/Warps/Earth/ExitCasino1
/turf/Warps/Earth/ExitCasino2
/turf/Warps/Earth/ExitCave
/turf/Warps/Earth/ExitDabura
/turf/Warps/Earth/ExitDeadZone
/turf/Warps/Earth/ExitDevilMan
/turf/Warps/Earth/ExitDraculaMan
/turf/Warps/Earth/ExitGeroLab
/turf/Warps/Earth/ExitGohanShrine
/turf/Warps/Earth/ExitGokuHouse
/turf/Warps/Earth/ExitGuildBase
/turf/Warps/Earth/ExitHospital
/turf/Warps/Earth/ExitIceCave1
/turf/Warps/Earth/ExitIceCave2
/turf/Warps/Earth/ExitInvisibleMan
/turf/Warps/Earth/ExitMummyMan
/turf/Warps/Earth/ExitMuscleTower1
/turf/Warps/Earth/ExitMuscleTower2
/turf/Warps/Earth/ExitMuscleTower3
/turf/Warps/Earth/ExitOnyx
/turf/Warps/Earth/ExitPilaf
/turf/Warps/Earth/ExitPuiPui
/turf/Warps/Earth/ExitRRBase1
/turf/Warps/Earth/ExitRRBase2
/turf/Warps/Earth/ExitRRHouse1
/turf/Warps/Earth/ExitRRHouse2
/turf/Warps/Earth/ExitRRHouse3
/turf/Warps/Earth/ExitRRHouse4
/turf/Warps/Earth/ExitRRHouse5
/turf/Warps/Earth/ExitVolcano
/turf/Warps/Earth/ExitYakon
/turf/Warps/Earth/ExitZmart1
/turf/Warps/Earth/ExitZmart2
/turf/Warps/Frieza79/EnterCooler
/turf/Warps/Frieza79/ExitCooler
/turf/Warps/Kaioshin/EnterJanemba
/turf/Warps/Kaioshin/ExitJanemba
/turf/Warps/M2/EnterCyberFactory
/turf/Warps/M2/ExitCyberFactory
/turf/Warps/Namek/EnterFriezaShip
/turf/Warps/Namek/EnterNamekTemple
/turf/Warps/Namek/ExitFriezaShip
/turf/Warps/Namek/ExitNamekTemple
/turf/Warps/Vegeta/EnterAncientCave
/turf/Warps/Vegeta/EnterSaiyanBase
/turf/Warps/Vegeta/ExitAncientCave
/turf/Warps/Vegeta/ExitSaiyanBase
/turf/Warps/otherWorld/EnterKingKai
/turf/Planets/Earth/Clifs/cliff1
	icon_state = "cliff1"
/turf/Planets/Earth/Clifs/cliff10
	icon_state = "cliff10"
/turf/Planets/Earth/Clifs/cliff11
	icon_state = "cliff11"
/turf/Planets/Earth/Clifs/cliff12
	icon_state = "cliff12"
/turf/Planets/Earth/Clifs/cliff13
	icon_state = "cliff13"
/turf/Planets/Earth/Clifs/cliff14
	icon_state = "cliff14"
/turf/Planets/Earth/Clifs/cliff15
	icon_state = "cliff15"
/turf/Planets/Earth/Clifs/cliff16
	icon_state = "cliff16"
/turf/Planets/Earth/Clifs/cliff17
	icon_state = "cliff17"
/turf/Planets/Earth/Clifs/cliff18
	icon_state = "cliff18"
/turf/Planets/Earth/Clifs/cliff19
	icon_state = "cliff19"
/turf/Planets/Earth/Clifs/cliff2
	icon_state = "cliff2"
/turf/Planets/Earth/Clifs/cliff20
	icon_state = "cliff20"
/turf/Planets/Earth/Clifs/cliff21
	icon_state = "cliff21"
/turf/Planets/Earth/Clifs/cliff22
	icon_state = "cliff22"
/turf/Planets/Earth/Clifs/cliff3
	icon_state = "cliff3"
/turf/Planets/Earth/Clifs/cliff4
	icon_state = "cliff4"
/turf/Planets/Earth/Clifs/cliff5
	icon_state = "cliff5"
/turf/Planets/Earth/Clifs/cliff6
	icon_state = "cliff6"
/turf/Planets/Earth/Clifs/cliff7
	icon_state = "cliff7"
/turf/Planets/Earth/Clifs/cliff8
	icon_state = "cliff8"
/turf/Planets/Earth/Clifs/cliff9
	icon_state = "cliff9"
/turf/Planets/Earth/Clifs2/cliffbottomleft
	icon_state = "cliffbottomleft"
/turf/Planets/Earth/Clifs2/cliffbottommiddle
	icon_state = "cliffbottommiddle"
/turf/Planets/Earth/Clifs2/cliffbottomright
	icon_state = "cliffbottomright"
/turf/Planets/Earth/Clifs2/cliffleft
	icon_state = "cliffleft"
/turf/Planets/Earth/Clifs2/cliffmiddle
	icon_state = "cliffmiddle"
/turf/Planets/Earth/Clifs2/cliffright
	icon_state = "cliffright"
/turf/Planets/Earth/Clifs2/clifftopleft
	icon_state = "clifftopleft"
/turf/Planets/Earth/Clifs2/clifftopmiddle
	icon_state = "clifftopmiddle"
/turf/Planets/Earth/Clifs2/clifftopright
	icon_state = "clifftopright"
/turf/Planets/Earth/Clifs2/islandcliffbottomleft
	icon_state = "islandcliffbottomleft"
/turf/Planets/Earth/Clifs2/islandcliffbottommiddle
	icon_state = "islandcliffbottommiddle"
/turf/Planets/Earth/Clifs2/islandcliffbottomright
	icon_state = "islandcliffbottomright"
/turf/Planets/Earth/Clifs2/islandcliffleft
	icon_state = "islandcliffleft"
/turf/Planets/Earth/Clifs2/islandcliffleft_thin
	icon_state = "islandcliffleft_thin"
/turf/Planets/Earth/Clifs2/islandcliffright
	icon_state = "islandcliffright"
/turf/Planets/Earth/Clifs2/islandcliffright_thin
	icon_state = "islandcliffright_thin"
/turf/Planets/Earth/Clifs2/islandclifftopleft
	icon_state = "islandclifftopleft"
/turf/Planets/Earth/Clifs2/islandclifftopleft_thick
	icon_state = "islandclifftopleft_thick"
/turf/Planets/Earth/Clifs2/islandclifftopmiddle
	icon_state = "islandclifftopmiddle"
/turf/Planets/Earth/Clifs2/islandclifftopmiddle_thick
	icon_state = "islandclifftopmiddle_thick"
/turf/Planets/Earth/Clifs2/islandclifftopright
	icon_state = "islandclifftopright"
/turf/Planets/Earth/Clifs2/islandclifftopright_thick
	icon_state = "islandclifftopright_thick"
/turf/Planets/Earth/DeadZone/clouds
	icon_state = "clouds"
/turf/Planets/Earth/DeadZone/gate
	icon_state = "gate"
	layer = 3
/turf/Planets/Earth/DeadZone/path1
	icon_state = "path1"
/turf/Planets/Earth/DeadZone/path2
	icon_state = "path2"
/turf/Planets/Earth/Desert/Desert
	icon_state = "Desert"
/turf/Planets/Earth/Desert/Desert10
	icon_state = "Desert10"
/turf/Planets/Earth/Desert/Desert11
	icon_state = "Desert11"
/turf/Planets/Earth/Desert/Desert12
	icon_state = "Desert12"
/turf/Planets/Earth/Desert/Desert13
	icon_state = "Desert13"
/turf/Planets/Earth/Desert/Desert2
	icon_state = "Desert2"
/turf/Planets/Earth/Desert/Desert3
	icon_state = "Desert3"
/turf/Planets/Earth/Desert/Desert4
	icon_state = "Desert4"
/turf/Planets/Earth/Desert/Desert5
	icon_state = "Desert5"
/turf/Planets/Earth/Desert/Desert6
	icon_state = "Desert6"
/turf/Planets/Earth/Desert/Desert7
	icon_state = "Desert7"
/turf/Planets/Earth/Desert/Desert8
	icon_state = "Desert8"
/turf/Planets/Earth/Desert/Desert9
	icon_state = "Desert9"
/turf/Planets/Earth/Desert/Dirt
	icon = 'EarthTurfs.dmi'
	icon_state = "Dirt"
/turf/Planets/Earth/Desert/Dirt2
	icon = 'EarthTurfs.dmi'
	icon_state = "Dirt2"
/turf/Planets/Earth/Environment/bush1
	icon_state = "bush1"
	density = 1
/turf/Planets/Earth/Environment/cactus1
	icon_state = "cactus1"
	density = 1
/turf/Planets/Earth/Environment/cactus2
	icon_state = "cactus2"
	density = 1
/turf/Planets/Earth/Environment/flower4
	icon_state = "flower4"
/turf/Planets/Earth/Environment/mountain
	icon_state = "mountain"
	density = 1
/turf/Planets/Earth/Environment/plant1
	icon_state = "plant1"
/turf/Planets/Earth/Environment/plant2
	icon_state = "plant2"
/turf/Planets/Earth/Environment/plant3
	icon_state = "plant3"
/turf/Planets/Earth/Environment/plant4
	icon_state = "plant4"
/turf/Planets/Earth/Environment/plant5
	icon_state = "plant5"
/turf/Planets/Earth/Environment/plant6
	icon_state = "plant6"
/turf/Planets/Earth/Environment/plant7
	icon_state = "plant7"
/turf/Planets/Earth/Environment/plant8
	icon_state = "plant8"
/turf/Planets/Earth/Environment/rock1
	icon_state = "rock1"
	density = 1
/turf/Planets/Earth/Environment/rock2
	icon_state = "rock2"
	density = 1
/turf/Planets/Earth/Environment/rock3
	icon_state = "rock3"
	density = 1
/turf/Planets/Earth/Environment/rock4
	icon_state = "rock4"
	density = 1
/turf/Planets/Earth/Environment/rock5
	icon_state = "rock5"
	density = 1
/turf/Planets/Earth/Environment/rock6
	icon_state = "rock6"
	density = 1
/turf/Planets/Earth/Environment/rock7
	icon_state = "rock7"
	density = 1
/turf/Planets/Earth/Environment/rock8
	icon_state = "rock8"
	density = 1
/turf/Planets/Earth/Environment/rockpath
	icon_state = "rockpath"
/turf/Planets/Earth/Floor/bridge1
	icon_state = "bridge1"
/turf/Planets/Earth/Floor/bridge2
	icon_state = "bridge2"
/turf/Planets/Earth/Floor/cesta
	name = "road"
	icon_state = "cesta"
/turf/Planets/Earth/Floor/cesta1
	name = "road"
	icon_state = "cesta1"
/turf/Planets/Earth/Floor/cesta2
	name = "road"
	icon_state = "cesta2"
/turf/Planets/Earth/Floor/cesta3
	name = "road"
	icon_state = "cesta3"
/turf/Planets/Earth/Floor/cesta4
	icon_state = "cesta4"
	layer = 5
/turf/Planets/Earth/Floor/cesta5
	icon_state = "cesta5"
	density = 1
/turf/Planets/Earth/Floor/cesta6
	icon_state = "cesta6"
	layer = 5
/turf/Planets/Earth/Floor/cesta7
	name = "road"
	icon_state = "cesta7"
/turf/Planets/Earth/Floor/cesta8
	name = "road"
	icon_state = "cesta8"
/turf/Planets/Earth/Floor/floor1
	icon_state = "floor1"
/turf/Planets/Earth/Floor/floor10
	icon_state = "floor10"
/turf/Planets/Earth/Floor/floor11
	icon_state = "floor11"
/turf/Planets/Earth/Floor/floor12
	icon_state = "floor12"
/turf/Planets/Earth/Floor/floor13
	icon_state = "floor13"
/turf/Planets/Earth/Floor/floor14
	icon_state = "floor14"
/turf/Planets/Earth/Floor/floor2
	icon_state = "floor2"
/turf/Planets/Earth/Floor/floor3
	icon_state = "floor3"
/turf/Planets/Earth/Floor/floor3b
	icon_state = "floor3b"
/turf/Planets/Earth/Floor/floor3c
	icon_state = "floor3c"
/turf/Planets/Earth/Floor/floor3d
	icon_state = "floor3d"
/turf/Planets/Earth/Floor/floor3e
	icon_state = "floor3e"
/turf/Planets/Earth/Floor/floor4
	icon_state = "floor4"
/turf/Planets/Earth/Floor/floor5
	icon_state = "floor5"
/turf/Planets/Earth/Floor/floor6
	icon_state = "floor6"
/turf/Planets/Earth/Floor/floor7
	icon_state = "floor7"
/turf/Planets/Earth/Floor/floor8
	icon_state = "floor8"
/turf/Planets/Earth/Floor/floor9
	icon_state = "floor9"
/turf/Planets/Earth/Furniture/bedbottom
	icon_state = "bedbottom"
	density = 1
/turf/Planets/Earth/Furniture/bedtop
	icon_state = "bedtop"
/turf/Planets/Earth/Furniture/bench1_bottom_left
	icon_state = "bench1_bottom_left"
/turf/Planets/Earth/Furniture/bench1_bottom_right
	icon_state = "bench1_bottom_right"
/turf/Planets/Earth/Furniture/bench1_top_left
	icon_state = "bench1_top_left"
/turf/Planets/Earth/Furniture/bench1_top_right
	icon_state = "bench1_top_right"
/turf/Planets/Earth/Furniture/bench2_left
	icon_state = "bench2_left"
	layer = 5
/turf/Planets/Earth/Furniture/bench2_right
	icon_state = "bench2_right"
	layer = 5
/turf/Planets/Earth/Furniture/blast
	icon_state = "blast"
	density = 1
/turf/Planets/Earth/Furniture/bookshelf_bottom
	icon_state = "bookshelf_bottom"
	density = 1
/turf/Planets/Earth/Furniture/bookshelf_top
	icon_state = "bookshelf_top"
	density = 1
/turf/Planets/Earth/Furniture/carpet1
	icon_state = "carpet1"
/turf/Planets/Earth/Furniture/carpet2
	icon_state = "carpet2"
/turf/Planets/Earth/Furniture/closet1
	icon_state = "closet1"
	density = 1
/turf/Planets/Earth/Furniture/closet2
	icon_state = "closet2"
	density = 1
/turf/Planets/Earth/Furniture/closet3
	icon_state = "closet3"
	density = 1
/turf/Planets/Earth/Furniture/closet4
	icon_state = "closet4"
	density = 1
/turf/Planets/Earth/Furniture/firdge2
	icon_state = "firdge2"
	density = 1
/turf/Planets/Earth/Furniture/fridge1
	icon_state = "fridge1"
	density = 1
/turf/Planets/Earth/Furniture/furniture42
	icon_state = "furniture42"
/turf/Planets/Earth/Furniture/lawnchair_bottom
	icon_state = "lawnchair_bottom"
/turf/Planets/Earth/Furniture/lawnchair_top
	icon_state = "lawnchair_top"
/turf/Planets/Earth/Furniture/light
	icon_state = "light"
	density = 1
/turf/Planets/Earth/Furniture/mic
	icon_state = "mic"
	density = 1
/turf/Planets/Earth/Furniture/pic1
	icon_state = "pic1"
	density = 1
/turf/Planets/Earth/Furniture/pic2
	icon_state = "pic2"
	density = 1
/turf/Planets/Earth/Furniture/pic3
	icon_state = "pic3"
	density = 1
/turf/Planets/Earth/Furniture/pot
	icon_state = "pot"
	density = 1
/turf/Planets/Earth/Furniture/randomobj1
	icon_state = "randomobj1"
/turf/Planets/Earth/Furniture/s1
	icon_state = "s1"
	density = 1
/turf/Planets/Earth/Furniture/s2
	icon_state = "s2"
	density = 1
/turf/Planets/Earth/Furniture/s3
	icon_state = "s3"
	density = 1
/turf/Planets/Earth/Furniture/s4
	icon_state = "s4"
	density = 1
/turf/Planets/Earth/Furniture/s5
	icon_state = "s5"
	density = 1
/turf/Planets/Earth/Furniture/sofa1left
	icon_state = "sofa1left"
/turf/Planets/Earth/Furniture/sofa1middle
	icon_state = "sofa1middle"
/turf/Planets/Earth/Furniture/sofa1right
	icon_state = "sofa1right"
/turf/Planets/Earth/Furniture/sofa2left
	icon_state = "sofa2left"
/turf/Planets/Earth/Furniture/sofa2middle
	icon_state = "sofa2middle"
/turf/Planets/Earth/Furniture/sofa2right
	icon_state = "sofa2right"
/turf/Planets/Earth/Furniture/stol
	icon_state = "chair"
/turf/Planets/Earth/Furniture/tableleft
	icon_state = "tableleft"
	density = 1
/turf/Planets/Earth/Furniture/tablemiddle
	icon_state = "tablemiddle"
	density = 1
/turf/Planets/Earth/Furniture/tableright
	icon_state = "tableright"
	density = 1
/turf/Planets/Earth/Furniture/tv
	icon_state = "tv"
	density = 1
/turf/Planets/Earth/Furniture/zvocnik
	icon_state = "zvocnik"
	density = 1
/turf/Planets/Earth/GohanShrine/shrine1
	icon_state = "shrine1"
/turf/Planets/Earth/GohanShrine/shrine2
	icon_state = "shrine2"
	density = 1
/turf/Planets/Earth/GohanShrine/shrineroof1
	icon_state = "shrineroof1"
/turf/Planets/Earth/GohanShrine/shrineroof10
	icon_state = "shrineroof10"
/turf/Planets/Earth/GohanShrine/shrineroof11
	icon_state = "shrineroof11"
/turf/Planets/Earth/GohanShrine/shrineroof2
	icon_state = "shrineroof2"
/turf/Planets/Earth/GohanShrine/shrineroof3
	icon_state = "shrineroof3"
/turf/Planets/Earth/GohanShrine/shrineroof4
	icon_state = "shrineroof4"
/turf/Planets/Earth/GohanShrine/shrineroof5
	icon_state = "shrineroof5"
/turf/Planets/Earth/GohanShrine/shrineroof6
	icon_state = "shrineroof6"
/turf/Planets/Earth/GohanShrine/shrineroof7
	icon_state = "shrineroof7"
/turf/Planets/Earth/GohanShrine/shrineroof8
	icon_state = "shrineroof8"
/turf/Planets/Earth/GohanShrine/shrineroof9
	icon_state = "shrineroof9"
/turf/Planets/Earth/Graphics/Arena
	icon = 'Arena.png'
/turf/Planets/Earth/Graphics/Babas
	icon = 'Babas.png'
/turf/Planets/Earth/Graphics/BuuEgg
	icon = 'BuuEgg.dmi'
	layer = 5
/turf/Planets/Earth/Graphics/Casino_Sign
	icon = 'Casino.png'
/turf/Planets/Earth/Graphics/House
	icon = 'house.png'
/turf/Planets/Earth/Graphics/LargeCrater
	icon = 'LargeCrater.PNG'
/turf/Planets/Earth/Graphics/MuscleTowerWindow
	icon = 'MuscleTowerWindow.dmi'
	layer = 5
/turf/Planets/Earth/Graphics/Muscle_Tower
	icon = 'muscletower.png'
/turf/Planets/Earth/Graphics/Namek_House_1
	icon = 'NamekHouse1.png'
/turf/Planets/Earth/Graphics/Namek_House_2
	icon = 'NamekHouse2.png'
/turf/Planets/Earth/Graphics/Shrine
	icon = 'shrine.png'
/turf/Planets/Earth/Graphics/SpaceBackground
	icon = 'SpaceBackground.dmi'
	layer = 6
/turf/Planets/Earth/Graphics/Teleporter
	icon = 'Teleporter.dmi'
/turf/Planets/Earth/Graphics/Zmart_Sign
	icon = 'zmart.png'
/turf/Planets/Earth/Graphics/arenabattle
	icon = 'arenabattle.dmi'
/turf/Planets/Earth/Graphics/buuhouse
	icon = 'buuhouse.png'
/turf/Planets/Earth/Graphics/friezaship
	icon = 'friezaship.png'
/turf/Planets/Earth/Graphics/gokuhouse
	icon = 'gokuhouse.png'
	layer = 3
/turf/Planets/Earth/Graphics/grandkai
	icon = 'grandkai.png'
	layer = 3
/turf/Planets/Earth/Graphics/kamipalace
	icon = 'kamipalace.png'
	layer = 3
/turf/Planets/Earth/Graphics/korinfloor
	icon = 'korinfloor.png'
/turf/Planets/Earth/Graphics/palacefloor
	icon = 'palacefloor.png'
/turf/Planets/Earth/Graphics/porunga
	icon = 'porungaa.png'
/turf/Planets/Earth/Graphics/roshihouse
	icon = 'roshihouse.png'
	layer = 3
/turf/Planets/Earth/Graphics/shenron
	icon = 'shenronn.png'
/turf/Planets/Earth/Graphics/zmart
	icon = 'zmart.png'
/turf/Planets/Earth/Grass/Blastable
	name = "Grass"
	layer = 3
/turf/Planets/Earth/Grass/Walkable
	name = "Grass"
	layer = 3
/turf/Planets/Earth/Grass/grass
	name = "Grass"
	icon_state = "grass"
/turf/Planets/Earth/Grass/grass1
	name = "Grass"
	icon_state = "grass1"
/turf/Planets/Earth/Grass/grass2
	name = "Grass"
	icon_state = "grass2"
/turf/Planets/Earth/Grass/grass3
	name = "Grass"
	icon_state = "grass3"
/turf/Planets/Earth/Grass/grass4
	name = "Grass"
	icon_state = "grass4"
/turf/Planets/Earth/Ground/clifffloor
	icon_state = "clifffloor"
	layer = 2.1
/turf/Planets/Earth/Ground/clifffloor2
	icon_state = "clifffloor2"
/turf/Planets/Earth/Ground/dirt2
	icon_state = "dirt2"
/turf/Planets/Earth/Ground/dustyroad
	icon_state = "dustyroad"
/turf/Planets/Earth/Ground/gravel
	icon_state = "gravel"
/turf/Planets/Earth/Ground/rockyroad
	icon_state = "rockyroad"
/turf/Planets/Earth/Ground/rockyroad2
	icon_state = "rockyroad2"
/turf/Planets/Earth/Ground/sand
	icon_state = "sand"
/turf/Planets/Earth/Ground/sand2
	icon_state = "sand2"
/turf/Planets/Earth/Iceland/Blast
/turf/Planets/Earth/Iceland/Cliffs
	icon = 'EarthTurfs3.dmi'
/turf/Planets/Earth/Iceland/bush
	icon_state = "bush"
	density = 1
/turf/Planets/Earth/Iceland/ice
	icon_state = "ice"
/turf/Planets/Earth/Iceland/snow
	icon_state = "snow"
/turf/Planets/Earth/Iceland/snowlog
	icon_state = "snowlog"
	density = 1
/turf/Planets/Earth/Iceland/snowpath1
	icon_state = "snowpath1"
/turf/Planets/Earth/Iceland/snowpath2
	icon_state = "snowpath2"
/turf/Planets/Earth/Iceland/snowpath3
	icon_state = "snowpath3"
/turf/Planets/Earth/Iceland/snowpath4
	icon_state = "snowpath4"
/turf/Planets/Earth/Iceland/snowpath5
	icon_state = "snowpath5"
/turf/Planets/Earth/Iceland/snowpath6
	icon_state = "snowpath6"
/turf/Planets/Earth/Iceland/snowpath7
	icon_state = "snowpath7"
/turf/Planets/Earth/Iceland/snowpath8
	icon_state = "snowpath8"
/turf/Planets/Earth/Iceland/snowrock
	icon_state = "snowrock"
	density = 1
/turf/Planets/Earth/Iceland/snowtree1bottomleft
	icon_state = "snowtree1bottomleft"
	density = 1
/turf/Planets/Earth/Iceland/snowtree1bottomright
	icon_state = "snowtree1bottomright"
	density = 1
/turf/Planets/Earth/Iceland/snowtree1topleft
	icon_state = "snowtree1topleft"
	layer = 5
/turf/Planets/Earth/Iceland/snowtree1topright
	icon_state = "snowtree1topright"
	layer = 5
/turf/Planets/Earth/Iceland/wellbottomleft
	icon_state = "wellbottomleft"
	density = 1
/turf/Planets/Earth/Iceland/wellbottomright
	icon_state = "wellbottomright"
	density = 1
/turf/Planets/Earth/Iceland/welltopleft
	icon_state = "welltopleft"
	layer = 5
/turf/Planets/Earth/Iceland/welltopright
	icon_state = "welltopright"
	layer = 5
/turf/Planets/Earth/JellyBeans/jb1
	icon_state = "jb1"
/turf/Planets/Earth/JellyBeans/jb10
	icon_state = "jb10"
/turf/Planets/Earth/JellyBeans/jb2
	icon_state = "jb2"
/turf/Planets/Earth/JellyBeans/jb3
	icon_state = "jb3"
/turf/Planets/Earth/JellyBeans/jb4
	icon_state = "jb4"
/turf/Planets/Earth/JellyBeans/jb5
	icon_state = "jb5"
/turf/Planets/Earth/JellyBeans/jb6
	icon_state = "jb6"
/turf/Planets/Earth/JellyBeans/jb7
	icon_state = "jb7"
/turf/Planets/Earth/JellyBeans/jb8
	icon_state = "jb8"
/turf/Planets/Earth/JellyBeans/jb9
	icon_state = "jb9"
/turf/Planets/Earth/KamiPalace/path
	icon_state = "path"
/turf/Planets/Earth/KamiPalace/style1_de
	icon_state = "style1"
	layer = 2.2
	density = 1
/turf/Planets/Earth/KamiPalace/style1_layer
	icon_state = "style1"
	layer = 5
/turf/Planets/Earth/KamiPalace/style2_de
	icon_state = "style2"
	density = 1
/turf/Planets/Earth/KamiPalace/style2_layer
	icon_state = "style2"
	layer = 5
/turf/Planets/Earth/KamiPalace/tree1
	icon_state = "tree1"
	layer = 5
/turf/Planets/Earth/KamiPalace/tree2
	icon_state = "tree2"
	density = 1
/turf/Planets/Earth/Misc/Baba1
	icon_state = "Baba1"
/turf/Planets/Earth/Misc/Baba10
	icon_state = "Baba10"
/turf/Planets/Earth/Misc/Baba11
	icon_state = "Baba11"
/turf/Planets/Earth/Misc/Baba12
	icon_state = "Baba12"
/turf/Planets/Earth/Misc/Baba13
	icon_state = "Baba13"
/turf/Planets/Earth/Misc/Baba14
	icon_state = "Baba14"
/turf/Planets/Earth/Misc/Baba15
	icon_state = "Baba15"
/turf/Planets/Earth/Misc/Baba2
	icon_state = "Baba2"
/turf/Planets/Earth/Misc/Baba3
	icon_state = "Baba3"
/turf/Planets/Earth/Misc/Baba4
	icon_state = "Baba4"
/turf/Planets/Earth/Misc/Baba5
	icon_state = "Baba5"
/turf/Planets/Earth/Misc/Baba6
	icon_state = "Baba6"
/turf/Planets/Earth/Misc/Baba7
	icon_state = "Baba7"
/turf/Planets/Earth/Misc/Baba8
	icon_state = "Baba8"
/turf/Planets/Earth/Misc/Baba9
	icon_state = "Baba9"
/turf/Planets/Earth/Misc/Danger_Sign
	icon_state = "Danger Sign"
	density = 1
/turf/Planets/Earth/Misc/andbottom
	icon_state = "andbottom"
	density = 1
/turf/Planets/Earth/Misc/andtop
	icon_state = "andtop"
	layer = 3.2
	density = 1
/turf/Planets/Earth/Misc/babididoor
	icon_state = "babididoor"
	density = 1
/turf/Planets/Earth/Misc/buufloor
	icon_state = "buufloor"
/turf/Planets/Earth/Misc/buuroof
	icon_state = "buuroof"
	layer = 2.8
	density = 1
/turf/Planets/Earth/Misc/buuwall
	icon_state = "buuwall"
	layer = 2.8
	density = 1
/turf/Planets/Earth/Misc/cellpod
	icon_state = "cellpod"
	density = 1
/turf/Planets/Earth/Misc/freezaexit
	icon_state = "freezaexit"
/turf/Planets/Earth/Misc/gerodoor
	icon_state = "gerodoor"
	layer = 3.2
	density = 1
/turf/Planets/Earth/Misc/gm1
	icon_state = "gm1"
	density = 1
/turf/Planets/Earth/Misc/gm2
	icon_state = "gm2"
	density = 1
/turf/Planets/Earth/Misc/gm3
	icon_state = "gm3"
	density = 1
/turf/Planets/Earth/Misc/jail1
	icon_state = "jail1"
	density = 1
/turf/Planets/Earth/Misc/jail2
	icon_state = "jail2"
	density = 1
/turf/Planets/Earth/Misc/jail3
	icon_state = "jail3"
	density = 1
/turf/Planets/Earth/Misc/jail4
	icon_state = "jail4"
	density = 1
/turf/Planets/Earth/Misc/jail5
	icon_state = "jail5"
	density = 1
/turf/Planets/Earth/Misc/jail6
	icon_state = "jail6"
	density = 1
/turf/Planets/Earth/Misc/jail_stop
	density = 1
/turf/Planets/Earth/Mountains/Mt
	icon_state = "Mt"
/turf/Planets/Earth/Mountains/Mt2
	icon_state = "Mt2"
/turf/Planets/Earth/Mountains/Mt3
	icon_state = "Mt3"
/turf/Planets/Earth/Mountains/Mt4
	icon_state = "Mt4"
/turf/Planets/Earth/Mountains/Mt5
	icon_state = "Mt5"
/turf/Planets/Earth/Mountains/Mt6
	icon_state = "Mt6"
/turf/Planets/Earth/Mountains/Mt7
	icon_state = "Mt7"
/turf/Planets/Earth/Mountains/Mt8
	icon_state = "Mt8"
/turf/Planets/Earth/Mountains/Mt9
	icon_state = "Mt9"
/turf/Planets/Earth/MuscleTower/roof
	icon_state = "roof"
	density = 1
/turf/Planets/Earth/MuscleTower/wall1
	icon_state = "wall1"
	density = 1
/turf/Planets/Earth/MuscleTower/wall2
	icon_state = "wall2"
	layer = 5
/turf/Planets/Earth/PilafCastle/door1
	icon_state = "door1"
/turf/Planets/Earth/PilafCastle/door1b
	icon_state = "door1-b"
/turf/Planets/Earth/PilafCastle/door2
	icon_state = "door2"
/turf/Planets/Earth/PilafCastle/roof
	icon_state = "roof"
	density = 1
/turf/Planets/Earth/PilafCastle/tower1
	icon_state = "tower1"
	layer = 3.2
	density = 1
/turf/Planets/Earth/PilafCastle/tower2
	icon_state = "tower2"
	density = 1
/turf/Planets/Earth/PilafCastle/tower3
	icon_state = "tower3"
	density = 1
/turf/Planets/Earth/PilafCastle/tree1
	icon_state = "tree1"
	density = 1
/turf/Planets/Earth/PilafCastle/tree2
	icon_state = "tree2"
	density = 1
/turf/Planets/Earth/PilafCastle/tree3
	icon_state = "tree3"
	layer = 5
/turf/Planets/Earth/PilafCastle/tree4
	icon_state = "tree4"
	layer = 5
/turf/Planets/Earth/PilafCastle/tree5
	icon_state = "tree5"
	layer = 6
/turf/Planets/Earth/PilafCastle/tree6
	icon_state = "tree6"
	layer = 6
/turf/Planets/Earth/PilafCastle/wall
	icon_state = "wall"
	density = 1
/turf/Planets/Earth/PilafCastle/wallbot
	icon_state = "wallbot"
	layer = 3.1
	density = 1
/turf/Planets/Earth/PilafCastle/window
	icon_state = "window"
/turf/Planets/Earth/SideWalk/sidewalk
	icon_state = "sidewalk"
/turf/Planets/Earth/SideWalk/sidewalk1
	icon_state = "sidewalk1"
/turf/Planets/Earth/SideWalk/sidewalk2
	icon_state = "sidewalk2"
/turf/Planets/Earth/SideWalk/sidewalk3
	icon_state = "sidewalk3"
/turf/Planets/Earth/SideWalk/sidewalk4
	icon_state = "sidewalk4"
/turf/Planets/Earth/SideWalk/sidewalk5
	icon_state = "sidewalk5"
/turf/Planets/Earth/SideWalk/sidewalk6
	icon_state = "sidewalk6"
/turf/Planets/Earth/SideWalk/sidewalk7
	icon_state = "sidewalk7"
/turf/Planets/Earth/SideWalk/sidewalk8
	icon_state = "sidewalk8"
/turf/Planets/Earth/Structure/Cclogo
	icon_state = "cclogo"
	density = 1
/turf/Planets/Earth/Structure/E
	icon_state = "E"
	layer = 3
	density = 1
/turf/Planets/Earth/Structure/Fire1
	icon_state = "fire1"
	density = 1
/turf/Planets/Earth/Structure/Fire2
	icon_state = "fire2"
	density = 1
/turf/Planets/Earth/Structure/Fire3
	icon_state = "fire3"
	density = 1
/turf/Planets/Earth/Structure/LR
	icon_state = "LR"
	layer = 3
	density = 1
/turf/Planets/Earth/Structure/N
	icon_state = "N"
	layer = 3
	density = 1
/turf/Planets/Earth/Structure/Red_Ribbon
	icon_state = "Red Ribbon"
	density = 1
/turf/Planets/Earth/Structure/S
	icon_state = "S"
	layer = 3
	density = 1
/turf/Planets/Earth/Structure/UD
	icon_state = "UD"
	layer = 3
	density = 1
/turf/Planets/Earth/Structure/W
	icon_state = "W"
	layer = 3
	density = 1
/turf/Planets/Earth/Structure/Window1
	icon_state = "Window1"
	density = 1
/turf/Planets/Earth/Structure/Window2
	icon_state = "Window2"
	density = 1
/turf/Planets/Earth/Structure/Window3
	icon_state = "Window3"
	density = 1
/turf/Planets/Earth/Structure/Window4
	icon_state = "Window4"
	density = 1
/turf/Planets/Earth/Structure/bands
	icon_state = "bands"
	density = 1
/turf/Planets/Earth/Structure/bank
	icon_state = "bank"
	density = 1
/turf/Planets/Earth/Structure/banner1
	icon_state = "banner1"
	density = 1
/turf/Planets/Earth/Structure/banner2
	icon_state = "banner2"
	density = 1
/turf/Planets/Earth/Structure/bannerbottom
	icon_state = "bannerbottom"
	density = 1
/turf/Planets/Earth/Structure/bannermid
	icon_state = "bannermid"
	density = 1
/turf/Planets/Earth/Structure/bannertop
	icon_state = "bannertop"
	density = 1
/turf/Planets/Earth/Structure/boosts
	icon_state = "boots"
/turf/Planets/Earth/Structure/bridgebot1
	icon_state = "bridgebot1"
/turf/Planets/Earth/Structure/bridgebot2
	icon_state = "bridgebot2"
/turf/Planets/Earth/Structure/bridgebot3
	icon_state = "bridgebot3"
/turf/Planets/Earth/Structure/capes
	icon_state = "capes"
	density = 1
/turf/Planets/Earth/Structure/cavedoor
	icon_state = "cavedoor"
	layer = 3
/turf/Planets/Earth/Structure/clockbottomleft
	icon_state = "clockbottomleft"
	density = 1
/turf/Planets/Earth/Structure/clockbottomright
	icon_state = "clockbottomright"
	density = 1
/turf/Planets/Earth/Structure/clockmidleft
	icon_state = "clockmidleft"
	density = 1
/turf/Planets/Earth/Structure/clockmidright
	icon_state = "clockmidright"
	density = 1
/turf/Planets/Earth/Structure/clocktopleft
	icon_state = "clocktopleft"
	layer = 5
/turf/Planets/Earth/Structure/clocktopright
	icon_state = "clocktopright"
	layer = 5
/turf/Planets/Earth/Structure/clockupperleft
	icon_state = "clockupperleft"
	layer = 5
/turf/Planets/Earth/Structure/clockupperright
	icon_state = "clockupperright"
	layer = 5
/turf/Planets/Earth/Structure/club
	icon_state = "300k clup"
	density = 1
/turf/Planets/Earth/Structure/door
	icon_state = "door"
	layer = 3
/turf/Planets/Earth/Structure/door2
	icon_state = "door2"
/turf/Planets/Earth/Structure/door3
	icon_state = "door3"
/turf/Planets/Earth/Structure/door4
	icon_state = "door4"
/turf/Planets/Earth/Structure/door5
	icon_state = "door5"
/turf/Planets/Earth/Structure/door6
	icon_state = "door6"
/turf/Planets/Earth/Structure/edgebottom
	icon_state = "edgebottom"
/turf/Planets/Earth/Structure/edgebottomleft
	icon_state = "edgebottomleft"
/turf/Planets/Earth/Structure/edgeground
	icon_state = "edgeground"
/turf/Planets/Earth/Structure/edgeleft
	icon_state = "edgeleft"
/turf/Planets/Earth/Structure/edgeright
	icon_state = "edgeright"
/turf/Planets/Earth/Structure/edgetop
	icon_state = "edgetop"
/turf/Planets/Earth/Structure/edgetopleft
	icon_state = "edgetopright"
/turf/Planets/Earth/Structure/edgetopright
	icon_state = "edgebottomright"
/turf/Planets/Earth/Structure/gi
	icon_state = "gi"
/turf/Planets/Earth/Structure/gloves
	icon_state = "gloves"
/turf/Planets/Earth/Structure/goggles
	icon_state = "goggles"
	density = 1
/turf/Planets/Earth/Structure/guld
	icon_state = "guild"
	density = 1
/turf/Planets/Earth/Structure/gymdoor1
	icon_state = "gymdoor1"
/turf/Planets/Earth/Structure/gymdoor2
	icon_state = "gymdoor2"
/turf/Planets/Earth/Structure/gymdoor3
	icon_state = "gymdoor3"
/turf/Planets/Earth/Structure/gymdoor4
	icon_state = "gymdoor4"
	layer = 3
/turf/Planets/Earth/Structure/head_scarf
	icon_state = "head scarf"
/turf/Planets/Earth/Structure/hospital
	icon_state = "hospital"
	density = 1
/turf/Planets/Earth/Structure/jackets
	icon_state = "jackets"
	density = 1
/turf/Planets/Earth/Structure/junk
	icon_state = "junk"
	density = 1
/turf/Planets/Earth/Structure/ladder1
	icon_state = "ladder1"
/turf/Planets/Earth/Structure/ladder2
	icon_state = "ladder2"
/turf/Planets/Earth/Structure/ladder3
	icon_state = "ladder3"
/turf/Planets/Earth/Structure/laddertop
	icon_state = "laddertop"
/turf/Planets/Earth/Structure/lamp
	icon_state = "lamp"
	layer = 5
/turf/Planets/Earth/Structure/lamp1
	icon_state = "lamp1"
	layer = 5
/turf/Planets/Earth/Structure/lamp2
	icon_state = "lamp2"
	density = 1
/turf/Planets/Earth/Structure/launchpad
	icon_state = "launchpad"
	density = 1
/turf/Planets/Earth/Structure/lavastairs
	icon_state = "lavastairs"
	layer = 3
/turf/Planets/Earth/Structure/pants
	icon_state = "pants"
	density = 1
/turf/Planets/Earth/Structure/pvp
	icon_state = "pvp"
	density = 1
/turf/Planets/Earth/Structure/roof1
	icon_state = "roof1"
	density = 1
/turf/Planets/Earth/Structure/roof1i
	icon_state = "roof1"
	layer = 5
/turf/Planets/Earth/Structure/roof2
	icon_state = "roof2"
	density = 1
/turf/Planets/Earth/Structure/roof3
	icon_state = "roof3"
	density = 1
/turf/Planets/Earth/Structure/roof4
	icon_state = "roof4"
	density = 1
/turf/Planets/Earth/Structure/roof6
	icon_state = "roof6"
	density = 1
/turf/Planets/Earth/Structure/roof7
	icon_state = "roof7"
	density = 1
/turf/Planets/Earth/Structure/roof8
	icon_state = "roof8"
	density = 1
/turf/Planets/Earth/Structure/roof9
	icon_state = "roof9"
	density = 1
/turf/Planets/Earth/Structure/roof9i
	icon_state = "roof9i"
	density = 1
/turf/Planets/Earth/Structure/scauters
	icon_state = "scauters"
	density = 1
/turf/Planets/Earth/Structure/spacepod
	icon_state = "spacepod"
	layer = 2.5
	density = 1
/turf/Planets/Earth/Structure/spec
	icon_state = "spec"
	density = 1
/turf/Planets/Earth/Structure/stairs
	icon_state = "stairs"
	layer = 3
/turf/Planets/Earth/Structure/swall1
	icon_state = "swall1"
	density = 1
/turf/Planets/Earth/Structure/swall1i
	icon_state = "swall1i"
	layer = 5
/turf/Planets/Earth/Structure/swall2
	icon_state = "swall2"
	density = 1
/turf/Planets/Earth/Structure/swall2i
	icon_state = "swall2i"
	density = 1
/turf/Planets/Earth/Structure/swall3
	icon_state = "swall3"
	density = 1
/turf/Planets/Earth/Structure/swall3i
	icon_state = "swall3i"
	density = 1
/turf/Planets/Earth/Structure/swall4
	icon_state = "swall4"
	density = 1
/turf/Planets/Earth/Structure/swall5
	icon_state = "swall5"
	density = 1
/turf/Planets/Earth/Structure/swall5i
	icon_state = "swall5i"
	density = 1
/turf/Planets/Earth/Structure/swall6
	icon_state = "swall6"
	density = 1
/turf/Planets/Earth/Structure/swall6i
	icon_state = "swall6i"
	density = 1
/turf/Planets/Earth/Structure/swall7
	icon_state = "swall7"
	density = 1
/turf/Planets/Earth/Structure/swall7i
	icon_state = "swall7i"
	density = 1
/turf/Planets/Earth/Structure/under
	icon_state = "under"
	density = 1
/turf/Planets/Earth/Structure/vests
	icon_state = "vests"
	density = 1
/turf/Planets/Earth/Structure/wall1
	icon_state = "wall1"
	density = 1
/turf/Planets/Earth/Structure/wall1a
	icon_state = "wall1a"
	layer = 5
/turf/Planets/Earth/Structure/wall1a1
	icon_state = "wall1a1"
	layer = 5
/turf/Planets/Earth/Structure/wall1a2
	icon_state = "wall1a2"
	layer = 5
/turf/Planets/Earth/Structure/wall1a3
	icon_state = "wall1a3"
	layer = 5
/turf/Planets/Earth/Structure/wall1i
	icon_state = "wall1i"
	layer = 5
/turf/Planets/Earth/Structure/wall2
	icon_state = "wall2"
	density = 1
/turf/Planets/Earth/Structure/wall2i
	icon_state = "wall2i"
	layer = 5
/turf/Planets/Earth/Structure/wall3
	icon_state = "wall3"
	density = 1
/turf/Planets/Earth/Structure/wall3i
	icon_state = "wall3i"
	density = 1
/turf/Planets/Earth/Structure/wall4
	icon_state = "wall4"
	density = 1
/turf/Planets/Earth/Structure/wall4i
	icon_state = "wall4i"
	density = 1
/turf/Planets/Earth/Structure/wall5
	icon_state = "wall5"
	density = 1
/turf/Planets/Earth/Structure/wall5i
	icon_state = "wall5i"
	density = 1
/turf/Planets/Earth/Trees/palm1a
	icon_state = "palm1a"
	layer = 5
/turf/Planets/Earth/Trees/palm1b
	icon_state = "palm1b"
	layer = 5
/turf/Planets/Earth/Trees/palm1c
	name = "Tree"
	icon_state = "palm1c"
	layer = 3
	density = 1
/turf/Planets/Earth/Trees/palm2a
	icon_state = "palm2a"
	layer = 5
/turf/Planets/Earth/Trees/palm2b
	icon_state = "palm2b"
	layer = 5
/turf/Planets/Earth/Trees/palm2c
	name = "Tree"
	icon_state = "palm2c"
	layer = 3
	density = 1
/turf/Planets/Earth/Trees/tree1
	icon_state = "tree1"
	layer = 5
/turf/Planets/Earth/Trees/tree10
	name = "Tree"
	icon_state = "tree10"
	layer = 3.1
	density = 1
/turf/Planets/Earth/Trees/tree11
	icon_state = "tree11"
	layer = 5
/turf/Planets/Earth/Trees/tree12
	icon_state = "tree12"
	layer = 5
/turf/Planets/Earth/Trees/tree13
	icon_state = "tree13"
	layer = 5
/turf/Planets/Earth/Trees/tree14
	icon_state = "tree14"
	layer = 5
/turf/Planets/Earth/Trees/tree15
	icon_state = "tree15"
	layer = 5
/turf/Planets/Earth/Trees/tree16
	name = "Tree"
	icon_state = "tree16"
/turf/Planets/Earth/Trees/tree17
	name = "Tree"
	icon_state = "tree17"
/turf/Planets/Earth/Trees/tree1w
	icon_state = "tree4w"
	layer = 5
/turf/Planets/Earth/Trees/tree2
	icon_state = "tree2"
	layer = 5
/turf/Planets/Earth/Trees/tree2w
	icon_state = "tree5w"
	layer = 5
/turf/Planets/Earth/Trees/tree3
	icon_state = "tree3"
	layer = 5
/turf/Planets/Earth/Trees/tree3w
	icon_state = "tree6w"
	layer = 5
/turf/Planets/Earth/Trees/tree4
	icon_state = "tree4"
	layer = 5
/turf/Planets/Earth/Trees/tree4w
	icon_state = "tree7w"
	layer = 5
/turf/Planets/Earth/Trees/tree5
	icon_state = "tree5"
	layer = 5
/turf/Planets/Earth/Trees/tree5w
	icon_state = "tree8w"
	layer = 5
/turf/Planets/Earth/Trees/tree6
	icon_state = "tree6"
	layer = 5
/turf/Planets/Earth/Trees/tree6w
	icon_state = "tree9w"
	layer = 5
/turf/Planets/Earth/Trees/tree7
	icon_state = "tree7"
	layer = 6
/turf/Planets/Earth/Trees/tree8
	name = "Tree"
	icon_state = "tree8"
	layer = 3
	density = 1
/turf/Planets/Earth/Trees/tree9
	icon_state = "tree9"
	layer = 6
/turf/Planets/Earth/Volcano/Dirt01
	icon_state = "Dirt01"
/turf/Planets/Earth/Volcano/Dirt02
	icon_state = "Dirt02"
/turf/Planets/Earth/Volcano/Dirt03
	icon_state = "Dirt03"
/turf/Planets/Earth/Volcano/Dirt04
	icon_state = "Dirt04"
/turf/Planets/Earth/Volcano/Dirt05
	icon_state = "Dirt05"
/turf/Planets/Earth/Volcano/Dirt06
	icon_state = "Dirt06"
/turf/Planets/Earth/Volcano/Dirt07
	icon_state = "Dirt07"
/turf/Planets/Earth/Volcano/Dirt08
	icon_state = "Dirt08"
/turf/Planets/Earth/Volcano/Dirt09
	icon_state = "Dirt09"
/turf/Planets/Earth/Volcano/Dirt10
	icon_state = "Dirt10"
/turf/Planets/Earth/Volcano/Dirt11
	icon_state = "Dirt11"
/turf/Planets/Earth/Volcano/Dirt12
	icon_state = "Dirt12"
/turf/Planets/Earth/Volcano/DirtCenter
	icon_state = "DirtCenter"
/turf/Planets/Earth/Volcano/Lava
	icon_state = "Lava"
/turf/Planets/Namek_Turfs/Namek/Blast
	layer = 2.8
/turf/Planets/Namek_Turfs/Namek/Frieza_Ship
	icon = 'FriezaShip.dmi'
/turf/Planets/Namek_Turfs/Namek/Temple
	icon = 'NamekTemple.dmi'
/turf/Planets/Namek_Turfs/Namek/Walkable
/turf/Planets/Namek_Turfs/Namek/grass
	icon_state = "grass"
/turf/Planets/Namek_Turfs/Namek/namektreebottom
	icon_state = "namektreebottom"
	layer = 2.8
	density = 1
/turf/Planets/Namek_Turfs/Namek/namektreemiddle
	icon_state = "namektreemiddle"
	layer = 5
/turf/Planets/Namek_Turfs/Namek/namektreetop
	icon_state = "namektreetop"
	layer = 5
/turf/Planets/Namek_Turfs/Namek/rock1
	icon_state = "rock1"
/turf/Planets/Namek_Turfs/Namek/rock2
	icon_state = "rock2"
	density = 1
/turf/Planets/Namek_Turfs/Namek/water
	name = "Water"
	icon_state = "water"
/turf/Planets/Other_World/snake/CloudsNew
	icon = 'Clouds.dmi'
	density = 1
/turf/Planets/Other_World/snake/SnakeHead
	icon = 'SnakeHead.dmi'
/turf/Planets/Other_World/snake/SnakeHeadOverlays
	icon = 'SnakeHeadOver.dmi'
	layer = 5
/turf/Planets/Other_World/snake/SnakeWay
	icon = 'SnakeWay.dmi'
/turf/Planets/Other_World/snake/SnakeWayOverlays
	icon = 'SnakeWayOver.dmi'
	layer = 5
/turf/Planets/Other_World/snake/UnderTounge
	icon = 'UnderTounge.dmi'
/turf/Planets/Other_World/snake/YemmaEntDoor
	icon = 'YemmaEntDoor.dmi'
/turf/Planets/Other_World/snake/YemmaEntL
	icon = 'YemmaEntL.dmi'
/turf/Planets/Other_World/snake/YemmaEntR
	icon = 'YemmaEntR.dmi'
/turf/Planets/Earth/Grass/Blastable/grass10
	icon_state = "grass10"
/turf/Planets/Earth/Grass/Blastable/grass11
	icon_state = "grass11"
/turf/Planets/Earth/Grass/Blastable/grass12
	icon_state = "grass12"
/turf/Planets/Earth/Grass/Blastable/grass13
	icon_state = "grass13"
/turf/Planets/Earth/Grass/Blastable/grass14
	icon_state = "grass14"
/turf/Planets/Earth/Grass/Blastable/grass15
	icon_state = "grass15"
/turf/Planets/Earth/Grass/Blastable/grass16
	icon_state = "grass16"
/turf/Planets/Earth/Grass/Blastable/grass5
	icon_state = "grass5"
/turf/Planets/Earth/Grass/Blastable/grass6
	icon_state = "grass6"
/turf/Planets/Earth/Grass/Blastable/grass7
	icon_state = "grass7"
/turf/Planets/Earth/Grass/Blastable/grass8
	icon_state = "grass8"
/turf/Planets/Earth/Grass/Blastable/grass9
	icon_state = "grass9"
/turf/Planets/Earth/Grass/Walkable/grass10
	icon_state = "grass10"
/turf/Planets/Earth/Grass/Walkable/grass11
	icon_state = "grass11"
/turf/Planets/Earth/Grass/Walkable/grass12
	icon_state = "grass12"
/turf/Planets/Earth/Grass/Walkable/grass13
	icon_state = "grass13"
/turf/Planets/Earth/Grass/Walkable/grass14
	icon_state = "grass14"
/turf/Planets/Earth/Grass/Walkable/grass15
	icon_state = "grass15"
/turf/Planets/Earth/Grass/Walkable/grass16
	icon_state = "grass16"
/turf/Planets/Earth/Grass/Walkable/grass5
	icon_state = "grass5"
/turf/Planets/Earth/Grass/Walkable/grass6
	icon_state = "grass6"
/turf/Planets/Earth/Grass/Walkable/grass7
	icon_state = "grass7"
/turf/Planets/Earth/Grass/Walkable/grass8
	icon_state = "grass8"
/turf/Planets/Earth/Grass/Walkable/grass9
	icon_state = "grass9"
/turf/Planets/Earth/Iceland/Blast/ice1
	icon_state = "ice1"
/turf/Planets/Earth/Iceland/Blast/ice2
	icon_state = "ice2"
/turf/Planets/Earth/Iceland/Blast/ice3
	icon_state = "ice3"
/turf/Planets/Earth/Iceland/Blast/ice4
	icon_state = "ice4"
/turf/Planets/Earth/Iceland/Blast/ice5
	icon_state = "ice5"
/turf/Planets/Earth/Iceland/Blast/ice6
	icon_state = "ice6"
/turf/Planets/Earth/Iceland/Blast/ice7
	icon_state = "ice7"
/turf/Planets/Earth/Iceland/Blast/ice8
	icon_state = "ice8"
/turf/Planets/Earth/Iceland/Blast/icecliff1
	name = "Cliffs"
	icon_state = "icecliff1"
	layer = 3.1
/turf/Planets/Earth/Iceland/Blast/icecliff2
	name = "Cliffs"
	icon_state = "icecliff2"
	layer = 3.1
/turf/Planets/Earth/Iceland/Blast/icecliff3
	name = "Cliffs"
	icon_state = "icecliff3"
	layer = 3.1
/turf/Planets/Earth/Iceland/Blast/icecliff4
	name = "Cliffs"
	icon_state = "icecliff4"
	layer = 3.1
/turf/Planets/Earth/Iceland/Blast/icecliff5
	name = "Cliffs"
	icon_state = "icecliff5"
	layer = 3.1
/turf/Planets/Earth/Iceland/Blast/icecliff6
	name = "Cliffs"
	icon_state = "icecliff6"
	layer = 3.1
/turf/Planets/Earth/Iceland/Blast/icecliff7
	name = "Cliffs"
	icon_state = "icecliff7"
	layer = 3.1
/turf/Planets/Earth/Iceland/Blast/icecliff8
	name = "Cliffs"
	icon_state = "icecliff8"
	layer = 3.1
/turf/Planets/Earth/Iceland/Blast/icecliff9
	name = "Cliffs"
	icon_state = "icecliff9"
	layer = 3.1
/turf/Planets/Earth/Iceland/Blast/islandicecliff10
	name = "Cliffs"
	icon_state = "icecliff10"
	layer = 3.1
/turf/Planets/Earth/Iceland/Blast/islandicecliff11
	name = "Cliffs"
	icon_state = "icecliff11"
	layer = 3.1
/turf/Planets/Earth/Iceland/Blast/islandicecliff12
	name = "Cliffs"
	icon_state = "icecliff12"
/turf/Planets/Earth/Iceland/Blast/islandicecliff13
	name = "Cliffs"
	icon_state = "icecliff13"
/turf/Planets/Earth/Iceland/Blast/islandicecliff14
	name = "Cliffs"
	icon_state = "icecliff14"
/turf/Planets/Earth/Iceland/Blast/islandicecliff15
	name = "Cliffs"
	icon_state = "icecliff15"
/turf/Planets/Earth/Iceland/Blast/islandicecliff16
	name = "Cliffs"
	icon_state = "icecliff16"
/turf/Planets/Earth/Iceland/Blast/islandicecliff17
	name = "Cliffs"
	icon_state = "icecliff17"
/turf/Planets/Earth/Iceland/Blast/islandicecliff18
	name = "Cliffs"
	icon_state = "icecliff18"
/turf/Planets/Earth/Iceland/Blast/islandicecliff19
	name = "Cliffs"
	icon_state = "icecliff19"
/turf/Planets/Earth/Iceland/Blast/islandicecliff20
	name = "Cliffs"
	icon_state = "icecliff20"
/turf/Planets/Earth/Iceland/Blast/islandicecliff21
	name = "Cliffs"
	icon_state = "icecliff21"
/turf/Planets/Earth/Iceland/Blast/islandicecliff22
	name = "Cliffs"
	icon_state = "icecliff22"
/turf/Planets/Earth/Iceland/Cliffs/cliff1
	icon_state = "cliff1"
/turf/Planets/Earth/Iceland/Cliffs/cliff10
	icon_state = "cliff10"
/turf/Planets/Earth/Iceland/Cliffs/cliff11
	icon_state = "cliff11"
/turf/Planets/Earth/Iceland/Cliffs/cliff12
	icon_state = "cliff12"
/turf/Planets/Earth/Iceland/Cliffs/cliff13
	icon_state = "cliff13"
/turf/Planets/Earth/Iceland/Cliffs/cliff14
	icon_state = "cliff14"
/turf/Planets/Earth/Iceland/Cliffs/cliff15
	icon_state = "cliff15"
/turf/Planets/Earth/Iceland/Cliffs/cliff16
	icon_state = "cliff16"
/turf/Planets/Earth/Iceland/Cliffs/cliff17
	icon_state = "cliff17"
/turf/Planets/Earth/Iceland/Cliffs/cliff18
	icon_state = "cliff18"
/turf/Planets/Earth/Iceland/Cliffs/cliff19
	icon_state = "cliff19"
/turf/Planets/Earth/Iceland/Cliffs/cliff2
	icon_state = "cliff2"
/turf/Planets/Earth/Iceland/Cliffs/cliff3
	icon_state = "cliff3"
/turf/Planets/Earth/Iceland/Cliffs/cliff4
	icon_state = "cliff4"
/turf/Planets/Earth/Iceland/Cliffs/cliff5
	icon_state = "cliff5"
/turf/Planets/Earth/Iceland/Cliffs/cliff6
	icon_state = "cliff6"
/turf/Planets/Earth/Iceland/Cliffs/cliff7
	icon_state = "cliff7"
/turf/Planets/Earth/Iceland/Cliffs/cliff8
	icon_state = "cliff8"
/turf/Planets/Earth/Iceland/Cliffs/cliff9
	icon_state = "cliff9"
/turf/Planets/Namek_Turfs/Namek/Blast/grass1
	icon_state = "grass1"
/turf/Planets/Namek_Turfs/Namek/Blast/grass2
	icon_state = "grass2"
/turf/Planets/Namek_Turfs/Namek/Blast/grass3
	icon_state = "grass3"
/turf/Planets/Namek_Turfs/Namek/Blast/grass4
	icon_state = "grass4"
/turf/Planets/Namek_Turfs/Namek/Blast/grass5
	icon_state = "grass5"
/turf/Planets/Namek_Turfs/Namek/Blast/grass6
	icon_state = "grass6"
/turf/Planets/Namek_Turfs/Namek/Blast/grass7
	icon_state = "grass7"
/turf/Planets/Namek_Turfs/Namek/Blast/grass8
	icon_state = "grass8"
/turf/Planets/Namek_Turfs/Namek/Blast/shallwatip
	icon_state = "shallwatip"
/turf/Planets/Namek_Turfs/Namek/Blast/shallwatip1
	icon_state = "shallwatip1"
/turf/Planets/Namek_Turfs/Namek/Blast/shallwatipl
	icon_state = "shallwatipl"
/turf/Planets/Namek_Turfs/Namek/Blast/shallwatipr
	icon_state = "shallwatipr"
/turf/Planets/Namek_Turfs/Namek/Blast/shallwatlb
	icon_state = "shallwatlb"
/turf/Planets/Namek_Turfs/Namek/Blast/shallwatlt
	icon_state = "shallwatlt"
/turf/Planets/Namek_Turfs/Namek/Blast/shallwatrb
	icon_state = "shallwatrb"
/turf/Planets/Namek_Turfs/Namek/Blast/shallwatrt
	icon_state = "shallwatrt"
/turf/Planets/Namek_Turfs/Namek/Frieza_Ship/floor
	icon_state = "floor"
/turf/Planets/Namek_Turfs/Namek/Frieza_Ship/friezapath
	icon_state = "friezapath"
/turf/Planets/Namek_Turfs/Namek/Frieza_Ship/roof1
	icon_state = "roof1"
	density = 1
/turf/Planets/Namek_Turfs/Namek/Frieza_Ship/roof10
	icon_state = "roof10"
	density = 1
/turf/Planets/Namek_Turfs/Namek/Frieza_Ship/roof11
	icon_state = "roof11"
	density = 1
/turf/Planets/Namek_Turfs/Namek/Frieza_Ship/roof12
	icon_state = "roof12"
	density = 1
/turf/Planets/Namek_Turfs/Namek/Frieza_Ship/roof2
	icon_state = "roof2"
	density = 1
/turf/Planets/Namek_Turfs/Namek/Frieza_Ship/roof3
	icon_state = "roof3"
	density = 1
/turf/Planets/Namek_Turfs/Namek/Frieza_Ship/roof4
	icon_state = "roof4"
	density = 1
/turf/Planets/Namek_Turfs/Namek/Frieza_Ship/roof5
	icon_state = "roof5"
	density = 1
/turf/Planets/Namek_Turfs/Namek/Frieza_Ship/roof6
	icon_state = "roof6"
	density = 1
/turf/Planets/Namek_Turfs/Namek/Frieza_Ship/roof7
	icon_state = "roof7"
	density = 1
/turf/Planets/Namek_Turfs/Namek/Frieza_Ship/roof8
	icon_state = "roof8"
	density = 1
/turf/Planets/Namek_Turfs/Namek/Frieza_Ship/roof9
	icon_state = "roof9"
	density = 1
/turf/Planets/Namek_Turfs/Namek/Frieza_Ship/wal2
	icon_state = "wall2"
	density = 1
/turf/Planets/Namek_Turfs/Namek/Frieza_Ship/wall
	icon_state = "wall1"
	density = 1
/turf/Planets/Namek_Turfs/Namek/Frieza_Ship/wall1b
	icon_state = "wall1b"
	density = 1
/turf/Planets/Namek_Turfs/Namek/Frieza_Ship/wall1c
	icon_state = "wall1c"
	density = 1
/turf/Planets/Namek_Turfs/Namek/Frieza_Ship/wall2b
	icon_state = "wall2b"
	density = 1
/turf/Planets/Namek_Turfs/Namek/Frieza_Ship/wall2c
	icon_state = "wall2c"
	density = 1
/turf/Planets/Namek_Turfs/Namek/Temple/floor
	icon_state = "floor"
/turf/Planets/Namek_Turfs/Namek/Temple/outerroof
	icon_state = "outerroof"
	density = 1
/turf/Planets/Namek_Turfs/Namek/Temple/roof1
	icon_state = "roof1"
	density = 1
/turf/Planets/Namek_Turfs/Namek/Temple/roof10
	icon_state = "roof10"
	density = 1
/turf/Planets/Namek_Turfs/Namek/Temple/roof11
	icon_state = "roof11"
	density = 1
/turf/Planets/Namek_Turfs/Namek/Temple/roof12
	icon_state = "roof12"
	density = 1
/turf/Planets/Namek_Turfs/Namek/Temple/roof2
	icon_state = "roof2"
	density = 1
/turf/Planets/Namek_Turfs/Namek/Temple/roof3
	icon_state = "roof3"
	density = 1
/turf/Planets/Namek_Turfs/Namek/Temple/roof4
	icon_state = "roof4"
	density = 1
/turf/Planets/Namek_Turfs/Namek/Temple/roof5
	icon_state = "roof5"
	density = 1
/turf/Planets/Namek_Turfs/Namek/Temple/roof6
	icon_state = "roof6"
	density = 1
/turf/Planets/Namek_Turfs/Namek/Temple/roof7
	icon_state = "roof7"
	density = 1
/turf/Planets/Namek_Turfs/Namek/Temple/roof8
	icon_state = "roof8"
	density = 1
/turf/Planets/Namek_Turfs/Namek/Temple/roof9
	icon_state = "roof9"
	density = 1
/turf/Planets/Namek_Turfs/Namek/Temple/wall
	icon_state = "wall"
	density = 1
/turf/Planets/Namek_Turfs/Namek/Walkable/grass1
	icon_state = "grass1"
/turf/Planets/Namek_Turfs/Namek/Walkable/grass10
	icon_state = "grass10"
/turf/Planets/Namek_Turfs/Namek/Walkable/grass11
	icon_state = "grass11"
/turf/Planets/Namek_Turfs/Namek/Walkable/grass12
	icon_state = "grass12"
/turf/Planets/Namek_Turfs/Namek/Walkable/grass2
	icon_state = "grass2"
/turf/Planets/Namek_Turfs/Namek/Walkable/grass3
	icon_state = "grass3"
/turf/Planets/Namek_Turfs/Namek/Walkable/grass4
	icon_state = "grass4"
/turf/Planets/Namek_Turfs/Namek/Walkable/grass5
	icon_state = "grass5"
/turf/Planets/Namek_Turfs/Namek/Walkable/grass6
	icon_state = "grass6"
/turf/Planets/Namek_Turfs/Namek/Walkable/grass7
	icon_state = "grass7"
/turf/Planets/Namek_Turfs/Namek/Walkable/grass8
	icon_state = "grass8"
/turf/Planets/Namek_Turfs/Namek/Walkable/grass9
	icon_state = "grass9"

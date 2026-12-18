var/counter = 0
var/score_show = 0
var/alt_score_title = "Arena Wins"
var/score_title = "Arena Score"
//var/css = "\n\n\n<style type='text/css'>\n    body {\n        color: #ffffff;\n        background-color: #0a0f1c;\n        font-family: 'Segoe UI', 'Verdana', sans-serif; /* Dodan fallback font */\n        margin: 0;\n        padding: 10px;\n        line-height: 1.5; /* Boljša berljivost */\n        overflow: auto; /* Prepreči clipping pri majhnih oknih */\n    }\n\n    a:link, a:visited {\n        color: #00f0ff;\n        text-decoration: none;\n        transition: color 0.2s ease; /* Gladek prehod barve */\n    }\n\n    a:hover {\n        color: #ffcc00;\n        text-shadow: 0 0 5px #ffcc00, 0 0 10px rgba(255, 204, 0, 0.5); /* Bolj izrazit glow */\n    }\n\n    a:active {\n        color: #ff9900; /* Barva ob kliku za feedback */\n    }\n\n    #scoreboard {\n        width: 100%;\n        max-width: 800px; /* Omeji širino za boljši videz na večjih zaslonih */\n        margin: 0 auto; /* Centriranje */\n        border: 1px solid #2a3b4d;\n        background: linear-gradient(to bottom, #101b2b, #0d131f);\n        box-shadow: 0 0 12px rgba(0, 255, 255, 0.2), inset 0 0 5px rgba(0, 255, 255, 0.1); /* Dodan subtilen inset sij */\n        border-radius: 8px; /* Malo bolj zaobljeni robovi */\n        overflow: hidden; /* Prepreči iztekanje vsebine */\n    }\n\n    #header_row {\n        text-align: center;\n        padding: 10px;\n        background-color: #111b2d;\n        font-weight: bold;\n        font-size: 14px; /* Malo večji font za glavo */\n        color: #00f0ff;\n        border-bottom: 2px solid #2a3b4d; /* Debelejša črta za ločitev */\n        text-shadow: 0 0 8px #00f0ff; /* Močnejši sij */\n        text-transform: uppercase; /* Za bolj profesionalen videz */\n    }\n\n    #even_row, #odd_row {\n        text-align: center;\n        padding: 10px; /* Malo več paddinga za zračnost */\n        font-size: 12px;\n        color: #e0e0e0;\n        border-bottom: 1px solid #1a2636;\n        transition: background 0.2s ease, color 0.2s ease; /* Gladek prehod za obe lastnosti */\n    }\n\n    #even_row {\n        background-color: #16212e;\n    }\n\n    #odd_row {\n        background-color: #1b2736;\n    }\n\n    #even_row:hover, #odd_row:hover {\n        background-color: #2a3f5a; /* Malo svetlejša barva za hover */\n        color: #ffffff; /* Poudari tekst ob hoverju */\n        cursor: default; /* Prepreči \"text select\" kursor */\n    }\n\n    /* Dodan razred za potencialne poudarjene vrstice, npr. igralec sam */\n    .highlight_row {\n        background-color: #2e4a6b !important;\n        color: #ffcc00 !important;\n        text-shadow: 0 0 5px rgba(255, 204, 0, 0.5);\n    }\n\n    /* Za manjše zaslone, če BYOND to podpira */\n    @media (max-width: 600px) {\n        #scoreboard {\n            font-size: 11px; /* Manjši font za mobilne naprave */\n        }\n        #header_row {\n            font-size: 12px;\n        }\n    }\n</style>\n\n"
var/max_guild_members = 15
var/last_guildwar_hour = -1
var/GuildWars = 0
var/last_enter_cooldown_update = 0
var/enter_cooldown_interval = 10
var/last_monster_aggro_check = 0
var/last_ai_tick = 0
var/MONSTER_AGGRO_RATE = 15
var/AI_TICK_RATE = 8
var/last_respawn_check = 0
var/respawn_debug_tick = 0
var/max_ip_allowed = 2
var/last_cooldown_update = 0
var/update_interval = 10
world
	mob = /mob/Creator
	name = "Dragonball Z Union"
	hub = "PhatT.dbzunion"
	status = "<b>Dragonball Z Union - Main Server(24/7)</b> <font color=red> Hunting For Bugs</font color>"
	tick_lag = 0.25
	view = "29x19"
client
	control_freak = 6
	command_text = "World "

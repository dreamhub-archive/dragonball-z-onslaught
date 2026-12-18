/datum/Quest/proc/CheckProgress(p as mob)
	if(AllObjectivesCompleted(p))
		Complete(p)
/datum/Quest/proc/AllObjectivesCompleted(p as mob)
	for(var/datum/QuestObjective/objective in objectives)
		if(!objective.Check(p))
			return 0
	return 1
/datum/Quest/proc/Complete(mob/Player/p as mob)
	quest_state = "Complete"
	DistributeRewards(p)
	p.QuestComplete(id)
/datum/Quest/proc/DistributeRewards(p as mob)
	for(var/datum/Reward/reward in rewards)
		reward.Give(p)
/datum/Quest/proc/AddObjective(objective)
	objectives += objective
/datum/Quest/proc/AddReward(reward)
	rewards += reward
/datum/QuestObjective/proc/Check(p as mob)
	return 0
/datum/QuestObjective/KillObjective/Check(mob/Player/p as mob)
	return p.kills[target_type] >= target_count
/datum/QuestObjective/CollectObjective/Check(mob/Player/p as mob)
	return p.HasItem(target_type, target_count)
/datum/Reward/Experience/Give(p as mob)
	p:exp += amount
	show_damage(p, "Exp + [cn_short(amount)]", "#DDA0DD", "Calibri", 3, 160, -70, 30, 15, 5, p:client, 1, 0)
/datum/Reward/Zenni/Give(p as mob)
	p:zenni += amount
	show_damage(p, "Zenni + [cn_short(amount)]", "#FFFF88", "Calibri", 3, 160, -70, 0, 15, 5, p:client, 1, 0)

/datum/Reward/proc/Give(p as mob)

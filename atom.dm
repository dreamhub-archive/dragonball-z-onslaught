/atom/movable/proc/get_speed_delay()
	var/tick_unit = world.icon_size * world.tick_lag
	return max(speed_delay, tick_unit / max(1, speed))
/atom/movable/proc/update_glide()
	glide_size = clamp_safe(speed, 1, 32)
/atom/movable/proc/clamp_safe(val, min, max)
	return val < min ? min : val > max ? max : val
/atom/movable/proc/set_step_buffer_dir(d)
	if((d & d - 1) == 0)
		step_buffer_dir = d
/atom/movable/proc/try_step_buffer()
	if(step_buffer_dir && world.time >= move_time)
		dir = step_buffer_dir
		step_buffer_dir = 0
		Move()
/atom/movable/Move()
	if(!src || !loc || world.time < move_time)
		return 0
	if((dir & dir - 1) != 0)
		return 0
	var/moved = ..()
	if(moved)
		move_time = world.time + get_speed_delay()
		update_glide()
	return moved

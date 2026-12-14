local function move_workspace(direction)
	local target_monitor = hl.get_monitor(direction)
	if not target_monitor then
		return
	end

	local current_monitor = hl.get_active_monitor()
	local special_workspace = current_monitor and current_monitor.active_special_workspace
	hl.dispatch(hl.dsp.workspace.move({
		monitor = target_monitor.name,
		workspace = special_workspace and special_workspace.addressable_name,
	}))
end

local function change_workspace_id(workspace_id, new_id)
	return hl.dispatch(hl.dsp.workspace.change_id({ workspace = workspace_id, id = new_id })).ok
end

local function swap_workspace_ids(current_id, target_id)
	local temporary_id = 100
	while hl.get_workspace(temporary_id) do
		temporary_id = temporary_id + 1
	end

	if not change_workspace_id(current_id, temporary_id) then
		return false
	end
	if not change_workspace_id(target_id, current_id) then
		change_workspace_id(temporary_id, current_id)
		return false
	end
	if not change_workspace_id(temporary_id, target_id) then
		change_workspace_id(current_id, target_id)
		change_workspace_id(temporary_id, current_id)
		return false
	end
	return true
end

local function find_adjacent_workspace(current_id, step)
	local target_workspace
	local closest_distance = math.huge
	for _, workspace in ipairs(hl.get_workspaces()) do
		if workspace.id and workspace.id > 0 then
			local distance = (workspace.id - current_id) * step
			if distance > 0 and distance < closest_distance then
				target_workspace = workspace
				closest_distance = distance
			end
		end
	end
	return target_workspace
end

local function swap_workspace_contents(step)
	local current_monitor = hl.get_active_monitor()
	local current_workspace = current_monitor and current_monitor.active_workspace
	local current_id = current_workspace and current_workspace.id
	if not current_id or current_id <= 0 then
		return
	end

	local target_workspace = find_adjacent_workspace(current_id, step)
	if target_workspace then
		swap_workspace_ids(current_id, target_workspace.id)
	end
end

local function compact_workspaces()
	local workspaces = {}
	local workspaces_by_id = {}
	for _, workspace in ipairs(hl.get_workspaces()) do
		if workspace.id and workspace.id > 0 and not workspace.special then
			local entry = { id = workspace.id, occupied = workspace.windows > 0 }
			workspaces_by_id[entry.id] = entry
			if entry.occupied or workspace.visible then
				table.insert(workspaces, entry)
			end
		end
	end

	table.sort(workspaces, function(left, right)
		if left.occupied ~= right.occupied then
			return left.occupied
		end
		return left.id < right.id
	end)

	for target_id, workspace in ipairs(workspaces) do
		local source_id = workspace.id
		if source_id ~= target_id then
			local displaced = workspaces_by_id[target_id]
			if displaced then
				if not swap_workspace_ids(source_id, target_id) then
					return
				end
				displaced.id = source_id
			elseif not change_workspace_id(source_id, target_id) then
				return
			end
			workspace.id = target_id
			workspaces_by_id[source_id] = displaced
			workspaces_by_id[target_id] = workspace
		end
	end
end

local function toggle_parking()
	local parking = hl.get_workspace("special:parking")
	local monitor = parking and parking.monitor
	if not monitor then
		return
	end

	local shown = monitor.active_special_workspace
	if shown and shown.addressable_name == parking.addressable_name then
		monitor:set_special_workspace(nil)
	else
		monitor:set_special_workspace("parking")
		local window = parking.last_window or parking:get_windows()[1]
		if window then
			local at, size = window.at, window.size
			hl.dispatch(hl.dsp.cursor.move({
				x = math.floor(at.x + size.x / 2),
				y = math.floor(at.y + size.y / 2),
			}))
			hl.dispatch(hl.dsp.focus({ window = "address:" .. window.address }))
		end
	end
end

return {
	compact = compact_workspaces,
	toggle_parking = toggle_parking,
	move_left = function()
		move_workspace("l")
	end,
	move_right = function()
		move_workspace("r")
	end,
	swap_left = function()
		swap_workspace_contents(-1)
	end,
	swap_right = function()
		swap_workspace_contents(1)
	end,
}

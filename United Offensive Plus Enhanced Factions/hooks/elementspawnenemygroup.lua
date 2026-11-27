-- Make the independent sniper assault group available to mission spawn elements
-- that already support the standard rifle-flank tactical group.
Hooks:PostHook(ElementSpawnEnemyGroup, "init", "UO_AddSniperAssaultGroupToRifleFlanks", function(self)
	local groups = self._values and self._values.preferred_spawn_groups
	if type(groups) ~= "table" then
		return
	end

	local supports_rifle_flank = false
	local has_sniper_group = false
	for _, group_name in pairs(groups) do
		if group_name == "tac_swat_rifle_flank" then
			supports_rifle_flank = true
		elseif group_name == "tac_sniper" then
			has_sniper_group = true
		end
	end

	if supports_rifle_flank and not has_sniper_group then
		table.insert(groups, "tac_sniper")
	end
end)

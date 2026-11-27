-- United Offensive Plus: shared special-unit counters.
-- Regular Snipers already use the vanilla "sniper" special type. The custom
-- units below are registered by unit path into the same shared counters.
--
-- IMPORTANT: ZEAL Heavy Sniper is counted in the sniper cap, but its actual
-- character tweak table remains "heavy_swat_sniper". Do not add that tweak
-- name to _special_unit_types; doing so would make the AI treat it as a
-- non-convertible special enemy.

local UO_SHARED_SPECIAL_UNIT_PATHS = {
	-- Snipers: Marshal Marksmen and ZEAL Heavy SWAT Sniper.
	[Idstring("units/pd2_dlc_usm1/characters/ene_male_marshal_marksman_1/ene_male_marshal_marksman_1"):key()] = "sniper",
	[Idstring("units/pd2_dlc_usm1/characters/ene_male_marshal_marksman_2/ene_male_marshal_marksman_2"):key()] = "sniper",
	[Idstring("units/pd2_dlc_drm/characters/ene_zeal_swat_heavy_sniper/ene_zeal_swat_heavy_sniper"):key()] = "sniper",

	-- Shields: Phalanx Minion and both Marshal Shield models.
	[Idstring("units/pd2_dlc_vip/characters/ene_phalanx_1/ene_phalanx_1"):key()] = "shield",
	[Idstring("units/pd2_dlc_usm2/characters/ene_male_marshal_shield_1/ene_male_marshal_shield_1"):key()] = "shield",
	[Idstring("units/pd2_dlc_usm2/characters/ene_male_marshal_shield_2/ene_male_marshal_shield_2"):key()] = "shield"
}

local function UO_register_vanilla_sniper_type(groupai_state)
	groupai_state._special_unit_types = groupai_state._special_unit_types or {}
	-- Main Sniper / FBI Sniper characters use the vanilla sniper tweak table.
	groupai_state._special_unit_types.sniper = true
end

local function UO_get_shared_special_type(unit)
	if not unit then
		return nil
	end

	local unit_name = unit:name()
	if not unit_name then
		return nil
	end

	return UO_SHARED_SPECIAL_UNIT_PATHS[unit_name:key()]
end

local function UO_register_shared_special_unit(groupai_state, unit)
	local special_type = UO_get_shared_special_type(unit)
	if not special_type or not groupai_state._special_units then
		return
	end

	local unit_key = unit:key()

	-- If another hook registered this custom model under its character tweak
	-- name (for example phalanx_minion), move it into the one shared bucket.
	-- This prevents separate or duplicate sniper/shield counters.
	local previous_types = {}
	for existing_type, tracked_units in pairs(groupai_state._special_units) do
		if existing_type ~= special_type and tracked_units and tracked_units[unit_key] then
			table.insert(previous_types, existing_type)
		end
	end

	for _, existing_type in ipairs(previous_types) do
		groupai_state:unregister_special_unit(unit_key, existing_type)
	end

	local tracked_units = groupai_state._special_units[special_type]
	if not tracked_units or not tracked_units[unit_key] then
		groupai_state:register_special_unit(unit_key, special_type)
	end
end

local function UO_unregister_shared_special_unit(groupai_state, unit)
	local special_type = UO_get_shared_special_type(unit)
	if not special_type or not groupai_state._special_units then
		return
	end

	local tracked_units = groupai_state._special_units[special_type]
	local unit_key = unit:key()
	if tracked_units and tracked_units[unit_key] then
		groupai_state:unregister_special_unit(unit_key, special_type)
	end
end

Hooks:PostHook(GroupAIStateBase, "_init_misc_data", "UO_RegisterVanillaSniperSpecialType", UO_register_vanilla_sniper_type)
Hooks:PostHook(GroupAIStateBase, "on_simulation_started", "UO_RegisterVanillaSniperSpecialTypeOnStart", UO_register_vanilla_sniper_type)
Hooks:PostHook(GroupAIStateBase, "on_enemy_registered", "UO_RegisterSharedSniperAndShieldCounters", UO_register_shared_special_unit)
Hooks:PostHook(GroupAIStateBase, "on_enemy_unregistered", "UO_UnregisterSharedSniperAndShieldCounters", UO_unregister_shared_special_unit)

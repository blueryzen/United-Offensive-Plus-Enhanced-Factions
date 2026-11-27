-- Log each malformed spawn category only once to avoid flooding the game log.
local UO_spawn_warnings = {}

local function UO_spawn_log_once(key, message)
    if UO_spawn_warnings[key] then
        return
    end

    UO_spawn_warnings[key] = true

    if log then
        log(message)
    end
end


-- Shared sniper-cap helpers. These live at file scope so the spawning loop
-- does not allocate new helper closures for every enemy spawn attempt.
local UO_ZEAL_HEAVY_SNIPER_PATH = "units/pd2_dlc_drm/characters/ene_zeal_swat_heavy_sniper/ene_zeal_swat_heavy_sniper"
local UO_ZEAL_HEAVY_SNIPER_ID = Idstring(UO_ZEAL_HEAVY_SNIPER_PATH)

local function UO_is_zeal_heavy_sniper(unit_name)
    return unit_name == UO_ZEAL_HEAVY_SNIPER_ID or unit_name == UO_ZEAL_HEAVY_SNIPER_PATH
end

local function UO_sniper_cap_is_full(group_ai_state, group_ai_tweak)
    local tracked_snipers = group_ai_state._special_units and group_ai_state._special_units.sniper
    local active_snipers = tracked_snipers and table.size(tracked_snipers) or 0
    local sniper_limit = managers.job and managers.job:current_spawn_limit("sniper")

    if not sniper_limit and group_ai_tweak.special_unit_spawn_limits then
        sniper_limit = group_ai_tweak.special_unit_spawn_limits.sniper
    end

    return sniper_limit and active_snipers >= sniper_limit or false
end

local function UO_pick_non_zeal_heavy_candidate(units)
    local fallback_units = {}
    for _, candidate in ipairs(units) do
        if not UO_is_zeal_heavy_sniper(candidate) then
            table.insert(fallback_units, candidate)
        end
    end

    if #fallback_units == 0 then
        return nil
    end

    -- Try each non-ZEAL candidate at most once. A modifier can transform a
    -- candidate into another unit, so validate the post-modifier result too.
    local first_index = math.random(#fallback_units)
    for offset = 0, #fallback_units - 1 do
        local candidate_index = ((first_index + offset - 1) % #fallback_units) + 1
        local candidate_name = managers.modifiers:modify_value(
            "GroupAIStateBesiege:SpawningUnit",
            fallback_units[candidate_index]
        )

        if not UO_is_zeal_heavy_sniper(candidate_name) then
            return candidate_name
        end
    end

    return nil
end

function GroupAIStateBesiege:_perform_group_spawning(spawn_task, force, use_last)
    local nr_units_spawned = 0
    local produce_data = {
        name = true,
        spawn_ai = {}
    }
    local group_ai_tweak = tweak_data.group_ai
    local unit_categories = group_ai_tweak.unit_categories
    local spawn_points = spawn_task.spawn_group.spawn_pts or {}
    local max_simultaneous_spawns = GroupAIStateBesiege._MAX_SIMULTANEOUS_SPAWNS or 3

    local function _try_spawn_unit(u_type_name, spawn_entry)
        if max_simultaneous_spawns <= nr_units_spawned and not force then
            return
        end

        local category = unit_categories[u_type_name]

        if not category or type(category.unit_types) ~= "table" then
            UO_spawn_log_once(
                "category:" .. tostring(u_type_name),
                "[UO+ DEBUG] Missing unit category or unit_types: " .. tostring(u_type_name)
            )
            return true
        end

        local current_unit_type = tweak_data.levels:get_ai_group_type()
        local units
        local units_resolved = false
        local hopeless = true

        for _, sp_data in ipairs(spawn_points) do
            local accessibility = sp_data.accessibility
            local access = category.access
            local access_ok = accessibility == "any"
                or (type(access) == "table" and access[accessibility])
            local amount_available = sp_data.amount == nil or sp_data.amount > 0
            local element_enabled = sp_data.mission_element
                and sp_data.mission_element:enabled()

            -- Keep the vanilla spawn-point validity checks. Without these, the
            -- override can spawn through disabled, exhausted, or inaccessible points.
            if access_ok and amount_available and element_enabled then
                hopeless = false

                if self._t > (sp_data.delay_t or 0) then
                    if not units_resolved then
                        units_resolved = true
                        units = category.unit_types[current_unit_type]

                        -- UnitedForces may replace the normal faction list. Check the
                        -- method before calling it so optional compatibility mods remain optional.
                        if UnitedForces and type(UnitedForces.ARUnitedForces) == "function" then
                            local ar_units = UnitedForces:ARUnitedForces(
                                u_type_name,
                                current_unit_type
                            )

                            if type(ar_units) == "table" and #ar_units > 0 then
                                units = ar_units
                            end
                        end

                        if type(units) ~= "table" or #units == 0 then
                            UO_spawn_log_once(
                                "units:" .. tostring(u_type_name) .. ":" .. tostring(current_unit_type),
                                "[UO+ DEBUG] Empty unit list: category="
                                    .. tostring(u_type_name)
                                    .. " faction=" .. tostring(current_unit_type)
                            )
                            return true
                        end
                    end

                    produce_data.name = units[math.random(#units)]
                    produce_data.name = managers.modifiers:modify_value(
                        "GroupAIStateBesiege:SpawningUnit",
                        produce_data.name
                    )

                    -- ZEAL Heavy Sniper remains a convertible Heavy SWAT
                    -- replacement, but it also consumes the shared sniper cap.
                    -- When that cap is full, select a non-ZEAL Heavy SWAT unit.
                    if UO_is_zeal_heavy_sniper(produce_data.name)
                        and UO_sniper_cap_is_full(self, group_ai_tweak) then
                        local replacement_name = UO_pick_non_zeal_heavy_candidate(units)

                        if replacement_name then
                            produce_data.name = replacement_name
                        else
                            -- Do not exceed the shared sniper cap if every
                            -- available heavy candidate resolves to ZEAL Sniper.
                            return true
                        end
                    end

                    local spawned_unit = sp_data.mission_element:produce(produce_data)

                    -- A failed produce call must not be followed by brain/objective calls.
                    if not alive(spawned_unit) then
                        return true
                    end

                    local u_key = spawned_unit:key()
                    local brain = spawned_unit:brain()
                    local objective

                    if spawn_task.objective then
                        objective = self.clone_objective(spawn_task.objective)
                    else
                        objective = spawn_task.group.objective.element:get_random_SO(spawned_unit)

                        if not objective then
                            spawned_unit:set_slot(0)
                            return true
                        end

                        objective.grp_objective = spawn_task.group.objective
                    end

                    local u_data = self._police[u_key]

                    self:set_enemy_assigned(objective.area, u_key)

                    if spawn_entry.tactics then
                        u_data.tactics = spawn_entry.tactics
                        u_data.tactics_map = {}

                        for _, tactic_name in ipairs(u_data.tactics) do
                            u_data.tactics_map[tactic_name] = true
                        end
                    end

                    brain:set_spawn_entry(spawn_entry, u_data.tactics_map)
                    u_data.rank = spawn_entry.rank

                    self:_add_group_member(spawn_task.group, u_key)

                    if brain:is_available_for_assignment(objective) then
                        if objective.element then
                            objective.element:clbk_objective_administered(spawned_unit)
                        end

                        brain:set_objective(objective)
                    else
                        brain:set_followup_objective(objective)
                    end

                    nr_units_spawned = nr_units_spawned + 1

                    if spawn_task.ai_task then
                        spawn_task.ai_task.force_spawned = spawn_task.ai_task.force_spawned + 1
                        brain._logic_data.spawned_in_phase = spawn_task.ai_task.phase
                    end

                    sp_data.delay_t = self._t + sp_data.interval

                    if sp_data.amount then
                        sp_data.amount = sp_data.amount - 1
                    end

                    return true
                end
            end
        end

        if hopeless then
            debug_pause(
                "[GroupAIStateBesiege:_upd_group_spawning] spawn group",
                spawn_task.spawn_group.id,
                "failed to spawn unit",
                u_type_name
            )
            return true
        end
    end

    -- Give non-acrobatic categories the first opportunity, as in the original hook.
    for u_type_name, spawn_info in pairs(spawn_task.units_remaining) do
        local category = unit_categories[u_type_name]

        if category and not (category.access and category.access.acrobatic) and spawn_info.amount > 0 then
            local success = _try_spawn_unit(u_type_name, spawn_info.spawn_entry)

            if success then
                spawn_info.amount = spawn_info.amount - 1
            end
        end
    end

    -- Second pass allows acrobatic categories and retries still-pending categories.
    for u_type_name, spawn_info in pairs(spawn_task.units_remaining) do
        if spawn_info.amount > 0 then
            local success = _try_spawn_unit(u_type_name, spawn_info.spawn_entry)

            if success then
                spawn_info.amount = spawn_info.amount - 1
            end
        end
    end

    local complete = true

    for _, spawn_info in pairs(spawn_task.units_remaining) do
        if spawn_info.amount > 0 then
            complete = false
            break
        end
    end

    if complete then
        spawn_task.group.has_spawned = true
        table.remove(self._spawning_groups, use_last and #self._spawning_groups or 1)

        if spawn_task.group.size <= 0 then
            self._groups[spawn_task.group.id] = nil
        end
    end
end

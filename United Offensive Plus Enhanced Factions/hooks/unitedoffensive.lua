local key = ModPath .. '	' .. RequiredScript
if _G[key] then return else _G[key] = true end

_G.UnitedOffensive = _G.UnitedOffensive or {}
UnitedOffensive._path = ModPath
UnitedOffensive._data_path = SavePath .. 'Tmod_TUO.txt'

-- Keep defaults in a separate table so older/partial settings tables created
-- by another hook can be safely completed instead of leaving nil thresholds.
local UO_DEFAULT_SETTINGS = {
	UO_Lang = 1,
	UO_mix = true,
	UO_PO = 1,
	UO_HRT = 1,
	UO_SNI = 1,
	UO_ZSNI = 1,
	UO_WSHI = 1,
	UO_SWAT = 1,
	UO_FBI = 1,
	UO_GESE = 1,
	UO_ZEAL = 1,
	UO_MS = 1,
	UO_DZR = 1,
	UO_MDZR = 1,
	UO_HDOZER = 1,
	UO_SCS = false
}

UnitedOffensive.settings = UnitedOffensive.settings or {}
for key, default_value in pairs(UO_DEFAULT_SETTINGS) do
	if UnitedOffensive.settings[key] == nil then
		UnitedOffensive.settings[key] = default_value
	end
end

function UnitedOffensive:Save()
	local file = io.open(self._data_path, 'w+')
	if file then
		file:write(json.encode(self.settings))
		file:close()
	end
end

function UnitedOffensive:Load()
	self.settings = self.settings or {}

	local file = io.open(self._data_path, 'r')
	if file then
		local contents = file:read('*all')
		file:close()

		if contents and contents ~= '' then
			local ok, saved_settings = pcall(json.decode, contents)
			if ok and type(saved_settings) == 'table' then
				for k, v in pairs(saved_settings) do
					self.settings[k] = v
				end
			end
		end
	end

	-- Migrate the former boolean Headless Bulldozer toggle to the new
	-- difficulty selector (1 = Never Spawn, 2 = Normal, ... 8 = DS).
	if self.settings.UO_HDOZER == true then
		self.settings.UO_HDOZER = 2
	elseif self.settings.UO_HDOZER == false or self.settings.UO_HDOZER == nil then
		self.settings.UO_HDOZER = 1
	end

	-- Repair incomplete or invalid preferences before any difficulty
	-- comparison is performed. This also handles partial settings tables
	-- supplied by another hook or left by an older mod version.
	for key, default_value in pairs(UO_DEFAULT_SETTINGS) do
		local value = self.settings[key]
		if type(default_value) == 'number' then
			value = tonumber(value)
			if not value or value < 1 or value > 8 then
				value = default_value
			else
				value = math.floor(value)
			end
			self.settings[key] = value
		elseif type(default_value) == 'boolean' and type(value) ~= 'boolean' then
			self.settings[key] = default_value
		end
	end
end

local _UO = UnitedOffensive.settings

function UnitedOffensive:group_ai(categories, difficulty_index)
	UnitedOffensive:Load()
	-- Refresh the alias in case another hook replaced the settings table.
	_UO = UnitedOffensive.settings

	--UO Base start
	if difficulty_index == 8 then
		categories.FBI_swat_M4.unit_types.america = {
			Idstring("units/pd2_dlc_gitgud/characters/ene_zeal_swat/ene_zeal_swat"),
			Idstring("units/pd2_dlc_gitgud/characters/ene_zeal_swat/ene_zeal_swat")
		}
			if StreamHeist then
				categories.FBI_swat_R870.unit_types.america = {
					Idstring("units/pd2_dlc_gitgud/characters/ene_zeal_swat_2/ene_zeal_swat_2"),
					Idstring("units/pd2_dlc_gitgud/characters/ene_zeal_swat_2/ene_zeal_swat_2")
				}
			else
				categories.FBI_swat_R870.unit_types.america = {
					Idstring("units/pd2_dlc_gitgud/characters/ene_zeal_swat/ene_zeal_swat"),
					Idstring("units/pd2_dlc_gitgud/characters/ene_zeal_swat/ene_zeal_swat")
				}
			end
		categories.FBI_heavy_G36.unit_types.america = {
			Idstring("units/pd2_dlc_gitgud/characters/ene_zeal_swat_heavy/ene_zeal_swat_heavy"),
			Idstring("units/pd2_dlc_gitgud/characters/ene_zeal_swat_heavy/ene_zeal_swat_heavy")
		}
			if StreamHeist then
				categories.FBI_heavy_R870.unit_types.america = {
					Idstring("units/pd2_dlc_gitgud/characters/ene_zeal_swat_heavy_2/ene_zeal_swat_heavy_2"),
					Idstring("units/pd2_dlc_gitgud/characters/ene_zeal_swat_heavy_2/ene_zeal_swat_heavy_2")
				}
			else
				categories.FBI_heavy_R870.unit_types.america = {
					Idstring("units/pd2_dlc_gitgud/characters/ene_zeal_swat_heavy/ene_zeal_swat_heavy"),
					Idstring("units/pd2_dlc_gitgud/characters/ene_zeal_swat_heavy/ene_zeal_swat_heavy")
				}
			end
		categories.FBI_shield.unit_types.america = {
			Idstring("units/pd2_dlc_gitgud/characters/ene_zeal_swat_shield/ene_zeal_swat_shield")
		}
		categories.CS_tazer.unit_types.america = {
			Idstring("units/payday2/characters/ene_tazer_1/ene_tazer_1"),
			Idstring("units/pd2_dlc_gitgud/characters/ene_zeal_tazer/ene_zeal_tazer")
		}
		categories.FBI_tank.unit_types.america = {
			Idstring("units/payday2/characters/ene_bulldozer_1/ene_bulldozer_1"),
			Idstring("units/payday2/characters/ene_bulldozer_2/ene_bulldozer_2"),
			Idstring("units/payday2/characters/ene_bulldozer_3/ene_bulldozer_3"),
			Idstring("units/pd2_dlc_gitgud/characters/ene_zeal_bulldozer_2/ene_zeal_bulldozer_2"),
			Idstring("units/pd2_dlc_gitgud/characters/ene_zeal_bulldozer_3/ene_zeal_bulldozer_3"),
			Idstring("units/pd2_dlc_gitgud/characters/ene_zeal_bulldozer/ene_zeal_bulldozer"),
			Idstring("units/pd2_dlc_drm/characters/ene_bulldozer_minigun_classic/ene_bulldozer_minigun_classic"),
			Idstring("units/pd2_dlc_drm/characters/ene_bulldozer_minigun/ene_bulldozer_minigun"),
			Idstring("units/pd2_dlc_drm/characters/ene_bulldozer_medic/ene_bulldozer_medic")
		}
		categories.spooc.unit_types.america = {
			Idstring("units/payday2/characters/ene_spook_1/ene_spook_1"),
			Idstring("units/pd2_dlc_gitgud/characters/ene_zeal_cloaker/ene_zeal_cloaker")
		}
			if StreamHeist then 
			categories.medic_M4.unit_types.america = {
				Idstring("units/payday2/characters/ene_medic_m4/ene_medic_m4"),
				Idstring("units/pd2_dlc_gitgud/characters/ene_zeal_medic_m4/ene_zeal_medic_m4")
			}
			categories.medic_R870.unit_types.america = {
				Idstring("units/payday2/characters/ene_medic_r870/ene_medic_r870"),
				Idstring("units/pd2_dlc_gitgud/characters/ene_zeal_medic_r870/ene_zeal_medic_r870")
			}
			end
	elseif difficulty_index == 6 then
		categories.FBI_swat_M4.unit_types.america = {
			Idstring("units/payday2/characters/ene_city_swat_1/ene_city_swat_1"),
			Idstring("units/payday2/characters/ene_city_swat_3/ene_city_swat_3"),
			Idstring("units/payday2/characters/ene_city_swat_1/ene_city_swat_1"),
			Idstring("units/payday2/characters/ene_city_swat_3/ene_city_swat_3")
		}
		categories.FBI_swat_R870.unit_types.america = {
			Idstring("units/payday2/characters/ene_city_swat_r870/ene_city_swat_r870"),
			Idstring("units/payday2/characters/ene_city_swat_2/ene_city_swat_2"),
			Idstring("units/payday2/characters/ene_city_swat_r870/ene_city_swat_r870"),
			Idstring("units/payday2/characters/ene_city_swat_2/ene_city_swat_2")
		}
		categories.FBI_heavy_G36.unit_types.america = {
			Idstring("units/payday2/characters/ene_city_heavy_g36/ene_city_heavy_g36"),
			Idstring("units/payday2/characters/ene_city_heavy_g36/ene_city_heavy_g36")
		}
		categories.FBI_heavy_R870.unit_types.america = {
			Idstring("units/payday2/characters/ene_city_heavy_r870/ene_city_heavy_r870"),
			Idstring("units/payday2/characters/ene_city_heavy_r870/ene_city_heavy_r870")
		}
		categories.FBI_shield.unit_types.america = {
			Idstring("units/payday2/characters/ene_city_shield/ene_city_shield")
		}
		categories.FBI_tank.unit_types.america = {
			Idstring("units/payday2/characters/ene_bulldozer_1/ene_bulldozer_1"),
			Idstring("units/payday2/characters/ene_bulldozer_2/ene_bulldozer_2"),
			Idstring("units/payday2/characters/ene_bulldozer_3/ene_bulldozer_3")
		}
		categories.FBI_tank.unit_types.russia = {
			Idstring("units/pd2_dlc_mad/characters/ene_akan_fbi_tank_r870/ene_akan_fbi_tank_r870"),
			Idstring("units/pd2_dlc_mad/characters/ene_akan_fbi_tank_saiga/ene_akan_fbi_tank_saiga"),
			Idstring("units/pd2_dlc_mad/characters/ene_akan_fbi_tank_rpk_lmg/ene_akan_fbi_tank_rpk_lmg")
		}
		categories.FBI_tank.unit_types.zombie = {
			Idstring("units/pd2_dlc_hvh/characters/ene_bulldozer_hvh_1/ene_bulldozer_hvh_1"),
			Idstring("units/pd2_dlc_hvh/characters/ene_bulldozer_hvh_2/ene_bulldozer_hvh_2"),
			Idstring("units/pd2_dlc_hvh/characters/ene_bulldozer_hvh_3/ene_bulldozer_hvh_3")
		}
		categories.FBI_tank.unit_types.murkywater = {
			Idstring("units/pd2_dlc_bph/characters/ene_murkywater_bulldozer_2/ene_murkywater_bulldozer_2"),
			Idstring("units/pd2_dlc_bph/characters/ene_murkywater_bulldozer_3/ene_murkywater_bulldozer_3"),
			Idstring("units/pd2_dlc_bph/characters/ene_murkywater_bulldozer_4/ene_murkywater_bulldozer_4")
		}
		categories.FBI_tank.unit_types.federales = {
			Idstring("units/pd2_dlc_bex/characters/ene_swat_dozer_policia_federale_r870/ene_swat_dozer_policia_federale_r870"),
			Idstring("units/pd2_dlc_bex/characters/ene_swat_dozer_policia_federale_saiga/ene_swat_dozer_policia_federale_saiga"),
			Idstring("units/pd2_dlc_bex/characters/ene_swat_dozer_policia_federale_m249/ene_swat_dozer_policia_federale_m249")
		}
	elseif difficulty_index >= 6 then -- I decided to remove Old Gensec Weapons option and make them spawn as default instead
		categories.FBI_swat_M4.unit_types.america = {
			Idstring("units/payday2/characters/ene_city_swat_1/ene_city_swat_1"),
			Idstring("units/payday2/characters/ene_city_swat_3/ene_city_swat_3"),
			Idstring("units/payday2/characters/ene_city_swat_1/ene_city_swat_1"),
			Idstring("units/payday2/characters/ene_city_swat_3/ene_city_swat_3")
		}
		categories.FBI_swat_R870.unit_types.america = {
			Idstring("units/payday2/characters/ene_city_swat_r870/ene_city_swat_r870"),
			Idstring("units/payday2/characters/ene_city_swat_2/ene_city_swat_2"),
			Idstring("units/payday2/characters/ene_city_swat_r870/ene_city_swat_r870"),
			Idstring("units/payday2/characters/ene_city_swat_2/ene_city_swat_2")
		}
		categories.FBI_heavy_G36.unit_types.america = {
			Idstring("units/payday2/characters/ene_city_heavy_g36/ene_city_heavy_g36"),
			Idstring("units/payday2/characters/ene_city_heavy_g36/ene_city_heavy_g36")
		}
		categories.FBI_heavy_R870.unit_types.america = {
			Idstring("units/payday2/characters/ene_city_heavy_r870/ene_city_heavy_r870"),
			Idstring("units/payday2/characters/ene_city_heavy_r870/ene_city_heavy_r870")
		}
		categories.FBI_shield.unit_types.america = {
			Idstring("units/payday2/characters/ene_city_shield/ene_city_shield")
		}
	elseif difficulty_index >= 4 then
		categories.FBI_swat_M4.unit_types.america = {
			Idstring("units/payday2/characters/ene_fbi_swat_1/ene_fbi_swat_1"),
			Idstring("units/payday2/characters/ene_fbi_swat_1/ene_fbi_swat_1")
		}
		categories.FBI_swat_R870.unit_types.america = {
			Idstring("units/payday2/characters/ene_fbi_swat_2/ene_fbi_swat_2"),
			Idstring("units/payday2/characters/ene_fbi_swat_2/ene_fbi_swat_2")
		}
		categories.FBI_heavy_G36.unit_types.america = {
			Idstring("units/payday2/characters/ene_fbi_heavy_1/ene_fbi_heavy_1"),
			Idstring("units/payday2/characters/ene_fbi_heavy_1/ene_fbi_heavy_1")
		}
		categories.FBI_heavy_R870.unit_types.america = {
			Idstring("units/payday2/characters/ene_fbi_heavy_r870/ene_fbi_heavy_r870"),
			Idstring("units/payday2/characters/ene_fbi_heavy_r870/ene_fbi_heavy_r870")
		}
		categories.FBI_shield.unit_types.america = {
			Idstring("units/payday2/characters/ene_shield_1/ene_shield_1")
		}
		categories.FBI_tank.unit_types.america = {
			Idstring("units/payday2/characters/ene_bulldozer_1/ene_bulldozer_1"),
			Idstring("units/payday2/characters/ene_bulldozer_2/ene_bulldozer_2")
		}
	else  -- This should fix FBI shield random appear in spawngroup unless with setting
		categories.FBI_swat_M4.unit_types.america = {
			Idstring("units/payday2/characters/ene_swat_1/ene_swat_1"),
			Idstring("units/payday2/characters/ene_swat_1/ene_swat_1")
		}
		categories.FBI_swat_R870.unit_types.america = {
			Idstring("units/payday2/characters/ene_swat_2/ene_swat_2"),
			Idstring("units/payday2/characters/ene_swat_2/ene_swat_2")
		}
		categories.FBI_heavy_G36.unit_types.america = {
			Idstring("units/payday2/characters/ene_swat_heavy_1/ene_swat_heavy_1"),
			Idstring("units/payday2/characters/ene_swat_heavy_1/ene_swat_heavy_1")
		}
		categories.FBI_heavy_R870.unit_types.america = {
			Idstring("units/payday2/characters/ene_swat_heavy_r870/ene_swat_heavy_r870"),
			Idstring("units/payday2/characters/ene_swat_heavy_r870/ene_swat_heavy_r870")
		}
		categories.FBI_shield.unit_types.america = {
			Idstring("units/payday2/characters/ene_shield_2/ene_shield_2")
		}
		categories.FBI_tank.unit_types.america = {
			Idstring("units/payday2/characters/ene_bulldozer_1/ene_bulldozer_1")
		}
	end--america

	--other enemy types still use united offensive feature since it's lack of variants (along with fix Gensec shotgunner random appear in murkywater spawngroup)
	if difficulty_index >= 6 then
		categories.FBI_swat_M4.unit_types.russia = {
			Idstring("units/pd2_dlc_mad/characters/ene_akan_cs_swat_ak47_ass/ene_akan_cs_swat_ak47_ass"),
			Idstring("units/pd2_dlc_mad/characters/ene_akan_cs_swat_ak47_ass/ene_akan_cs_swat_ak47_ass"),
			Idstring("units/pd2_dlc_mad/characters/ene_akan_fbi_swat_ak47_ass/ene_akan_fbi_swat_ak47_ass"),
			Idstring("units/pd2_dlc_mad/characters/ene_akan_fbi_swat_ak47_ass/ene_akan_fbi_swat_ak47_ass"),
			Idstring("units/pd2_dlc_mad/characters/ene_akan_fbi_swat_dw_ak47_ass/ene_akan_fbi_swat_dw_ak47_ass"),
			Idstring("units/pd2_dlc_mad/characters/ene_akan_fbi_swat_dw_ak47_ass/ene_akan_fbi_swat_dw_ak47_ass")
		}
		categories.FBI_swat_R870.unit_types.russia = {
			Idstring("units/pd2_dlc_mad/characters/ene_akan_cs_swat_r870/ene_akan_cs_swat_r870"),
			Idstring("units/pd2_dlc_mad/characters/ene_akan_cs_swat_r870/ene_akan_cs_swat_r870"),
			Idstring("units/pd2_dlc_mad/characters/ene_akan_fbi_swat_r870/ene_akan_fbi_swat_r870"),
			Idstring("units/pd2_dlc_mad/characters/ene_akan_fbi_swat_r870/ene_akan_fbi_swat_r870"),
			Idstring("units/pd2_dlc_mad/characters/ene_akan_fbi_swat_dw_r870/ene_akan_fbi_swat_dw_r870"),
			Idstring("units/pd2_dlc_mad/characters/ene_akan_fbi_swat_dw_r870/ene_akan_fbi_swat_dw_r870")
		}
		categories.FBI_heavy_G36.unit_types.russia = {
			Idstring("units/pd2_dlc_mad/characters/ene_akan_cs_heavy_ak47_ass/ene_akan_cs_heavy_ak47_ass"),
			Idstring("units/pd2_dlc_mad/characters/ene_akan_cs_heavy_ak47_ass/ene_akan_cs_heavy_ak47_ass"),
			Idstring("units/pd2_dlc_mad/characters/ene_akan_fbi_heavy_g36/ene_akan_fbi_heavy_g36"),
			Idstring("units/pd2_dlc_mad/characters/ene_akan_fbi_heavy_g36/ene_akan_fbi_heavy_g36")
		}
		categories.FBI_heavy_R870.unit_types.russia = {
			Idstring("units/pd2_dlc_mad/characters/ene_akan_cs_heavy_r870/ene_akan_cs_heavy_r870"),
			Idstring("units/pd2_dlc_mad/characters/ene_akan_cs_heavy_r870/ene_akan_cs_heavy_r870"),
			Idstring("units/pd2_dlc_mad/characters/ene_akan_fbi_heavy_r870/ene_akan_fbi_heavy_r870"),
			Idstring("units/pd2_dlc_mad/characters/ene_akan_fbi_heavy_r870/ene_akan_fbi_heavy_r870")
		}
		categories.FBI_shield.unit_types.russia = {
			Idstring("units/pd2_dlc_mad/characters/ene_akan_cs_shield_c45/ene_akan_cs_shield_c45"),
			Idstring("units/pd2_dlc_mad/characters/ene_akan_fbi_shield_sr2_smg/ene_akan_fbi_shield_sr2_smg"),
			Idstring("units/pd2_dlc_mad/characters/ene_akan_fbi_shield_dw_sr2_smg/ene_akan_fbi_shield_dw_sr2_smg")
		}
		categories.FBI_swat_M4.unit_types.murkywater = {
			Idstring("units/pd2_dlc_bph/characters/ene_murkywater_light/ene_murkywater_light"),
			Idstring("units/pd2_dlc_bph/characters/ene_murkywater_light/ene_murkywater_light"),
			Idstring("units/pd2_dlc_bph/characters/ene_murkywater_light_fbi/ene_murkywater_light_fbi"),
			Idstring("units/pd2_dlc_bph/characters/ene_murkywater_light_fbi/ene_murkywater_light_fbi"),
			Idstring("units/pd2_dlc_bph/characters/ene_murkywater_light_city/ene_murkywater_light_city"),
			Idstring("units/pd2_dlc_bph/characters/ene_murkywater_light_city/ene_murkywater_light_city")
		}
		categories.FBI_swat_R870.unit_types.murkywater = {
			Idstring("units/pd2_dlc_bph/characters/ene_murkywater_light_r870/ene_murkywater_light_r870"),
			Idstring("units/pd2_dlc_bph/characters/ene_murkywater_light_r870/ene_murkywater_light_r870"),
			Idstring("units/pd2_dlc_bph/characters/ene_murkywater_light_fbi_r870/ene_murkywater_light_fbi_r870"),
			Idstring("units/pd2_dlc_bph/characters/ene_murkywater_light_fbi_r870/ene_murkywater_light_fbi_r870"),
			Idstring("units/pd2_dlc_bph/characters/ene_murkywater_light_city_r870/ene_murkywater_light_city_r870"),
			Idstring("units/pd2_dlc_bph/characters/ene_murkywater_light_city_r870/ene_murkywater_light_city_r870")
		}
		categories.FBI_heavy_G36.unit_types.murkywater = {
			Idstring("units/pd2_dlc_bph/characters/ene_murkywater_heavy/ene_murkywater_heavy"),
			Idstring("units/pd2_dlc_bph/characters/ene_murkywater_heavy/ene_murkywater_heavy"),
			Idstring("units/pd2_dlc_bph/characters/ene_murkywater_heavy_g36/ene_murkywater_heavy_g36"),
			Idstring("units/pd2_dlc_bph/characters/ene_murkywater_heavy_g36/ene_murkywater_heavy_g36")
		}
		categories.FBI_heavy_R870.unit_types.murkywater = {
			Idstring("units/pd2_dlc_bph/characters/ene_murkywater_heavy_shotgun/ene_murkywater_heavy_shotgun"),
			Idstring("units/pd2_dlc_bph/characters/ene_murkywater_heavy_shotgun/ene_murkywater_heavy_shotgun")
		}
		categories.FBI_swat_M4.unit_types.federales = {
			Idstring("units/pd2_dlc_bex/characters/ene_swat_policia_federale/ene_swat_policia_federale"),
			Idstring("units/pd2_dlc_bex/characters/ene_swat_policia_federale/ene_swat_policia_federale"),
			Idstring("units/pd2_dlc_bex/characters/ene_swat_policia_federale_fbi/ene_swat_policia_federale_fbi"),
			Idstring("units/pd2_dlc_bex/characters/ene_swat_policia_federale_fbi/ene_swat_policia_federale_fbi"),
			Idstring("units/pd2_dlc_bex/characters/ene_swat_policia_federale_city/ene_swat_policia_federale_city"),
			Idstring("units/pd2_dlc_bex/characters/ene_swat_policia_federale_city/ene_swat_policia_federale_city")
		}
		categories.FBI_swat_R870.unit_types.federales = {
			Idstring("units/pd2_dlc_bex/characters/ene_swat_policia_federale_r870/ene_swat_policia_federale_r870"),
			Idstring("units/pd2_dlc_bex/characters/ene_swat_policia_federale_r870/ene_swat_policia_federale_r870"),
			Idstring("units/pd2_dlc_bex/characters/ene_swat_policia_federale_fbi_r870/ene_swat_policia_federale_fbi_r870"),
			Idstring("units/pd2_dlc_bex/characters/ene_swat_policia_federale_fbi_r870/ene_swat_policia_federale_fbi_r870"),
			Idstring("units/pd2_dlc_bex/characters/ene_swat_policia_federale_city_r870/ene_swat_policia_federale_city_r870"),
			Idstring("units/pd2_dlc_bex/characters/ene_swat_policia_federale_city_r870/ene_swat_policia_federale_city_r870")
		}
		categories.FBI_heavy_G36.unit_types.federales = {
			Idstring("units/pd2_dlc_bex/characters/ene_swat_heavy_policia_federale/ene_swat_heavy_policia_federale"),
			Idstring("units/pd2_dlc_bex/characters/ene_swat_heavy_policia_federale/ene_swat_heavy_policia_federale"),
			Idstring("units/pd2_dlc_bex/characters/ene_swat_heavy_policia_federale_g36/ene_swat_heavy_policia_federale_g36"),
			Idstring("units/pd2_dlc_bex/characters/ene_swat_heavy_policia_federale_g36/ene_swat_heavy_policia_federale_g36"),
			Idstring("units/pd2_dlc_bex/characters/ene_swat_heavy_policia_federale_fbi/ene_swat_heavy_policia_federale_fbi"),
			Idstring("units/pd2_dlc_bex/characters/ene_swat_heavy_policia_federale_fbi/ene_swat_heavy_policia_federale_fbi"),
			Idstring("units/pd2_dlc_bex/characters/ene_swat_heavy_policia_federale_fbi_g36/ene_swat_heavy_policia_federale_fbi_g36"),
			Idstring("units/pd2_dlc_bex/characters/ene_swat_heavy_policia_federale_fbi_g36/ene_swat_heavy_policia_federale_fbi_g36")
		}
		categories.FBI_heavy_R870.unit_types.federales = {
			Idstring("units/pd2_dlc_bex/characters/ene_swat_heavy_policia_federale_r870/ene_swat_heavy_policia_federale_r870"),
			Idstring("units/pd2_dlc_bex/characters/ene_swat_heavy_policia_federale_r870/ene_swat_heavy_policia_federale_r870"),
			Idstring("units/pd2_dlc_bex/characters/ene_swat_heavy_policia_federale_fbi_r870/ene_swat_heavy_policia_federale_fbi_r870"),
			Idstring("units/pd2_dlc_bex/characters/ene_swat_heavy_policia_federale_fbi_r870/ene_swat_heavy_policia_federale_fbi_r870")
		}
		categories.FBI_shield.unit_types.federales = {
			Idstring("units/pd2_dlc_bex/characters/ene_swat_shield_policia_federale_c45/ene_swat_shield_policia_federale_c45"),
			Idstring("units/pd2_dlc_bex/characters/ene_swat_shield_policia_federale_mp9/ene_swat_shield_policia_federale_mp9")
		}
	elseif difficulty_index >= 4 then
		categories.FBI_swat_M4.unit_types.russia = {
			Idstring("units/pd2_dlc_mad/characters/ene_akan_cs_swat_ak47_ass/ene_akan_cs_swat_ak47_ass"),
			Idstring("units/pd2_dlc_mad/characters/ene_akan_cs_swat_ak47_ass/ene_akan_cs_swat_ak47_ass"),
			Idstring("units/pd2_dlc_mad/characters/ene_akan_fbi_swat_ak47_ass/ene_akan_fbi_swat_ak47_ass"),
			Idstring("units/pd2_dlc_mad/characters/ene_akan_fbi_swat_ak47_ass/ene_akan_fbi_swat_ak47_ass")
		}
		categories.FBI_swat_R870.unit_types.russia = {
			Idstring("units/pd2_dlc_mad/characters/ene_akan_cs_swat_r870/ene_akan_cs_swat_r870"),
			Idstring("units/pd2_dlc_mad/characters/ene_akan_cs_swat_r870/ene_akan_cs_swat_r870"),
			Idstring("units/pd2_dlc_mad/characters/ene_akan_fbi_swat_r870/ene_akan_fbi_swat_r870"),
			Idstring("units/pd2_dlc_mad/characters/ene_akan_fbi_swat_r870/ene_akan_fbi_swat_r870")
		}
		categories.FBI_heavy_G36.unit_types.russia = {
			Idstring("units/pd2_dlc_mad/characters/ene_akan_cs_heavy_ak47_ass/ene_akan_cs_heavy_ak47_ass"),
			Idstring("units/pd2_dlc_mad/characters/ene_akan_fbi_heavy_g36/ene_akan_fbi_heavy_g36"),
			Idstring("units/pd2_dlc_mad/characters/ene_akan_cs_heavy_ak47_ass/ene_akan_cs_heavy_ak47_ass"),
			Idstring("units/pd2_dlc_mad/characters/ene_akan_fbi_heavy_g36/ene_akan_fbi_heavy_g36")
		}
		categories.FBI_heavy_R870.unit_types.russia = {
			Idstring("units/pd2_dlc_mad/characters/ene_akan_cs_heavy_r870/ene_akan_cs_heavy_r870"),
			Idstring("units/pd2_dlc_mad/characters/ene_akan_fbi_heavy_r870/ene_akan_fbi_heavy_r870"),
			Idstring("units/pd2_dlc_mad/characters/ene_akan_cs_heavy_r870/ene_akan_cs_heavy_r870"),
			Idstring("units/pd2_dlc_mad/characters/ene_akan_fbi_heavy_r870/ene_akan_fbi_heavy_r870")
		}
		categories.FBI_shield.unit_types.russia = {
			Idstring("units/pd2_dlc_mad/characters/ene_akan_cs_shield_c45/ene_akan_cs_shield_c45"),
			Idstring("units/pd2_dlc_mad/characters/ene_akan_fbi_shield_sr2_smg/ene_akan_fbi_shield_sr2_smg")
		}
		categories.FBI_tank.unit_types.russia = {
			Idstring("units/pd2_dlc_mad/characters/ene_akan_fbi_tank_r870/ene_akan_fbi_tank_r870"),
			Idstring("units/pd2_dlc_mad/characters/ene_akan_fbi_tank_saiga/ene_akan_fbi_tank_saiga")
		}
		categories.FBI_swat_M4.unit_types.murkywater = {
			Idstring("units/pd2_dlc_bph/characters/ene_murkywater_light/ene_murkywater_light"),
			Idstring("units/pd2_dlc_bph/characters/ene_murkywater_light/ene_murkywater_light"),
			Idstring("units/pd2_dlc_bph/characters/ene_murkywater_light_fbi/ene_murkywater_light_fbi"),
			Idstring("units/pd2_dlc_bph/characters/ene_murkywater_light_fbi/ene_murkywater_light_fbi")
		}
		categories.FBI_swat_R870.unit_types.murkywater = {
			Idstring("units/pd2_dlc_bph/characters/ene_murkywater_light_r870/ene_murkywater_light_r870"),
			Idstring("units/pd2_dlc_bph/characters/ene_murkywater_light_r870/ene_murkywater_light_r870"),
			Idstring("units/pd2_dlc_bph/characters/ene_murkywater_light_fbi_r870/ene_murkywater_light_fbi_r870"),
			Idstring("units/pd2_dlc_bph/characters/ene_murkywater_light_fbi_r870/ene_murkywater_light_fbi_r870")
		}
		categories.FBI_heavy_G36.unit_types.murkywater = {
			Idstring("units/pd2_dlc_bph/characters/ene_murkywater_heavy/ene_murkywater_heavy"),
			Idstring("units/pd2_dlc_bph/characters/ene_murkywater_heavy_g36/ene_murkywater_heavy_g36"),
			Idstring("units/pd2_dlc_bph/characters/ene_murkywater_heavy/ene_murkywater_heavy"),
			Idstring("units/pd2_dlc_bph/characters/ene_murkywater_heavy_g36/ene_murkywater_heavy_g36")
		}
		categories.FBI_heavy_R870.unit_types.murkywater = {
			Idstring("units/pd2_dlc_bph/characters/ene_murkywater_heavy_shotgun/ene_murkywater_heavy_shotgun"),
			Idstring("units/pd2_dlc_bph/characters/ene_murkywater_heavy_shotgun/ene_murkywater_heavy_shotgun")
		}
		categories.FBI_tank.unit_types.murkywater = {
			Idstring("units/pd2_dlc_bph/characters/ene_murkywater_bulldozer_2/ene_murkywater_bulldozer_2"),
			Idstring("units/pd2_dlc_bph/characters/ene_murkywater_bulldozer_3/ene_murkywater_bulldozer_3")
		}
		categories.FBI_swat_M4.unit_types.federales = {
			Idstring("units/pd2_dlc_bex/characters/ene_swat_policia_federale/ene_swat_policia_federale"),
			Idstring("units/pd2_dlc_bex/characters/ene_swat_policia_federale/ene_swat_policia_federale"),
			Idstring("units/pd2_dlc_bex/characters/ene_swat_policia_federale_fbi/ene_swat_policia_federale_fbi"),
			Idstring("units/pd2_dlc_bex/characters/ene_swat_policia_federale_fbi/ene_swat_policia_federale_fbi")
		}
		categories.FBI_swat_R870.unit_types.federales = {
			Idstring("units/pd2_dlc_bex/characters/ene_swat_policia_federale_r870/ene_swat_policia_federale_r870"),
			Idstring("units/pd2_dlc_bex/characters/ene_swat_policia_federale_r870/ene_swat_policia_federale_r870"),
			Idstring("units/pd2_dlc_bex/characters/ene_swat_policia_federale_fbi_r870/ene_swat_policia_federale_fbi_r870"),
			Idstring("units/pd2_dlc_bex/characters/ene_swat_policia_federale_fbi_r870/ene_swat_policia_federale_fbi_r870")
		}
		categories.FBI_heavy_G36.unit_types.federales = {
			Idstring("units/pd2_dlc_bex/characters/ene_swat_heavy_policia_federale/ene_swat_heavy_policia_federale"),
			Idstring("units/pd2_dlc_bex/characters/ene_swat_heavy_policia_federale/ene_swat_heavy_policia_federale"),
			Idstring("units/pd2_dlc_bex/characters/ene_swat_heavy_policia_federale_fbi/ene_swat_heavy_policia_federale_fbi"),
			Idstring("units/pd2_dlc_bex/characters/ene_swat_heavy_policia_federale_fbi/ene_swat_heavy_policia_federale_fbi")
		}
		categories.FBI_heavy_R870.unit_types.federales = {
			Idstring("units/pd2_dlc_bex/characters/ene_swat_heavy_policia_federale_r870/ene_swat_heavy_policia_federale_r870"),
			Idstring("units/pd2_dlc_bex/characters/ene_swat_heavy_policia_federale_fbi_r870/ene_swat_heavy_policia_federale_fbi_r870"),
			Idstring("units/pd2_dlc_bex/characters/ene_swat_heavy_policia_federale_r870/ene_swat_heavy_policia_federale_r870"),
			Idstring("units/pd2_dlc_bex/characters/ene_swat_heavy_policia_federale_fbi_r870/ene_swat_heavy_policia_federale_fbi_r870")
		}
		categories.FBI_shield.unit_types.federales = {
			Idstring("units/pd2_dlc_bex/characters/ene_swat_shield_policia_federale_c45/ene_swat_shield_policia_federale_c45"),
			Idstring("units/pd2_dlc_bex/characters/ene_swat_shield_policia_federale_mp9/ene_swat_shield_policia_federale_mp9")
		}
		categories.FBI_tank.unit_types.federales = {
			Idstring("units/pd2_dlc_bex/characters/ene_swat_dozer_policia_federale_r870/ene_swat_dozer_policia_federale_r870"),
			Idstring("units/pd2_dlc_bex/characters/ene_swat_dozer_policia_federale_saiga/ene_swat_dozer_policia_federale_saiga")
		}
	else
		categories.FBI_swat_M4.unit_types.russia = {
			Idstring("units/pd2_dlc_mad/characters/ene_akan_cs_swat_ak47_ass/ene_akan_cs_swat_ak47_ass"),
			Idstring("units/pd2_dlc_mad/characters/ene_akan_cs_swat_ak47_ass/ene_akan_cs_swat_ak47_ass")
		}
		categories.FBI_swat_R870.unit_types.russia = {
			Idstring("units/pd2_dlc_mad/characters/ene_akan_cs_swat_r870/ene_akan_cs_swat_r870"),
			Idstring("units/pd2_dlc_mad/characters/ene_akan_cs_swat_r870/ene_akan_cs_swat_r870")
		}
		categories.FBI_heavy_G36.unit_types.russia = {
			Idstring("units/pd2_dlc_mad/characters/ene_akan_cs_heavy_ak47_ass/ene_akan_cs_heavy_ak47_ass"),
			Idstring("units/pd2_dlc_mad/characters/ene_akan_cs_heavy_ak47_ass/ene_akan_cs_heavy_ak47_ass")
		}
		categories.FBI_heavy_R870.unit_types.russia = {
			Idstring("units/pd2_dlc_mad/characters/ene_akan_cs_heavy_r870/ene_akan_cs_heavy_r870"),
			Idstring("units/pd2_dlc_mad/characters/ene_akan_cs_heavy_r870/ene_akan_cs_heavy_r870")
		}
		categories.FBI_shield.unit_types.russia = {
			Idstring("units/pd2_dlc_mad/characters/ene_akan_cs_shield_c45/ene_akan_cs_shield_c45")
		}
		categories.FBI_tank.unit_types.russia = {
			Idstring("units/pd2_dlc_mad/characters/ene_akan_fbi_tank_r870/ene_akan_fbi_tank_r870")
		}
		categories.FBI_swat_M4.unit_types.murkywater = {
			Idstring("units/pd2_dlc_bph/characters/ene_murkywater_light/ene_murkywater_light"),
			Idstring("units/pd2_dlc_bph/characters/ene_murkywater_light/ene_murkywater_light")
		}
		categories.FBI_swat_R870.unit_types.murkywater = {
			Idstring("units/pd2_dlc_bph/characters/ene_murkywater_light_r870/ene_murkywater_light_r870"),
			Idstring("units/pd2_dlc_bph/characters/ene_murkywater_light_r870/ene_murkywater_light_r870")
		}
		categories.FBI_heavy_G36.unit_types.murkywater = {
			Idstring("units/pd2_dlc_bph/characters/ene_murkywater_heavy/ene_murkywater_heavy"),
			Idstring("units/pd2_dlc_bph/characters/ene_murkywater_heavy/ene_murkywater_heavy")
		}
		categories.FBI_heavy_R870.unit_types.murkywater = {
			Idstring("units/pd2_dlc_bph/characters/ene_murkywater_heavy_shotgun/ene_murkywater_heavy_shotgun"),
			Idstring("units/pd2_dlc_bph/characters/ene_murkywater_heavy_shotgun/ene_murkywater_heavy_shotgun")
		}
		categories.FBI_tank.unit_types.murkywater = {
			Idstring("units/pd2_dlc_bph/characters/ene_murkywater_bulldozer_2/ene_murkywater_bulldozer_2")
		}
		categories.FBI_swat_M4.unit_types.federales = {
			Idstring("units/pd2_dlc_bex/characters/ene_swat_policia_federale/ene_swat_policia_federale"),
			Idstring("units/pd2_dlc_bex/characters/ene_swat_policia_federale/ene_swat_policia_federale")
		}
		categories.FBI_swat_R870.unit_types.federales = {
			Idstring("units/pd2_dlc_bex/characters/ene_swat_policia_federale_r870/ene_swat_policia_federale_r870"),
			Idstring("units/pd2_dlc_bex/characters/ene_swat_policia_federale_r870/ene_swat_policia_federale_r870")
		}
		categories.FBI_heavy_G36.unit_types.federales = {
			Idstring("units/pd2_dlc_bex/characters/ene_swat_heavy_policia_federale/ene_swat_heavy_policia_federale"),
			Idstring("units/pd2_dlc_bex/characters/ene_swat_heavy_policia_federale/ene_swat_heavy_policia_federale")
		}
		categories.FBI_heavy_R870.unit_types.federales = {
			Idstring("units/pd2_dlc_bex/characters/ene_swat_heavy_policia_federale_r870/ene_swat_heavy_policia_federale_r870"),
			Idstring("units/pd2_dlc_bex/characters/ene_swat_heavy_policia_federale_r870/ene_swat_heavy_policia_federale_r870")
		}
		categories.FBI_shield.unit_types.federales = {
			Idstring("units/pd2_dlc_bex/characters/ene_swat_shield_policia_federale_c45/ene_swat_shield_policia_federale_c45")
		}
		categories.FBI_tank.unit_types.federales = {
			Idstring("units/pd2_dlc_bex/characters/ene_swat_dozer_policia_federale_r870/ene_swat_dozer_policia_federale_r870")
		}
	end--russia, murkywater, and federales

	if difficulty_index >=4 then
		categories.FBI_swat_M4.unit_types.zombie = {
			Idstring("units/pd2_dlc_hvh/characters/ene_swat_hvh_1/ene_swat_hvh_1"),
			Idstring("units/pd2_dlc_hvh/characters/ene_swat_hvh_1/ene_swat_hvh_1"),
			Idstring("units/pd2_dlc_hvh/characters/ene_fbi_swat_hvh_1/ene_fbi_swat_hvh_1"),
			Idstring("units/pd2_dlc_hvh/characters/ene_fbi_swat_hvh_1/ene_fbi_swat_hvh_1")
		}
		categories.FBI_swat_R870.unit_types.zombie = {
			Idstring("units/pd2_dlc_hvh/characters/ene_swat_hvh_2/ene_swat_hvh_2"),
			Idstring("units/pd2_dlc_hvh/characters/ene_swat_hvh_2/ene_swat_hvh_2"),
			Idstring("units/pd2_dlc_hvh/characters/ene_fbi_swat_hvh_2/ene_fbi_swat_hvh_2"),
			Idstring("units/pd2_dlc_hvh/characters/ene_fbi_swat_hvh_2/ene_fbi_swat_hvh_2")
		}
		categories.FBI_heavy_G36.unit_types.zombie = {
			Idstring("units/pd2_dlc_hvh/characters/ene_swat_heavy_hvh_1/ene_swat_heavy_hvh_1"),
			Idstring("units/pd2_dlc_hvh/characters/ene_fbi_heavy_hvh_1/ene_fbi_heavy_hvh_1"),
			Idstring("units/pd2_dlc_hvh/characters/ene_swat_heavy_hvh_1/ene_swat_heavy_hvh_1"),
			Idstring("units/pd2_dlc_hvh/characters/ene_fbi_heavy_hvh_1/ene_fbi_heavy_hvh_1")
		}
		categories.FBI_heavy_R870.unit_types.zombie = {
			Idstring("units/pd2_dlc_hvh/characters/ene_swat_heavy_hvh_r870/ene_swat_heavy_hvh_r870"),
			Idstring("units/pd2_dlc_hvh/characters/ene_fbi_heavy_hvh_r870/ene_fbi_heavy_hvh_r870"),
			Idstring("units/pd2_dlc_hvh/characters/ene_swat_heavy_hvh_r870/ene_swat_heavy_hvh_r870"),
			Idstring("units/pd2_dlc_hvh/characters/ene_fbi_heavy_hvh_r870/ene_fbi_heavy_hvh_r870")
		}
		categories.FBI_shield.unit_types.zombie = {
			Idstring("units/pd2_dlc_hvh/characters/ene_shield_hvh_2/ene_shield_hvh_2"),
			Idstring("units/pd2_dlc_hvh/characters/ene_shield_hvh_1/ene_shield_hvh_1")
		}
		categories.FBI_tank.unit_types.zombie = {
			Idstring("units/pd2_dlc_hvh/characters/ene_bulldozer_hvh_1/ene_bulldozer_hvh_1"),
			Idstring("units/pd2_dlc_hvh/characters/ene_bulldozer_hvh_2/ene_bulldozer_hvh_2")
		}
	else
		categories.FBI_swat_M4.unit_types.zombie = {
			Idstring("units/pd2_dlc_hvh/characters/ene_swat_hvh_1/ene_swat_hvh_1"),
			Idstring("units/pd2_dlc_hvh/characters/ene_swat_hvh_1/ene_swat_hvh_1")
		}
		categories.FBI_swat_R870.unit_types.zombie = {
			Idstring("units/pd2_dlc_hvh/characters/ene_swat_hvh_2/ene_swat_hvh_2"),
			Idstring("units/pd2_dlc_hvh/characters/ene_swat_hvh_2/ene_swat_hvh_2")
		}
		categories.FBI_heavy_G36.unit_types.zombie = {
			Idstring("units/pd2_dlc_hvh/characters/ene_swat_heavy_hvh_1/ene_swat_heavy_hvh_1"),
			Idstring("units/pd2_dlc_hvh/characters/ene_swat_heavy_hvh_1/ene_swat_heavy_hvh_1")
		}
		categories.FBI_heavy_R870.unit_types.zombie = {
			Idstring("units/pd2_dlc_hvh/characters/ene_swat_heavy_hvh_r870/ene_swat_heavy_hvh_r870"),
			Idstring("units/pd2_dlc_hvh/characters/ene_swat_heavy_hvh_r870/ene_swat_heavy_hvh_r870")
		}
		categories.FBI_shield.unit_types.zombie = {
			Idstring("units/pd2_dlc_hvh/characters/ene_shield_hvh_2/ene_shield_hvh_2")
		}
		categories.FBI_tank.unit_types.zombie = {
			Idstring("units/pd2_dlc_hvh/characters/ene_bulldozer_hvh_1/ene_bulldozer_hvh_1")
		}
	end--zombie
	--UO Base end

	--UO Plus start
	if _UO.UO_PO ~= 1 and difficulty_index >= _UO.UO_PO then
		--Police Officer
		table.insert(categories.FBI_swat_M4.unit_types.america, Idstring("units/payday2/characters/ene_cop_2/ene_cop_2"))
		table.insert(categories.FBI_swat_R870.unit_types.america, Idstring("units/payday2/characters/ene_cop_2/ene_cop_2"))
		table.insert(categories.FBI_heavy_G36.unit_types.america, Idstring("units/payday2/characters/ene_cop_2/ene_cop_2"))
		table.insert(categories.FBI_heavy_R870.unit_types.america, Idstring("units/payday2/characters/ene_cop_2/ene_cop_2"))
		table.insert(categories.FBI_swat_M4.unit_types.america, Idstring("units/payday2/characters/ene_cop_1/ene_cop_1"))
		table.insert(categories.FBI_swat_R870.unit_types.america, Idstring("units/payday2/characters/ene_cop_1/ene_cop_1"))
		table.insert(categories.FBI_heavy_G36.unit_types.america, Idstring("units/payday2/characters/ene_cop_1/ene_cop_1"))
		table.insert(categories.FBI_heavy_R870.unit_types.america, Idstring("units/payday2/characters/ene_cop_1/ene_cop_1"))
		table.insert(categories.FBI_swat_M4.unit_types.america, Idstring("units/payday2/characters/ene_cop_3/ene_cop_3"))
		table.insert(categories.FBI_swat_R870.unit_types.america, Idstring("units/payday2/characters/ene_cop_3/ene_cop_3"))
		table.insert(categories.FBI_heavy_G36.unit_types.america, Idstring("units/payday2/characters/ene_cop_3/ene_cop_3"))
		table.insert(categories.FBI_heavy_R870.unit_types.america, Idstring("units/payday2/characters/ene_cop_3/ene_cop_3"))
		table.insert(categories.FBI_swat_M4.unit_types.america, Idstring("units/payday2/characters/ene_cop_4/ene_cop_4"))
		table.insert(categories.FBI_swat_R870.unit_types.america, Idstring("units/payday2/characters/ene_cop_4/ene_cop_4"))
		table.insert(categories.FBI_heavy_G36.unit_types.america, Idstring("units/payday2/characters/ene_cop_4/ene_cop_4"))
		table.insert(categories.FBI_heavy_R870.unit_types.america, Idstring("units/payday2/characters/ene_cop_4/ene_cop_4"))
		table.insert(categories.FBI_swat_M4.unit_types.russia, Idstring("units/pd2_dlc_mad/characters/ene_akan_cs_cop_akmsu_smg/ene_akan_cs_cop_akmsu_smg"))
		table.insert(categories.FBI_swat_R870.unit_types.russia, Idstring("units/pd2_dlc_mad/characters/ene_akan_cs_cop_akmsu_smg/ene_akan_cs_cop_akmsu_smg"))
		table.insert(categories.FBI_heavy_G36.unit_types.russia, Idstring("units/pd2_dlc_mad/characters/ene_akan_cs_cop_akmsu_smg/ene_akan_cs_cop_akmsu_smg"))
		table.insert(categories.FBI_heavy_R870.unit_types.russia, Idstring("units/pd2_dlc_mad/characters/ene_akan_cs_cop_akmsu_smg/ene_akan_cs_cop_akmsu_smg"))
		table.insert(categories.FBI_swat_M4.unit_types.russia, Idstring("units/pd2_dlc_mad/characters/ene_akan_cs_cop_r870/ene_akan_cs_cop_r870"))
		table.insert(categories.FBI_swat_R870.unit_types.russia, Idstring("units/pd2_dlc_mad/characters/ene_akan_cs_cop_r870/ene_akan_cs_cop_r870"))
		table.insert(categories.FBI_heavy_G36.unit_types.russia, Idstring("units/pd2_dlc_mad/characters/ene_akan_cs_cop_r870/ene_akan_cs_cop_r870"))
		table.insert(categories.FBI_heavy_R870.unit_types.russia, Idstring("units/pd2_dlc_mad/characters/ene_akan_cs_cop_r870/ene_akan_cs_cop_r870"))
		table.insert(categories.FBI_swat_M4.unit_types.zombie, Idstring("units/pd2_dlc_hvh/characters/ene_cop_hvh_2/ene_cop_hvh_2"))
		table.insert(categories.FBI_swat_R870.unit_types.zombie, Idstring("units/pd2_dlc_hvh/characters/ene_cop_hvh_2/ene_cop_hvh_2"))
		table.insert(categories.FBI_heavy_G36.unit_types.zombie, Idstring("units/pd2_dlc_hvh/characters/ene_cop_hvh_2/ene_cop_hvh_2"))
		table.insert(categories.FBI_heavy_R870.unit_types.zombie, Idstring("units/pd2_dlc_hvh/characters/ene_cop_hvh_2/ene_cop_hvh_2"))
		table.insert(categories.FBI_swat_M4.unit_types.zombie, Idstring("units/pd2_dlc_hvh/characters/ene_cop_hvh_1/ene_cop_hvh_1"))
		table.insert(categories.FBI_swat_R870.unit_types.zombie, Idstring("units/pd2_dlc_hvh/characters/ene_cop_hvh_1/ene_cop_hvh_1"))
		table.insert(categories.FBI_heavy_G36.unit_types.zombie, Idstring("units/pd2_dlc_hvh/characters/ene_cop_hvh_1/ene_cop_hvh_1"))
		table.insert(categories.FBI_heavy_R870.unit_types.zombie, Idstring("units/pd2_dlc_hvh/characters/ene_cop_hvh_1/ene_cop_hvh_1"))
		table.insert(categories.FBI_swat_M4.unit_types.zombie, Idstring("units/pd2_dlc_hvh/characters/ene_cop_hvh_3/ene_cop_hvh_3"))
		table.insert(categories.FBI_swat_R870.unit_types.zombie, Idstring("units/pd2_dlc_hvh/characters/ene_cop_hvh_3/ene_cop_hvh_3"))
		table.insert(categories.FBI_heavy_G36.unit_types.zombie, Idstring("units/pd2_dlc_hvh/characters/ene_cop_hvh_3/ene_cop_hvh_3"))
		table.insert(categories.FBI_heavy_R870.unit_types.zombie, Idstring("units/pd2_dlc_hvh/characters/ene_cop_hvh_3/ene_cop_hvh_3"))
		table.insert(categories.FBI_swat_M4.unit_types.zombie, Idstring("units/pd2_dlc_hvh/characters/ene_cop_hvh_4/ene_cop_hvh_4"))
		table.insert(categories.FBI_swat_R870.unit_types.zombie, Idstring("units/pd2_dlc_hvh/characters/ene_cop_hvh_4/ene_cop_hvh_4"))
		table.insert(categories.FBI_heavy_G36.unit_types.zombie, Idstring("units/pd2_dlc_hvh/characters/ene_cop_hvh_4/ene_cop_hvh_4"))
		table.insert(categories.FBI_heavy_R870.unit_types.zombie, Idstring("units/pd2_dlc_hvh/characters/ene_cop_hvh_4/ene_cop_hvh_4"))
		table.insert(categories.FBI_swat_M4.unit_types.murkywater, Idstring("units/payday2/characters/ene_cop_2/ene_cop_2"))
		table.insert(categories.FBI_swat_R870.unit_types.murkywater, Idstring("units/payday2/characters/ene_cop_2/ene_cop_2"))
		table.insert(categories.FBI_heavy_G36.unit_types.murkywater, Idstring("units/payday2/characters/ene_cop_2/ene_cop_2"))
		table.insert(categories.FBI_heavy_R870.unit_types.murkywater, Idstring("units/payday2/characters/ene_cop_2/ene_cop_2"))
		table.insert(categories.FBI_swat_M4.unit_types.murkywater, Idstring("units/payday2/characters/ene_cop_1/ene_cop_1"))
		table.insert(categories.FBI_swat_R870.unit_types.murkywater, Idstring("units/payday2/characters/ene_cop_1/ene_cop_1"))
		table.insert(categories.FBI_heavy_G36.unit_types.murkywater, Idstring("units/payday2/characters/ene_cop_1/ene_cop_1"))
		table.insert(categories.FBI_heavy_R870.unit_types.murkywater, Idstring("units/payday2/characters/ene_cop_1/ene_cop_1"))
		table.insert(categories.FBI_swat_M4.unit_types.murkywater, Idstring("units/payday2/characters/ene_cop_3/ene_cop_3"))
		table.insert(categories.FBI_swat_R870.unit_types.murkywater, Idstring("units/payday2/characters/ene_cop_3/ene_cop_3"))
		table.insert(categories.FBI_heavy_G36.unit_types.murkywater, Idstring("units/payday2/characters/ene_cop_3/ene_cop_3"))
		table.insert(categories.FBI_heavy_R870.unit_types.murkywater, Idstring("units/payday2/characters/ene_cop_3/ene_cop_3"))
		table.insert(categories.FBI_swat_M4.unit_types.murkywater, Idstring("units/payday2/characters/ene_cop_4/ene_cop_4"))
		table.insert(categories.FBI_swat_R870.unit_types.murkywater, Idstring("units/payday2/characters/ene_cop_4/ene_cop_4"))
		table.insert(categories.FBI_heavy_G36.unit_types.murkywater, Idstring("units/payday2/characters/ene_cop_4/ene_cop_4"))
		table.insert(categories.FBI_heavy_R870.unit_types.murkywater, Idstring("units/payday2/characters/ene_cop_4/ene_cop_4"))
		table.insert(categories.FBI_swat_M4.unit_types.federales, Idstring("units/pd2_dlc_bex/characters/ene_policia_01/ene_policia_01"))
		table.insert(categories.FBI_swat_R870.unit_types.federales, Idstring("units/pd2_dlc_bex/characters/ene_policia_01/ene_policia_01"))
		table.insert(categories.FBI_heavy_G36.unit_types.federales, Idstring("units/pd2_dlc_bex/characters/ene_policia_01/ene_policia_01"))
		table.insert(categories.FBI_heavy_R870.unit_types.federales, Idstring("units/pd2_dlc_bex/characters/ene_policia_01/ene_policia_01"))
		table.insert(categories.FBI_swat_M4.unit_types.federales, Idstring("units/pd2_dlc_bex/characters/ene_policia_02/ene_policia_02"))
		table.insert(categories.FBI_swat_R870.unit_types.federales, Idstring("units/pd2_dlc_bex/characters/ene_policia_02/ene_policia_02"))
		table.insert(categories.FBI_heavy_G36.unit_types.federales, Idstring("units/pd2_dlc_bex/characters/ene_policia_02/ene_policia_02"))
		table.insert(categories.FBI_heavy_R870.unit_types.federales, Idstring("units/pd2_dlc_bex/characters/ene_policia_02/ene_policia_02"))
	end
	if _UO.UO_HRT ~= 1 and difficulty_index >= _UO.UO_HRT then
		--Hostage Rescue Team
		table.insert(categories.FBI_swat_M4.unit_types.america, Idstring("units/payday2/characters/ene_fbi_1/ene_fbi_1"))
		table.insert(categories.FBI_swat_R870.unit_types.america, Idstring("units/payday2/characters/ene_fbi_1/ene_fbi_1"))
		table.insert(categories.FBI_heavy_G36.unit_types.america, Idstring("units/payday2/characters/ene_fbi_1/ene_fbi_1"))
		table.insert(categories.FBI_heavy_R870.unit_types.america, Idstring("units/payday2/characters/ene_fbi_1/ene_fbi_1"))
		table.insert(categories.FBI_swat_M4.unit_types.america, Idstring("units/payday2/characters/ene_fbi_2/ene_fbi_2"))
		table.insert(categories.FBI_swat_R870.unit_types.america, Idstring("units/payday2/characters/ene_fbi_2/ene_fbi_2"))
		table.insert(categories.FBI_heavy_G36.unit_types.america, Idstring("units/payday2/characters/ene_fbi_2/ene_fbi_2"))
		table.insert(categories.FBI_heavy_R870.unit_types.america, Idstring("units/payday2/characters/ene_fbi_2/ene_fbi_2"))
		table.insert(categories.FBI_swat_M4.unit_types.america, Idstring("units/payday2/characters/ene_fbi_3/ene_fbi_3"))
		table.insert(categories.FBI_swat_R870.unit_types.america, Idstring("units/payday2/characters/ene_fbi_3/ene_fbi_3"))
		table.insert(categories.FBI_heavy_G36.unit_types.america, Idstring("units/payday2/characters/ene_fbi_3/ene_fbi_3"))
		table.insert(categories.FBI_heavy_R870.unit_types.america, Idstring("units/payday2/characters/ene_fbi_3/ene_fbi_3"))
		table.insert(categories.FBI_swat_M4.unit_types.russia, Idstring("units/pd2_dlc_mad/characters/ene_akan_cs_cop_ak47_ass/ene_akan_cs_cop_ak47_ass"))
		table.insert(categories.FBI_swat_R870.unit_types.russia, Idstring("units/pd2_dlc_mad/characters/ene_akan_cs_cop_ak47_ass/ene_akan_cs_cop_ak47_ass"))
		table.insert(categories.FBI_heavy_G36.unit_types.russia, Idstring("units/pd2_dlc_mad/characters/ene_akan_cs_cop_ak47_ass/ene_akan_cs_cop_ak47_ass"))
		table.insert(categories.FBI_heavy_R870.unit_types.russia, Idstring("units/pd2_dlc_mad/characters/ene_akan_cs_cop_ak47_ass/ene_akan_cs_cop_ak47_ass"))
		table.insert(categories.FBI_swat_M4.unit_types.russia, Idstring("units/pd2_dlc_mad/characters/ene_akan_cs_cop_asval_smg/ene_akan_cs_cop_asval_smg"))
		table.insert(categories.FBI_swat_R870.unit_types.russia, Idstring("units/pd2_dlc_mad/characters/ene_akan_cs_cop_asval_smg/ene_akan_cs_cop_asval_smg"))
		table.insert(categories.FBI_heavy_G36.unit_types.russia, Idstring("units/pd2_dlc_mad/characters/ene_akan_cs_cop_asval_smg/ene_akan_cs_cop_asval_smg"))
		table.insert(categories.FBI_heavy_R870.unit_types.russia, Idstring("units/pd2_dlc_mad/characters/ene_akan_cs_cop_asval_smg/ene_akan_cs_cop_asval_smg"))
		table.insert(categories.FBI_swat_M4.unit_types.zombie, Idstring("units/pd2_dlc_hvh/characters/ene_fbi_hvh_1/ene_fbi_hvh_1"))
		table.insert(categories.FBI_swat_R870.unit_types.zombie, Idstring("units/pd2_dlc_hvh/characters/ene_fbi_hvh_1/ene_fbi_hvh_1"))
		table.insert(categories.FBI_heavy_G36.unit_types.zombie, Idstring("units/pd2_dlc_hvh/characters/ene_fbi_hvh_1/ene_fbi_hvh_1"))
		table.insert(categories.FBI_heavy_R870.unit_types.zombie, Idstring("units/pd2_dlc_hvh/characters/ene_fbi_hvh_1/ene_fbi_hvh_1"))
		table.insert(categories.FBI_swat_M4.unit_types.zombie, Idstring("units/pd2_dlc_hvh/characters/ene_fbi_hvh_2/ene_fbi_hvh_2"))
		table.insert(categories.FBI_swat_R870.unit_types.zombie, Idstring("units/pd2_dlc_hvh/characters/ene_fbi_hvh_2/ene_fbi_hvh_2"))
		table.insert(categories.FBI_heavy_G36.unit_types.zombie, Idstring("units/pd2_dlc_hvh/characters/ene_fbi_hvh_2/ene_fbi_hvh_2"))
		table.insert(categories.FBI_heavy_R870.unit_types.zombie, Idstring("units/pd2_dlc_hvh/characters/ene_fbi_hvh_2/ene_fbi_hvh_2"))
		table.insert(categories.FBI_swat_M4.unit_types.zombie, Idstring("units/pd2_dlc_hvh/characters/ene_fbi_hvh_3/ene_fbi_hvh_3"))
		table.insert(categories.FBI_swat_R870.unit_types.zombie, Idstring("units/pd2_dlc_hvh/characters/ene_fbi_hvh_3/ene_fbi_hvh_3"))
		table.insert(categories.FBI_heavy_G36.unit_types.zombie, Idstring("units/pd2_dlc_hvh/characters/ene_fbi_hvh_3/ene_fbi_hvh_3"))
		table.insert(categories.FBI_heavy_R870.unit_types.zombie, Idstring("units/pd2_dlc_hvh/characters/ene_fbi_hvh_3/ene_fbi_hvh_3"))
		table.insert(categories.FBI_swat_M4.unit_types.murkywater, Idstring("units/payday2/characters/ene_fbi_1/ene_fbi_1"))
		table.insert(categories.FBI_swat_R870.unit_types.murkywater, Idstring("units/payday2/characters/ene_fbi_1/ene_fbi_1"))
		table.insert(categories.FBI_heavy_G36.unit_types.murkywater, Idstring("units/payday2/characters/ene_fbi_1/ene_fbi_1"))
		table.insert(categories.FBI_heavy_R870.unit_types.murkywater, Idstring("units/payday2/characters/ene_fbi_1/ene_fbi_1"))
		table.insert(categories.FBI_swat_M4.unit_types.murkywater, Idstring("units/payday2/characters/ene_fbi_2/ene_fbi_2"))
		table.insert(categories.FBI_swat_R870.unit_types.murkywater, Idstring("units/payday2/characters/ene_fbi_2/ene_fbi_2"))
		table.insert(categories.FBI_heavy_G36.unit_types.murkywater, Idstring("units/payday2/characters/ene_fbi_2/ene_fbi_2"))
		table.insert(categories.FBI_heavy_R870.unit_types.murkywater, Idstring("units/payday2/characters/ene_fbi_2/ene_fbi_2"))
		table.insert(categories.FBI_swat_M4.unit_types.murkywater, Idstring("units/payday2/characters/ene_fbi_3/ene_fbi_3"))
		table.insert(categories.FBI_swat_R870.unit_types.murkywater, Idstring("units/payday2/characters/ene_fbi_3/ene_fbi_3"))
		table.insert(categories.FBI_heavy_G36.unit_types.murkywater, Idstring("units/payday2/characters/ene_fbi_3/ene_fbi_3"))
		table.insert(categories.FBI_heavy_R870.unit_types.murkywater, Idstring("units/payday2/characters/ene_fbi_3/ene_fbi_3"))
		table.insert(categories.FBI_swat_M4.unit_types.federales, Idstring("units/payday2/characters/ene_fbi_1/ene_fbi_1"))
		table.insert(categories.FBI_swat_R870.unit_types.federales, Idstring("units/payday2/characters/ene_fbi_1/ene_fbi_1"))
		table.insert(categories.FBI_heavy_G36.unit_types.federales, Idstring("units/payday2/characters/ene_fbi_1/ene_fbi_1"))
		table.insert(categories.FBI_heavy_R870.unit_types.federales, Idstring("units/payday2/characters/ene_fbi_1/ene_fbi_1"))
		table.insert(categories.FBI_swat_M4.unit_types.federales, Idstring("units/payday2/characters/ene_fbi_2/ene_fbi_2"))
		table.insert(categories.FBI_swat_R870.unit_types.federales, Idstring("units/payday2/characters/ene_fbi_2/ene_fbi_2"))
		table.insert(categories.FBI_heavy_G36.unit_types.federales, Idstring("units/payday2/characters/ene_fbi_2/ene_fbi_2"))
		table.insert(categories.FBI_heavy_R870.unit_types.federales, Idstring("units/payday2/characters/ene_fbi_2/ene_fbi_2"))
		table.insert(categories.FBI_swat_M4.unit_types.federales, Idstring("units/payday2/characters/ene_fbi_3/ene_fbi_3"))
		table.insert(categories.FBI_swat_R870.unit_types.federales, Idstring("units/payday2/characters/ene_fbi_3/ene_fbi_3"))
		table.insert(categories.FBI_heavy_G36.unit_types.federales, Idstring("units/payday2/characters/ene_fbi_3/ene_fbi_3"))
		table.insert(categories.FBI_heavy_R870.unit_types.federales, Idstring("units/payday2/characters/ene_fbi_3/ene_fbi_3"))
	end
	-- Snipers are configured below as an independent assault special-unit group.
	if _UO.UO_WSHI ~= 1 and difficulty_index >= _UO.UO_WSHI then
		--Winter Shield Team
		table.insert(categories.FBI_shield.unit_types.america, Idstring("units/pd2_dlc_vip/characters/ene_phalanx_1/ene_phalanx_1"))
		table.insert(categories.FBI_shield.unit_types.murkywater, Idstring("units/pd2_dlc_vip/characters/ene_phalanx_1/ene_phalanx_1"))
		table.insert(categories.FBI_shield.unit_types.russia, Idstring("units/pd2_dlc_vip/characters/ene_phalanx_1/ene_phalanx_1"))
		table.insert(categories.FBI_shield.unit_types.zombie, Idstring("units/pd2_dlc_vip/characters/ene_phalanx_1/ene_phalanx_1"))
		table.insert(categories.FBI_shield.unit_types.federales, Idstring("units/pd2_dlc_vip/characters/ene_phalanx_1/ene_phalanx_1"))
	end
	--UO Enemy Variant Config
	if _UO.UO_SWAT ~= 1 and difficulty_index >= _UO.UO_SWAT then
		--SWAT variant
		table.insert(categories.FBI_swat_M4.unit_types.america, Idstring("units/payday2/characters/ene_swat_1/ene_swat_1"))
		table.insert(categories.FBI_swat_M4.unit_types.america, Idstring("units/payday2/characters/ene_swat_1/ene_swat_1"))
		table.insert(categories.FBI_swat_R870.unit_types.america, Idstring("units/payday2/characters/ene_swat_2/ene_swat_2"))
		table.insert(categories.FBI_swat_R870.unit_types.america, Idstring("units/payday2/characters/ene_swat_2/ene_swat_2"))
		table.insert(categories.FBI_heavy_G36.unit_types.america, Idstring("units/payday2/characters/ene_swat_heavy_1/ene_swat_heavy_1"))
		table.insert(categories.FBI_heavy_G36.unit_types.america, Idstring("units/payday2/characters/ene_swat_heavy_1/ene_swat_heavy_1"))
		table.insert(categories.FBI_heavy_R870.unit_types.america, Idstring("units/payday2/characters/ene_swat_heavy_r870/ene_swat_heavy_r870"))
		table.insert(categories.FBI_heavy_R870.unit_types.america, Idstring("units/payday2/characters/ene_swat_heavy_r870/ene_swat_heavy_r870"))
		table.insert(categories.FBI_shield.unit_types.america, Idstring("units/payday2/characters/ene_shield_2/ene_shield_2"))
	end
	if _UO.UO_FBI ~= 1 and difficulty_index >= _UO.UO_FBI then
		--FBI variant
		table.insert(categories.FBI_swat_M4.unit_types.america, Idstring("units/payday2/characters/ene_fbi_swat_1/ene_fbi_swat_1"))
		table.insert(categories.FBI_swat_M4.unit_types.america, Idstring("units/payday2/characters/ene_fbi_swat_1/ene_fbi_swat_1"))
		table.insert(categories.FBI_swat_R870.unit_types.america, Idstring("units/payday2/characters/ene_fbi_swat_2/ene_fbi_swat_2"))
		table.insert(categories.FBI_swat_R870.unit_types.america, Idstring("units/payday2/characters/ene_fbi_swat_2/ene_fbi_swat_2"))
		table.insert(categories.FBI_heavy_G36.unit_types.america, Idstring("units/payday2/characters/ene_fbi_heavy_1/ene_fbi_heavy_1"))
		table.insert(categories.FBI_heavy_G36.unit_types.america, Idstring("units/payday2/characters/ene_fbi_heavy_1/ene_fbi_heavy_1"))
		table.insert(categories.FBI_heavy_R870.unit_types.america, Idstring("units/payday2/characters/ene_fbi_heavy_r870/ene_fbi_heavy_r870"))
		table.insert(categories.FBI_heavy_R870.unit_types.america, Idstring("units/payday2/characters/ene_fbi_heavy_r870/ene_fbi_heavy_r870"))
		table.insert(categories.FBI_shield.unit_types.america, Idstring("units/payday2/characters/ene_shield_1/ene_shield_1"))
	end
	if _UO.UO_GESE ~= 1 and difficulty_index >= _UO.UO_GESE then
		--GENSEC variant
		table.insert(categories.FBI_swat_M4.unit_types.america, Idstring("units/payday2/characters/ene_city_swat_1/ene_city_swat_1"))
		table.insert(categories.FBI_swat_M4.unit_types.america, Idstring("units/payday2/characters/ene_city_swat_3/ene_city_swat_3"))
		table.insert(categories.FBI_swat_M4.unit_types.america, Idstring("units/payday2/characters/ene_city_swat_1/ene_city_swat_1"))
		table.insert(categories.FBI_swat_M4.unit_types.america, Idstring("units/payday2/characters/ene_city_swat_3/ene_city_swat_3"))
		table.insert(categories.FBI_swat_R870.unit_types.america, Idstring("units/payday2/characters/ene_city_swat_r870/ene_city_swat_r870"))
		table.insert(categories.FBI_swat_R870.unit_types.america, Idstring("units/payday2/characters/ene_city_swat_2/ene_city_swat_2"))
		table.insert(categories.FBI_swat_R870.unit_types.america, Idstring("units/payday2/characters/ene_city_swat_r870/ene_city_swat_r870"))
		table.insert(categories.FBI_swat_R870.unit_types.america, Idstring("units/payday2/characters/ene_city_swat_2/ene_city_swat_2"))
		table.insert(categories.FBI_heavy_G36.unit_types.america, Idstring("units/payday2/characters/ene_city_heavy_g36/ene_city_heavy_g36"))
		table.insert(categories.FBI_heavy_G36.unit_types.america, Idstring("units/payday2/characters/ene_city_heavy_g36/ene_city_heavy_g36"))
		table.insert(categories.FBI_heavy_R870.unit_types.america, Idstring("units/payday2/characters/ene_city_heavy_r870/ene_city_heavy_r870"))
		table.insert(categories.FBI_heavy_R870.unit_types.america, Idstring("units/payday2/characters/ene_city_heavy_r870/ene_city_heavy_r870"))
		table.insert(categories.FBI_shield.unit_types.america, Idstring("units/payday2/characters/ene_city_shield/ene_city_shield"))
	end
	if _UO.UO_ZEAL ~= 1 and difficulty_index >= _UO.UO_ZEAL then
		--ZEAL variant
		table.insert(categories.FBI_swat_M4.unit_types.america, Idstring("units/pd2_dlc_gitgud/characters/ene_zeal_swat/ene_zeal_swat"))
		table.insert(categories.FBI_swat_M4.unit_types.america, Idstring("units/pd2_dlc_gitgud/characters/ene_zeal_swat/ene_zeal_swat"))
		table.insert(categories.FBI_heavy_G36.unit_types.america, Idstring("units/pd2_dlc_gitgud/characters/ene_zeal_swat_heavy/ene_zeal_swat_heavy"))
		table.insert(categories.FBI_heavy_G36.unit_types.america, Idstring("units/pd2_dlc_gitgud/characters/ene_zeal_swat_heavy/ene_zeal_swat_heavy"))
		table.insert(categories.FBI_shield.unit_types.america, Idstring("units/pd2_dlc_gitgud/characters/ene_zeal_swat_shield/ene_zeal_swat_shield"))
		table.insert(categories.CS_tazer.unit_types.america, Idstring("units/pd2_dlc_gitgud/characters/ene_zeal_tazer/ene_zeal_tazer"))
		table.insert(categories.spooc.unit_types.america, Idstring("units/pd2_dlc_gitgud/characters/ene_zeal_cloaker/ene_zeal_cloaker"))
		table.insert(categories.FBI_tank.unit_types.america, Idstring("units/pd2_dlc_gitgud/characters/ene_zeal_bulldozer_2/ene_zeal_bulldozer_2"))
		table.insert(categories.FBI_tank.unit_types.america, Idstring("units/pd2_dlc_gitgud/characters/ene_zeal_bulldozer_3/ene_zeal_bulldozer_3"))
		table.insert(categories.FBI_tank.unit_types.america, Idstring("units/pd2_dlc_gitgud/characters/ene_zeal_bulldozer/ene_zeal_bulldozer"))
		
		if StreamHeist then
			table.insert(categories.FBI_swat_R870.unit_types.america, Idstring("units/pd2_dlc_gitgud/characters/ene_zeal_swat_2/ene_zeal_swat_2"))
			table.insert(categories.FBI_swat_R870.unit_types.america, Idstring("units/pd2_dlc_gitgud/characters/ene_zeal_swat_2/ene_zeal_swat_2"))
			table.insert(categories.FBI_heavy_R870.unit_types.america, Idstring("units/pd2_dlc_gitgud/characters/ene_zeal_swat_heavy_2/ene_zeal_swat_heavy_2"))
			table.insert(categories.FBI_heavy_R870.unit_types.america, Idstring("units/pd2_dlc_gitgud/characters/ene_zeal_swat_heavy_2/ene_zeal_swat_heavy_2"))
			table.insert(categories.medic_M4.unit_types.america, Idstring("units/pd2_dlc_gitgud/characters/ene_zeal_medic_m4/ene_zeal_medic_m4"))
			table.insert(categories.medic_R870.unit_types.america, Idstring("units/pd2_dlc_gitgud/characters/ene_zeal_medic_r870/ene_zeal_medic_r870"))
		else
			table.insert(categories.FBI_swat_R870.unit_types.america, Idstring("units/pd2_dlc_gitgud/characters/ene_zeal_swat/ene_zeal_swat"))
			table.insert(categories.FBI_swat_R870.unit_types.america, Idstring("units/pd2_dlc_gitgud/characters/ene_zeal_swat/ene_zeal_swat"))
			table.insert(categories.FBI_heavy_R870.unit_types.america, Idstring("units/pd2_dlc_gitgud/characters/ene_zeal_swat_heavy/ene_zeal_swat_heavy"))
			table.insert(categories.FBI_heavy_R870.unit_types.america, Idstring("units/pd2_dlc_gitgud/characters/ene_zeal_swat_heavy/ene_zeal_swat_heavy"))
		end
	end
	if _UO.UO_MS ~= 1 and difficulty_index >= _UO.UO_MS then
		-- Marshal Shields remain part of the normal shield pool.
		-- Marshal Marksmen are configured separately as assault sniper units below.
		table.insert(categories.FBI_shield.unit_types.america, Idstring("units/pd2_dlc_usm2/characters/ene_male_marshal_shield_1/ene_male_marshal_shield_1"))
		for _, faction in ipairs({"russia", "zombie", "murkywater", "federales"}) do
			table.insert(categories.FBI_shield.unit_types[faction], Idstring("units/pd2_dlc_usm2/characters/ene_male_marshal_shield_2/ene_male_marshal_shield_2"))
		end
	end
	if _UO.UO_DZR ~= 1 and difficulty_index >= _UO.UO_DZR then
		table.insert(categories.FBI_tank.unit_types.america, Idstring("units/payday2/characters/ene_bulldozer_1/ene_bulldozer_1"))
		table.insert(categories.FBI_tank.unit_types.america, Idstring("units/payday2/characters/ene_bulldozer_2/ene_bulldozer_2"))
		table.insert(categories.FBI_tank.unit_types.america, Idstring("units/payday2/characters/ene_bulldozer_3/ene_bulldozer_3"))
		table.insert(categories.FBI_tank.unit_types.america, Idstring("units/pd2_dlc_drm/characters/ene_bulldozer_minigun_classic/ene_bulldozer_minigun_classic"))
		table.insert(categories.FBI_tank.unit_types.america, Idstring("units/pd2_dlc_drm/characters/ene_bulldozer_minigun/ene_bulldozer_minigun"))
		table.insert(categories.FBI_tank.unit_types.america, Idstring("units/pd2_dlc_drm/characters/ene_bulldozer_medic/ene_bulldozer_medic"))
		table.insert(categories.FBI_tank.unit_types.russia, Idstring("units/pd2_dlc_mad/characters/ene_akan_fbi_tank_r870/ene_akan_fbi_tank_r870"))
		table.insert(categories.FBI_tank.unit_types.russia, Idstring("units/pd2_dlc_mad/characters/ene_akan_fbi_tank_saiga/ene_akan_fbi_tank_saiga"))
		table.insert(categories.FBI_tank.unit_types.russia, Idstring("units/pd2_dlc_mad/characters/ene_akan_fbi_tank_rpk_lmg/ene_akan_fbi_tank_rpk_lmg"))
		table.insert(categories.FBI_tank.unit_types.russia, Idstring("units/pd2_dlc_drm/characters/ene_bulldozer_minigun_classic/ene_bulldozer_minigun_classic"))
		table.insert(categories.FBI_tank.unit_types.russia, Idstring("units/pd2_dlc_drm/characters/ene_bulldozer_minigun/ene_bulldozer_minigun"))
		table.insert(categories.FBI_tank.unit_types.russia, Idstring("units/pd2_dlc_drm/characters/ene_bulldozer_medic/ene_bulldozer_medic"))
		table.insert(categories.FBI_tank.unit_types.zombie, Idstring("units/pd2_dlc_hvh/characters/ene_bulldozer_hvh_1/ene_bulldozer_hvh_1"))
		table.insert(categories.FBI_tank.unit_types.zombie, Idstring("units/pd2_dlc_hvh/characters/ene_bulldozer_hvh_2/ene_bulldozer_hvh_2"))
		table.insert(categories.FBI_tank.unit_types.zombie, Idstring("units/pd2_dlc_hvh/characters/ene_bulldozer_hvh_3/ene_bulldozer_hvh_3"))
		table.insert(categories.FBI_tank.unit_types.zombie, Idstring("units/pd2_dlc_drm/characters/ene_bulldozer_minigun_classic/ene_bulldozer_minigun_classic"))
		table.insert(categories.FBI_tank.unit_types.zombie, Idstring("units/pd2_dlc_drm/characters/ene_bulldozer_minigun/ene_bulldozer_minigun"))
		table.insert(categories.FBI_tank.unit_types.zombie, Idstring("units/pd2_dlc_drm/characters/ene_bulldozer_medic/ene_bulldozer_medic"))
		table.insert(categories.FBI_tank.unit_types.murkywater, Idstring("units/pd2_dlc_bph/characters/ene_murkywater_bulldozer_2/ene_murkywater_bulldozer_2"))
		table.insert(categories.FBI_tank.unit_types.murkywater, Idstring("units/pd2_dlc_bph/characters/ene_murkywater_bulldozer_3/ene_murkywater_bulldozer_3"))
		table.insert(categories.FBI_tank.unit_types.murkywater, Idstring("units/pd2_dlc_bph/characters/ene_murkywater_bulldozer_4/ene_murkywater_bulldozer_4"))
		table.insert(categories.FBI_tank.unit_types.murkywater, Idstring("units/pd2_dlc_bph/characters/ene_murkywater_bulldozer_1/ene_murkywater_bulldozer_1"))
		table.insert(categories.FBI_tank.unit_types.murkywater, Idstring("units/pd2_dlc_bph/characters/ene_murkywater_bulldozer_medic/ene_murkywater_bulldozer_medic"))
		table.insert(categories.FBI_tank.unit_types.federales, Idstring("units/pd2_dlc_bex/characters/ene_swat_dozer_policia_federale_r870/ene_swat_dozer_policia_federale_r870"))
		table.insert(categories.FBI_tank.unit_types.federales, Idstring("units/pd2_dlc_bex/characters/ene_swat_dozer_policia_federale_saiga/ene_swat_dozer_policia_federale_saiga"))
		table.insert(categories.FBI_tank.unit_types.federales, Idstring("units/pd2_dlc_bex/characters/ene_swat_dozer_policia_federale_m249/ene_swat_dozer_policia_federale_m249"))
		table.insert(categories.FBI_tank.unit_types.federales, Idstring("units/pd2_dlc_bex/characters/ene_swat_dozer_policia_federale_minigun/ene_swat_dozer_policia_federale_minigun"))
		table.insert(categories.FBI_tank.unit_types.federales, Idstring("units/pd2_dlc_bex/characters/ene_swat_dozer_medic_policia_federale/ene_swat_dozer_medic_policia_federale"))
	end
	if _UO.UO_MDZR ~= 1 and difficulty_index >= _UO.UO_MDZR then
		--Pre-U183 Medic Dozer
		table.insert(categories.FBI_tank.unit_types.america, Idstring("units/pd2_dlc_drm/characters/ene_bulldozer_medic_classic/ene_bulldozer_medic_classic"))
		table.insert(categories.FBI_tank.unit_types.russia, Idstring("units/pd2_dlc_drm/characters/ene_bulldozer_medic_classic/ene_bulldozer_medic_classic"))
		table.insert(categories.FBI_tank.unit_types.zombie, Idstring("units/pd2_dlc_drm/characters/ene_bulldozer_medic_classic/ene_bulldozer_medic_classic"))
	end
	-- Optional Halloween Headless Bulldozer. The selected difficulty applies
	-- to that difficulty and above, matching the other UO spawn selectors.
	-- Add it to every supported faction that has a Bulldozer unit list.
	if _UO.UO_HDOZER ~= 1 and difficulty_index >= _UO.UO_HDOZER then
		local tank_unit_types = categories.FBI_tank and categories.FBI_tank.unit_types
		if tank_unit_types then
			local headless_dozer = Idstring("units/pd2_dlc_help/characters/ene_zeal_bulldozer_halloween/ene_zeal_bulldozer_halloween")
			for _, faction in ipairs({"america", "russia", "zombie", "murkywater", "federales"}) do
				local faction_units = tank_unit_types[faction]
				if faction_units then
					table.insert(faction_units, headless_dozer)
				end
			end
		end
	end

	if _UO.UO_mix then
		for _, k in pairs({"america", "russia", "zombie", "murkywater", "federales"}) do
			for _, v in pairs(categories.FBI_swat_R870.unit_types[k]) do
				table.insert(categories.FBI_swat_M4.unit_types[k], v)
			end
			categories.FBI_swat_R870.unit_types[k] = categories.FBI_swat_M4.unit_types[k]
			for _, v in pairs(categories.FBI_heavy_R870.unit_types[k]) do
				table.insert(categories.FBI_heavy_G36.unit_types[k], v)
			end
			categories.FBI_heavy_R870.unit_types[k] = categories.FBI_heavy_G36.unit_types[k]
			for _, v in pairs(categories.medic_R870.unit_types[k]) do
				table.insert(categories.medic_M4.unit_types[k], v)
			end
			categories.medic_R870.unit_types[k] = categories.medic_M4.unit_types[k]
		end
	end
	-- Add independent assault snipers and Marshal Marksmen without touching SWAT/heavy pools.
	self:configure_assault_sniper_units(categories, difficulty_index)
	--UO Plus end
end


-- Configure three distinct roles:
--   * Regular faction Snipers and Marshal Marksmen are independent assault special units.
--   * ZEAL Heavy Snipers are ordinary Heavy SWAT replacements (not special snipers).
-- The regular Snipers and Marshal Marksmen share FBI_groundsniper's special-type cap.
function UnitedOffensive:configure_assault_sniper_units(categories, difficulty_index)
	local settings = self.settings or {}
	local function enabled_from(setting_key)
		local threshold = tonumber(settings[setting_key]) or 1
		return threshold > 1 and difficulty_index >= threshold
	end

	local factions = {"america", "russia", "zombie", "murkywater", "federales"}
	local sniper_units = {
		america = {},
		russia = {},
		zombie = {},
		murkywater = {},
		federales = {}
	}
	local seen_units = {
		america = {},
		russia = {},
		zombie = {},
		murkywater = {},
		federales = {}
	}
	local has_assault_snipers = false

	local function add_sniper(faction, unit_path)
		local faction_units = sniper_units[faction]
		local faction_seen = seen_units[faction]
		if faction_units and faction_seen and unit_path and not faction_seen[unit_path] then
			table.insert(faction_units, Idstring(unit_path))
			faction_seen[unit_path] = true
		end
	end

	-- Regular faction-specific Snipers are independent assault units.
	-- America always has both the standard SWAT (ene_sniper_1) and FBI
	-- (ene_sniper_2) models available. Higher-difficulty variants are added
	-- alongside them instead of replacing the base variants.
	if enabled_from("UO_SNI") then
		add_sniper("america", "units/payday2/characters/ene_sniper_1/ene_sniper_1")
		add_sniper("america", "units/payday2/characters/ene_sniper_2/ene_sniper_2")

		-- Keep the Snipers in Assaults / Streamlined Heisting elite variants
		if StreamHeist then
			add_sniper("america", "units/payday2/characters/ene_sniper_3/ene_sniper_3")
			add_sniper("america", "units/pd2_dlc_gitgud/characters/ene_zeal_sniper/ene_zeal_sniper")
		end

		add_sniper("russia", "units/pd2_dlc_mad/characters/ene_akan_cs_swat_sniper_svd_snp/ene_akan_cs_swat_sniper_svd_snp")

		-- Zombie faction uses only its faction-specific HVH main sniper.
		add_sniper("zombie", "units/pd2_dlc_hvh/characters/ene_sniper_hvh_2/ene_sniper_hvh_2")

		local murkywater_path = "units/pd2_dlc_bph/characters/ene_murkywater_sniper/ene_murkywater_sniper"
		-- Snipers in Assaults' White House fallback for the Murkywater sniper package issue.
		if Global and Global.level_data and Global.level_data.level_id == "vit" then
			murkywater_path = "units/payday2/characters/ene_sniper_2/ene_sniper_2"
		end
		add_sniper("murkywater", murkywater_path)
		add_sniper("federales", "units/pd2_dlc_bex/characters/ene_swat_policia_sniper/ene_swat_policia_sniper")

		has_assault_snipers = true
	end

	-- ZEAL Heavy Snipers are Heavy SWAT replacements, not special assault
	-- snipers. Keep them in the normal heavy unit pools so they retain normal
	-- Heavy SWAT behavior (including domination/conversion behavior).
	if enabled_from("UO_ZSNI") then
		local zeal_heavy_sniper = Idstring("units/pd2_dlc_drm/characters/ene_zeal_swat_heavy_sniper/ene_zeal_swat_heavy_sniper")
		for _, faction in ipairs(factions) do
			local heavy_g36 = categories.FBI_heavy_G36
				and categories.FBI_heavy_G36.unit_types
				and categories.FBI_heavy_G36.unit_types[faction]
			local heavy_r870 = categories.FBI_heavy_R870
				and categories.FBI_heavy_R870.unit_types
				and categories.FBI_heavy_R870.unit_types[faction]

			if type(heavy_g36) == "table" then
				table.insert(heavy_g36, zeal_heavy_sniper)
			end
			-- UO_mix can make both heavy categories point at the same table.
			-- Avoid inserting the same variant twice into that shared pool.
			if type(heavy_r870) == "table" and heavy_r870 ~= heavy_g36 then
				table.insert(heavy_r870, zeal_heavy_sniper)
			end
		end
	end

	-- Marshal Marksmen share the same independent sniper category and cap as
	-- regular Snipers. Marshal Shields remain in the ordinary shield pool.
	if enabled_from("UO_MS") then
		add_sniper("america", "units/pd2_dlc_usm1/characters/ene_male_marshal_marksman_1/ene_male_marshal_marksman_1")
		local marshal_marksman = "units/pd2_dlc_usm1/characters/ene_male_marshal_marksman_2/ene_male_marshal_marksman_2"
		for _, faction in ipairs({"russia", "zombie", "murkywater", "federales"}) do
			add_sniper(faction, marshal_marksman)
		end
		has_assault_snipers = true
	end

	if has_assault_snipers then
		categories.FBI_groundsniper = {
			special_type = "sniper",
			unit_types = sniper_units,
			access = {
				acrobatic = true,
				walk = true
			}
		}
	else
		categories.FBI_groundsniper = nil
	end
end

-- Original Snipers in Assaults difficulty-based simultaneous-unit limits.
function UnitedOffensive:configure_sniper_spawn_limit(groupai_tweak_data, difficulty_index)
	if not groupai_tweak_data or type(groupai_tweak_data.special_unit_spawn_limits) ~= "table" then
		return
	end

	local limit
	if difficulty_index <= 3 then
		limit = 4
	elseif difficulty_index <= 5 then
		limit = 6
	elseif difficulty_index <= 7 then
		limit = 8
	else
		limit = 10
	end

	groupai_tweak_data.special_unit_spawn_limits.sniper = limit
end

-- Define the independent three-unit sniper assault spawn group.
function UnitedOffensive:configure_sniper_assault_spawn_group(groupai_tweak_data)
	if not groupai_tweak_data or not groupai_tweak_data.enemy_spawn_groups then
		return
	end

	local sniper_category = groupai_tweak_data.unit_categories
		and groupai_tweak_data.unit_categories.FBI_groundsniper
	local has_units = false

	if sniper_category and type(sniper_category.unit_types) == "table" then
		for _, faction in ipairs({"america", "russia", "zombie", "murkywater", "federales"}) do
			local units = sniper_category.unit_types[faction]
			if type(units) == "table" and #units > 0 then
				has_units = true
				break
			end
		end
	end

	if not has_units then
		groupai_tweak_data.enemy_spawn_groups.tac_sniper = nil
		return
	end

	groupai_tweak_data._tactics = groupai_tweak_data._tactics or {}
	groupai_tweak_data._tactics.groundsniper = {
		"ranged_fire",
		"flank",
		"provide_support"
	}

	groupai_tweak_data.enemy_spawn_groups.tac_sniper = {
		amount = {3, 3},
		spawn = {
			{
				amount_min = 3,
				freq = 1,
				amount_max = 3,
				rank = 2,
				unit = "FBI_groundsniper",
				tactics = groupai_tweak_data._tactics.groundsniper
			}
		}
	}
end

-- Keep the original Snipers in Assaults group weights/Streamlined Heisting behavior.
function UnitedOffensive:configure_sniper_assault_task_data(groupai_tweak_data)
	local assault_groups = groupai_tweak_data
		and groupai_tweak_data.besiege
		and groupai_tweak_data.besiege.assault
		and groupai_tweak_data.besiege.assault.groups

	if not assault_groups then
		return
	end

	if groupai_tweak_data.enemy_spawn_groups
		and groupai_tweak_data.enemy_spawn_groups.tac_sniper then
		if StreamHeist then
			assault_groups.tac_sniper = {5, 5, 5}
		else
			assault_groups.tac_sniper = {0.1, 0.1, 0.1}
		end
	else
		assault_groups.tac_sniper = nil
	end
end

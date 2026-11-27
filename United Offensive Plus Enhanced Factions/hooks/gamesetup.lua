-- Load packages needed by the custom unit pools.
Hooks:PostHook(
    GameSetup,
    "load_packages",
    "UO_LoadZealAndHeadlessPackages",
    function(self)
        local packages_to_load = {"packages/sm_wish"}

        -- The Halloween Headless Bulldozer belongs to the Prison Nightmare
        -- package. Only load it when its spawn option is enabled.
        if UnitedOffensive then
            UnitedOffensive:Load()

            -- USM2 contains the Marshal Shield units. Load it only when the
            -- early Marshal spawn option is enabled, avoiding extra package work otherwise.
            local marshal_difficulty = tonumber(UnitedOffensive.settings.UO_MS) or 1
            if marshal_difficulty > 1 then
                table.insert(packages_to_load, "packages/dlcs/usm2/game_base")
            end

            local headless_difficulty = tonumber(UnitedOffensive.settings.UO_HDOZER) or 1
            if headless_difficulty > 1 then
                table.insert(packages_to_load, "packages/job_help")
            end
        end

        for _, package_name in ipairs(packages_to_load) do
            if not PackageManager:loaded(package_name) then
                table.insert(self._loaded_diff_packages, package_name)
                PackageManager:load(package_name)
                if log then
                    log("[UO+] Loaded package: " .. package_name)
                end
            end
        end
    end
)

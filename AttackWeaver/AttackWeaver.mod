return {
    run = function()
        local path = "AttackWeaver/scripts/mods/AttackWeaver/AttackWeaver"
        new_mod("AttackWeaver", {
            mod_script = path,
            mod_data = path .. "_data",
            mod_localization = path .. "_localization",
        })
    end,
    packages = {},
}

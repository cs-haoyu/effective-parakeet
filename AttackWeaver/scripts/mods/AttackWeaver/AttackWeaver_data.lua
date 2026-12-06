local mod = get_mod("AttackWeaver")

local function bind(mode)
    return {
        setting_id = mode .. "_key",
        type = "keybind",
        default_value = {},
        keybind_trigger = "held",
        keybind_type = "function_call",
        function_name = "hold_" .. mode,
    }
end

return {
    name = mod:localize("mod_name"),
    description = mod:localize("description"),
    is_togglable = true,
    options = { widgets = { bind("light"), bind("special"), bind("weave") } },
}

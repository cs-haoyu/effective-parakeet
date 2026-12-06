local mod = get_mod("AttackWeaver")
local mode, owner, lastTemplate, lastAction, pendingRelease
local target, nextFrame = "light", 0
local acknowledged = setmetatable({}, { __mode = "k" })

local function reset()
    mode, owner, lastTemplate, lastAction, pendingRelease = nil, nil, nil, nil, nil
    target, nextFrame = "light", 0
end

local function ui_open()
    return not Managers.ui or Managers.ui:using_input()
        or (Managers.input and Managers.input:cursor_active())
end

local function bind(which)
    return function(down)
        if down and not ui_open() then
            mode = which
            target = which == "weave" and "light" or which
            nextFrame, lastAction = 0, nil
        elseif mode == which then
            mode = nil
            if not pendingRelease then reset() end
        end
    end
end

mod.hold_light = bind("light")
mod.hold_special = bind("special")
mod.hold_weave = bind("weave")
mod.on_disabled = reset
mod.on_game_state_changed = reset
mod.on_setting_changed = reset

-- weapon marks can use different action names for the same input
local function attack_kind(input)
    if input == "light_attack" then return "light" end
    if input == "special_action" or input == "special_action_hold" then return "special" end
end

local function action_map(template)
    local map = acknowledged[template]
    if map then return map end
    map = {}
    for name, action in pairs(template.actions) do
        local kind = attack_kind(action.start_input)
        if kind then map[name] = kind end
        for input, chain in pairs(action.allowed_chain_actions or {}) do
            kind = attack_kind(input)
            if kind and type(chain) == "table" and chain.action_name then map[chain.action_name] = kind end
        end
    end
    if template.special_action_name then map[template.special_action_name] = "special" end
    acknowledged[template] = map
    return map
end

-- Make each tap part of the normal input frame used by prediction and online play.
mod:hook("HumanInputHandler", "_parse_input", function(original, handler, cache, service, index)
    original(handler, cache, service, index)
    if not mode and not pendingRelease then return end

    local player = Managers.player and Managers.player:local_player(1)
    if handler._player ~= player or not player then return end
    local unit = player.player_unit
    local weapon = unit and Unit.alive(unit) and ScriptUnit.has_extension(unit, "weapon_system")
    local template = weapon and weapon:weapon_template()
    if ui_open() or not template or not table.contains(template.keywords or {}, "melee")
        or (owner and (owner ~= unit or template ~= lastTemplate)) then
        reset()
        return
    end
    owner, lastTemplate = unit, template
    local lookup = handler._action_lookup
    if pendingRelease then
        local prefix = pendingRelease
        pendingRelease = nil
        if not cache[lookup[prefix .. "_hold"]][index] then
            cache[lookup[prefix .. "_release"]][index] = true
        end
    end
    if not mode then
        reset()
        return
    end

    local frame = handler._frame
    if not frame then return end
    if mode == "weave" then
        local data = ScriptUnit.has_extension(unit, "unit_data_system")
        if not data then return end
        local action = data:read_component("weapon_action").current_action_name
        if lastAction and action ~= lastAction and action_map(template)[action] == target then
            target = target == "light" and "special" or "light"
            nextFrame = frame
        end
        lastAction = action
    end

    if frame < nextFrame or cache[lookup.action_one_hold][index]
        or cache[lookup.action_two_hold][index] or cache[lookup.weapon_extra_hold][index] then
        return
    end
    local actionInput = ScriptUnit.has_extension(unit, "action_input_system")
    if not actionInput or actionInput:peek_next_input("weapon_action") then return end
    local prefix = target == "light" and "action_one" or "weapon_extra"
    if cache[lookup[prefix .. "_release"]][index] then return end
    cache[lookup[prefix .. "_pressed"]][index] = true
    cache[lookup[prefix .. "_hold"]][index] = true
    pendingRelease = prefix
    nextFrame = frame + 3
end)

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

mod:hook("ActionInputParser", "_this_frames_inputs", function(original, parser, extension)
    local inputs = original(parser, extension)
    if (not mode and not pendingRelease) or parser._action_component_name ~= "weapon_action" then
        return inputs
    end

    local player = Managers.player and Managers.player:local_player(1)
    if not player or parser._unit ~= player.player_unit then return inputs end
    local template = parser._config_data.action_extension:weapon_template()
    if ui_open() or not template or not table.contains(template.keywords or {}, "melee")
        or (owner and (owner ~= parser or template ~= lastTemplate)) then
        reset()
        return inputs
    end
    owner, lastTemplate = parser, template

    -- finish the previous tap, including when the player just released the key
    if pendingRelease then
        local release = pendingRelease
        pendingRelease = nil
        if not inputs[release .. "_hold"] then inputs[release .. "_release"] = true end
    end
    if not mode then
        reset()
        return inputs
    end

    local frame = parser._last_fixed_frame
    local action = parser._action_component.current_action_name
    if mode == "weave" and lastAction and action ~= lastAction then
        if action_map(template)[action] == target then
            target = target == "light" and "special" or "light"
            nextFrame = frame
        end
    end
    lastAction = action

    -- keep manual attacks and blocking under the player's control
    if inputs.action_one_hold or inputs.action_two_hold or inputs.weapon_extra_hold
        or frame < nextFrame or parser:peek_next_input() then
        return inputs
    end
    local prefix = target == "light" and "action_one" or "weapon_extra"
    if inputs[prefix .. "_release"] then return inputs end
    inputs[prefix .. "_pressed"] = true
    inputs[prefix .. "_hold"] = true
    pendingRelease = prefix
    nextFrame = frame + 3
    return inputs
end)

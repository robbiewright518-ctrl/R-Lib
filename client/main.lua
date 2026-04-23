local resourceName = GetCurrentResourceName()

local function nui(action, data)
    SendNUIMessage({
        resource = resourceName,
        action = action,
        data = data,
    })
end

local function hexToRgb(hex)
    if type(hex) ~= 'string' then
        return nil
    end

    hex = hex:gsub('#', '')
    if #hex == 3 then
        hex = hex:sub(1, 1) .. hex:sub(1, 1) .. hex:sub(2, 2) .. hex:sub(2, 2) .. hex:sub(3, 3) .. hex:sub(3, 3)
    end

    if #hex ~= 6 then
        return nil
    end

    local r = tonumber(hex:sub(1, 2), 16)
    local g = tonumber(hex:sub(3, 4), 16)
    local b = tonumber(hex:sub(5, 6), 16)
    if not r or not g or not b then
        return nil
    end

    return r, g, b
end

CreateThread(function()
    Wait(0)
    local accent = Config.TextUI and Config.TextUI.theme and Config.TextUI.theme.accent or nil
    if accent then
        nui('theme:set', { accent = accent })
    end
end)

local pending = {
    progress = {},
    input = {},
    skill = {},
}

local function newId(prefix)
    return ('%s_%d_%d'):format(prefix, GetGameTimer(), math.random(1000, 9999))
end

local function normalizeTextUiOptions(opts)
    opts = opts or {}

    if type(opts) == 'string' then
        opts = { text = opts }
    end

    if not opts.text then
        opts.text = ''
    end

    if not opts.key then
        opts.key = Config.TextUI.defaultKey
    end

    if not opts.icon then
        opts.icon = Config.TextUI.defaultIcon
    end

    if not opts.position then
        opts.position = Config.TextUI.position
    end

    if opts.offsetY == nil then
        opts.offsetY = Config.TextUI.offsetY
    end

    return opts
end

local textUiState = {
    shown = false,
    visible = false,
    coords = nil,
    marker = nil,
    radius = nil,
}

CreateThread(function()
    while true do
        if textUiState.shown and textUiState.coords and Config.TextUI.marker and Config.TextUI.marker.enabled then
            local ped = PlayerPedId()
            local pcoords = GetEntityCoords(ped)

            local dist = #(pcoords - textUiState.coords)
            local drawDist = (Config.TextUI.marker.visibleDistance or 25.0)
            local radius = textUiState.radius

            local inside = true
            if radius then
                inside = dist <= radius
            end

            if dist <= drawDist then
                local m = textUiState.marker or {}
                local type_ = m.type or Config.TextUI.marker.type or 1
                local scale = m.scale or Config.TextUI.marker.scale or vec3(0.45, 0.45, 0.2)

                local alpha = 120
                if type(Config.TextUI.marker.color) == 'table' and Config.TextUI.marker.color[4] then
                    alpha = Config.TextUI.marker.color[4]
                end
                if type(m.color) == 'table' and m.color[4] then
                    alpha = m.color[4]
                end

                local r, g, b = nil, nil, nil
                if type(m.color) == 'table' and m.color[1] and m.color[2] and m.color[3] then
                    r, g, b = m.color[1], m.color[2], m.color[3]
                else
                    local accent = Config.TextUI and Config.TextUI.theme and Config.TextUI.theme.accent or nil
                    r, g, b = hexToRgb(accent)
                end

                if not r or not g or not b then
                    if type(Config.TextUI.marker.color) == 'table' then
                        r = Config.TextUI.marker.color[1] or 255
                        g = Config.TextUI.marker.color[2] or 255
                        b = Config.TextUI.marker.color[3] or 255
                    else
                        r, g, b = 255, 255, 255
                    end
                end

                DrawMarker(
                    type_,
                    textUiState.coords.x, textUiState.coords.y, textUiState.coords.z - 0.95,
                    0.0, 0.0, 0.0,
                    0.0, 0.0, 0.0,
                    scale.x, scale.y, scale.z,
                    r, g, b, alpha,
                    (m.bobUpAndDown ~= nil and m.bobUpAndDown or Config.TextUI.marker.bobUpAndDown) == true,
                    (m.faceCamera ~= nil and m.faceCamera or Config.TextUI.marker.faceCamera) == true,
                    2,
                    (m.rotate ~= nil and m.rotate or Config.TextUI.marker.rotate) == true,
                    nil, nil, false
                )

                if inside and not textUiState.visible then
                    textUiState.visible = true
                    nui('textui:show', {
                        text = textUiState.text or '',
                        key = textUiState.key,
                        icon = textUiState.icon,
                        position = textUiState.position,
                        offsetY = textUiState.offsetY,
                        accent = textUiState.accent,
                    })
                elseif (not inside) and textUiState.visible then
                    textUiState.visible = false
                    nui('textui:hide', {})
                end
            end
            Wait(0)
        else
            Wait(200)
        end
    end
end)

local function normalizeNotifyOptions(opts)
    opts = opts or {}

    if type(opts) == 'string' then
        opts = { description = opts }
    end

    if not opts.title then
        opts.title = ''
    end

    if not opts.description then
        opts.description = ''
    end

    if not opts.type then
        opts.type = 'info' -- info | success | warning | error
    end

    if not opts.duration then
        opts.duration = Config.Notifications.defaultDurationMs
    end

    return opts
end

local function normalizeMenuOptions(opts)
    opts = opts or {}

    if not opts.id then
        opts.id = ('menu_%d'):format(GetGameTimer())
    end

    if not opts.title then
        opts.title = ''
    end

    if not opts.options then
        opts.options = {}
    end

    return opts
end

local openMenus = {}
local activeContext = nil

CreateThread(function()
    while true do
        if activeContext and activeContext.closeDistance then
            local ped = PlayerPedId()
            local coords = GetEntityCoords(ped)
            if #(coords - activeContext.origin) > activeContext.closeDistance then
                exports[resourceName]:hideContext()
            end
            Wait(200)
        else
            Wait(500)
        end
    end
end)

exports('showTextUI', function(opts)
    opts = normalizeTextUiOptions(opts)

    textUiState.shown = true
    textUiState.visible = false
    if opts.coords then
        textUiState.coords = opts.coords
    end
    if opts.marker then
        textUiState.marker = opts.marker
    end

    if textUiState.coords and Config.TextUI.marker and Config.TextUI.marker.scale then
        local m = textUiState.marker or {}
        local scale = m.scale or Config.TextUI.marker.scale
        textUiState.radius = scale and scale.x or nil
    else
        textUiState.radius = nil
    end
    textUiState.text = opts.text
    textUiState.key = opts.key
    textUiState.icon = opts.icon
    textUiState.position = opts.position
    textUiState.offsetY = opts.offsetY
    textUiState.accent = (opts.accent or (Config.TextUI.theme and Config.TextUI.theme.accent) or nil)

    if not textUiState.coords or not textUiState.radius then
        textUiState.visible = true
        nui('textui:show', {
            text = opts.text,
            key = opts.key,
            icon = opts.icon,
            position = opts.position,
            offsetY = opts.offsetY,
            accent = textUiState.accent,
        })
    end
end)

exports('hideTextUI', function()
    textUiState.shown = false
    textUiState.visible = false
    textUiState.coords = nil
    textUiState.marker = nil
    textUiState.radius = nil
    nui('textui:hide', {})
end)

exports('setTextUICoords', function(coords, marker)
    if coords then
        textUiState.coords = coords
    end
    if marker then
        textUiState.marker = marker
    end
end)

exports('clearTextUICoords', function()
    textUiState.coords = nil
    textUiState.marker = nil
end)

exports('notify', function(opts)
    opts = normalizeNotifyOptions(opts)
    nui('notify:add', {
        title = opts.title,
        description = opts.description,
        type = opts.type,
        duration = opts.duration,
        position = (opts.position or Config.Notifications.position),
        maxVisible = Config.Notifications.maxVisible,
    })
end)

exports('registerContext', function(menu)
    menu = normalizeMenuOptions(menu)
    openMenus[menu.id] = {
        title = menu.title,
        options = menu.options,
    }
end)

exports('showContext', function(id, opts)
    local menu = openMenus[id]
    if not menu then
        return false
    end

    opts = opts or {}

    activeContext = {
        id = id,
        origin = GetEntityCoords(PlayerPedId()),
        closeDistance = opts.closeDistance,
    }

    SetNuiFocus(true, true)
    nui('context:open', {
        id = id,
        title = menu.title,
        options = menu.options,
        widthPx = Config.ContextMenu.widthPx,
    })

    return true
end)

exports('hideContext', function()
    SetNuiFocus(false, false)
    activeContext = nil
    nui('context:close', {})
end)

exports('progressCircle', function(opts)
    opts = opts or {}
    local id = newId('progress')

    local p = promise.new()
    pending.progress[id] = p

    SetNuiFocus(true, true)
    nui('progress:open', {
        id = id,
        duration = opts.duration or 1000,
        label = opts.label or 'Working...',
        canCancel = (opts.canCancel ~= false),
        accent = opts.accent,
    })

    local result = Citizen.Await(p)
    pending.progress[id] = nil
    SetNuiFocus(false, false)

    return result and (result.cancelled ~= true)
end)

exports('inputDialog', function(title, fields, opts)
    opts = opts or {}
    local id = newId('input')

    local p = promise.new()
    pending.input[id] = p

    SetNuiFocus(true, true)
    nui('input:open', {
        id = id,
        title = title or 'Input',
        fields = fields or {},
        accent = opts.accent,
    })

    local result = Citizen.Await(p)
    pending.input[id] = nil
    SetNuiFocus(false, false)

    if not result or result.cancelled then
        return nil
    end

    return result.values
end)

exports('skillCheck', function(opts)
    opts = opts or {}
    local id = newId('skill')

    local p = promise.new()
    pending.skill[id] = p

    SetNuiFocus(true, true)
    nui('skill:open', {
        id = id,
        title = opts.title or 'Skillcheck',
        instructions = opts.instructions or 'Press the key when the marker is inside the zone',
        key = opts.key or 'E',
        speed = opts.speed or 1.0,
        zoneStart = opts.zoneStart,
        zoneWidth = opts.zoneWidth,
        canCancel = (opts.canCancel ~= false),
        accent = opts.accent,
    })

    local result = Citizen.Await(p)
    pending.skill[id] = nil
    SetNuiFocus(false, false)

    return result and (result.success == true) and (result.cancelled ~= true)
end)

RegisterNUICallback('r_lib:context:selected', function(data, cb)
    local id = data and data.id
    local optionId = data and data.optionId

    if id and optionId then
        TriggerEvent('r_lib:context:selected', id, optionId)
        TriggerServerEvent('r_lib:context:selected', id, optionId)
    end

    cb({ ok = true })
end)

RegisterNUICallback('r_lib:context:close', function(_, cb)
    exports[resourceName]:hideContext()
    cb({ ok = true })
end)

RegisterNUICallback('r_lib:progress:done', function(data, cb)
    local id = data and data.id
    if id and pending.progress[id] then
        pending.progress[id]:resolve({ cancelled = (data.cancelled == true) })
    end
    cb({ ok = true })
end)

RegisterNUICallback('r_lib:input:done', function(data, cb)
    local id = data and data.id
    if id and pending.input[id] then
        pending.input[id]:resolve({ cancelled = (data.cancelled == true), values = data.values })
    end
    cb({ ok = true })
end)

RegisterNUICallback('r_lib:skill:done', function(data, cb)
    local id = data and data.id
    if id and pending.skill[id] then
        pending.skill[id]:resolve({
            success = (data.success == true),
            cancelled = (data.cancelled == true),
        })
    end
    cb({ ok = true })
end)

local resourceName = GetCurrentResourceName()

local function openTestMenu()
    exports[resourceName]:registerContext({
        id = 'r_lib_test',
        title = 'R-Lib Test Menu',
        options = {
            {
                id = 'notify_success',
                title = 'Notification (success)',
                description = 'Shows a success notification',
            },
            {
                id = 'notify_error',
                title = 'Notification (error)',
                description = 'Shows an error notification',
            },
            {
                id = 'textui_show',
                title = 'Show TextUI',
                description = 'Shows "Press E to interact" on the right side',
            },
            {
                id = 'textui_hide',
                title = 'Hide TextUI',
                description = 'Hides the TextUI',
            },
            {
                id = 'progress',
                title = 'Progress circle',
                description = 'Shows a 3.5s progress circle (ESC cancel)',
            },
            {
                id = 'input',
                title = 'Input dialog',
                description = 'Shows text/number/select dialog',
            },
            {
                id = 'skill',
                title = 'Skillcheck',
                description = 'Press E when marker is in the green zone',
            },
        }
    })

    exports[resourceName]:showContext('r_lib_test')
end

RegisterCommand('rlib', function()
    openTestMenu()
end)

RegisterNetEvent('r_lib:context:selected', function(menuId, optionId)
    if menuId ~= 'r_lib_test' then
        return
    end

    if optionId == 'notify_success' then
        exports[resourceName]:notify({
            title = 'R-Lib',
            description = 'Success notification works!',
            type = 'success',
        })
    elseif optionId == 'notify_error' then
        exports[resourceName]:notify({
            title = 'R-Lib',
            description = 'Error notification works!',
            type = 'error',
        })
    elseif optionId == 'textui_show' then
        exports[resourceName]:showTextUI({
            text = 'Press E to interact',
            key = 'E',
            position = 'right',
        })
    elseif optionId == 'textui_hide' then
        exports[resourceName]:hideTextUI()
    elseif optionId == 'progress' then
        local ok = exports[resourceName]:progressCircle({
            duration = 3500,
            label = 'Testing progress...',
            canCancel = true,
        })

        if ok then
            exports[resourceName]:notify({ title = 'R-Lib', description = 'Progress finished!', type = 'success' })
        else
            exports[resourceName]:notify({ title = 'R-Lib', description = 'Progress cancelled!', type = 'warning' })
        end
    elseif optionId == 'input' then
        local values = exports[resourceName]:inputDialog('R-Lib Input', {
            { type = 'text', name = 'name', label = 'Name', placeholder = 'John', required = true },
            { type = 'number', name = 'amount', label = 'Amount', default = 5, min = 1, max = 100 },
            { type = 'select', name = 'fruit', label = 'Fruit', default = 'Apple', options = { 'Apple', 'Orange', 'Banana' } },
        })

        if values then
            exports[resourceName]:notify({
                title = 'Input Result',
                description = ('name=%s amount=%s fruit=%s'):format(values.name or '', tostring(values.amount), values.fruit or ''),
                type = 'info',
            })
        else
            exports[resourceName]:notify({ title = 'R-Lib', description = 'Input cancelled', type = 'warning' })
        end
    elseif optionId == 'skill' then
        local ok = exports[resourceName]:skillCheck({
            title = 'Skillcheck',
            key = 'E',
            speed = 1.2,
            zoneStart = 0.42,
            zoneWidth = 0.16,
            canCancel = true,
        })

        if ok then
            exports[resourceName]:notify({ title = 'R-Lib', description = 'Skillcheck success!', type = 'success' })
        else
            exports[resourceName]:notify({ title = 'R-Lib', description = 'Skillcheck failed/cancelled', type = 'error' })
        end
    end
end)

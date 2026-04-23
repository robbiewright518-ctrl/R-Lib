RegisterNetEvent('r_lib:context:selected', function(id, optionId)
    local src = source
    TriggerEvent('r_lib:context:selected:server', src, id, optionId)
end)

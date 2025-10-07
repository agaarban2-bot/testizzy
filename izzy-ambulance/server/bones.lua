local Framework, frameworkName = getFramework()

RegisterNetEvent("izzy-ambulance:server:checkPlayer", function(closestPlayer, closestPed)
    local doctorId = source

    TriggerClientEvent("izzy-ambulance:client:getPlayerBones", closestPlayer, doctorId, closestPed, itemlist, closestPlayer)
end)

RegisterNetEvent('izzy-ambulance:useItem')
AddEventHandler('izzy-ambulance:useItem', function(info, target, part, item)    
    TriggerClientEvent('izzy-ambulance:useItem', target, info, source, part, item)
end)

RegisterNetEvent('izzy-ambulance:revive')
AddEventHandler('izzy-ambulance:revive', function(doctor, parts)
    TriggerClientEvent('izzy-ambulance:revive', doctor, parts)
end)

RegisterNetEvent('izzy-ambulance:heal')
AddEventHandler('izzy-ambulance:heal', function(doctor, parts)
    TriggerClientEvent('izzy-ambulance:heal', doctor, parts)
end)

RegisterNetEvent('izzy-ambulance:askBones')
AddEventHandler('izzy-ambulance:askBones', function(target)
    if target then
        TriggerClientEvent('izzy-ambulance:askBones', target, source)
    end
end)

RegisterNetEvent('izzy-ambulance:sendBones')
AddEventHandler('izzy-ambulance:sendBones', function(doctor, parts, isDead)
    TriggerClientEvent('izzy-ambulance:sendBones', doctor, parts, isDead)
end)

lib.callback.register('izzy-ambulance:checkItem', function(source, item)
    local Player = getPlayer(source)
    local identifier = Player.identifier or Player.PlayerData.citizenid

    if frameworkName == "esx" then
        local item = Player.getInventoryItem(item)
        local amount = item.count or item.amount

        if amount > 0 then
            return true
        else
            return false
        end
    else
        local itemg = Player.Functions.GetItemByName(item)
        if itemg then
            local amount = itemg.count or itemg.amount

            if amount > 0 then
                return true
            else
                return false
            end
        else
            return false
        end
    end
end)


RegisterNetEvent('izzy-ambulance:removeItem', function(target, item, amount)
    local Player = getPlayer(target)

    if frameworkName == 'esx' then
        Player.removeInventoryItem(item, amount)
    else
        Player.Functions.RemoveItem(item, amount)
    end
end)
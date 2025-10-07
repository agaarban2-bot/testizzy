local Framework, frameworkName = getFramework()

lib.callback.register('izzy-ambulance:sendBill', function(source, id, invoice)
    local database = GetJsonData()

    local Player = getPlayer(source)
    local targetPlayer = getPlayer(tonumber(id))
    local info = database["invoices"][tonumber(invoice)]

    if info then
        -- here your code
        -- TriggerClientEvent('stg-billing:send', source, id, info.name, info.price)
        
        exports['codem-billing']:createBilling(source, id, info.price, info.name, "ambulance")
        return true
    else
        debug('invoice not found: '..invoice)
        return false
    end
end)

RegisterNetEvent('izzy-ambulance:openBossMenu')
AddEventHandler('izzy-ambulance:openBossMenu', function()
    local Player = getPlayer(source)
    if Player and Player.job.grade_name == 'boss' then
        TriggerClientEvent('esx_society:openBossMenu', source, Player.job.name, function(data, menu)
            menu.close()
        end, {wash = false})
    end
end)

RegisterNetEvent('izzy-ambulance:openInventory')
AddEventHandler('izzy-ambulance:openInventory', function(name)
    local data = { label = 'Storage', maxweight = 400000, slots = 500 }
    exports['qb-inventory']:OpenInventory(source, name, data)
end)

RegisterNetEvent('izzy-ambulance:createStash')
AddEventHandler('izzy-ambulance:createStash', function(name, inv)
    local Player = getPlayer(source)
    local identifier = Player.identifier or Player.PlayerData.citizenid

    identifier = "ambulance"..identifier

    if inv == "ox" then
        exports.ox_inventory:RegisterStash(identifier, identifier, 75, 1000000)
        
    elseif inv == "qb" then
        TriggerClientEvent("inventory:client:OpenInventory", source, {
            type = "stash",
            name = name,
            maxweight = 1000000,
            slots = 75
        })
    end
end)

function getPlayer(source)
    if frameworkName == "esx" then
        return Framework.GetPlayerFromId(source)
    else
        return Framework.Functions.GetPlayer(source)
    end
end

GetJsonData = function()
    local data = LoadResourceFile(GetCurrentResourceName(), 'data.json')
    if data then
        return json.decode(data)
    else
        return {}
    end
end

function getMessage(message)
    return Izzy.Locales[Izzy.Language][message] or "Message Not Found: "..message
end

function getName(source, identifier)
    if frameworkName == "esx" then
        local Info = MySQL.Sync.fetchAll("SELECT * FROM users WHERE identifier = @identifier", {["@identifier"] = identifier})
        return Info[1].firstname.." "..Info[1].lastname
    else
        local Player = getPlayer(source)
        if Player then 
            return Player.PlayerData.charinfo.firstname.." "..Player.PlayerData.charinfo.lastname
        else
            return "Not Found"
        end
    end
end

function debug(txt)
    if Izzy.Debug then
        print("[Debug] [izzy-ambulance] "..txt)
    end
end

RegisterNetEvent('izzy-ambulance:resetStats', function()
    if frameworkName == 'esx' then
        TriggerClientEvent('esx_basicneeds:resetStatus', source)
    else
        local Player = Framework.Functions.GetPlayer(source)
        if not Player then return end
    
        Player.Functions.SetMetaData('hunger', 100)
        Player.Functions.SetMetaData('thirst', 100)
        TriggerClientEvent('hud:client:UpdateNeeds', source, 100, 100)
    end
end)
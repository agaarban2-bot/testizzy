local Framework, frameworkName = getFramework()
local calls = {}

Citizen.CreateThread(function()
    local database = GetJsonData()

    if not database["invoices"] then
        database["invoices"] = {}
    end

    SaveResourceFile(GetCurrentResourceName(), 'data.json', json.encode(database), -1)
end)

lib.callback.register('izzy-ambulance:getCalls', function()
    return calls
end)

lib.callback.register('izzy-ambulance:getCoords', function(source, id)
    calls[id]["players"][source] = true

    return calls[id].coords
end)

lib.callback.register('izzy-ambulance:deleteCall', function(source, id)
    calls[id] = nil

    return true
end)

lib.callback.register('izzy-ambulance:getInformation', function(source, id)
    local job = getJob(source)

    return {
        medicers = getMedicNumber(),
        rank = job.label,
        salary = job.salary
    }
end)

lib.callback.register('izzy-ambulance:buyItem', function(source, data)
    local total = tonumber(data.price)*tonumber(data.amount)
    local money = 0
    
    local Player = getPlayer(source)


    if frameworkName == "esx" then
        if data.method == "cash" then
            money = Player.getMoney()
        else
            money = Player.getAccount('bank').money
        end
    else
        if data.method == "cash" then
            money = Player.PlayerData.money["cash"]
        else
            money = Player.PlayerData.money["bank"]
        end
    end

    if money >= total then

        if frameworkName == "esx" then
            Player.addInventoryItem(data.item, tonumber(data.amount))

            if data.method == "cash" then
                Player.removeMoney(total)
            else
                Player.removeAccountMoney('bank', total)
            end
        else
            Player.Functions.AddItem(data.item, tonumber(data.amount))

            if data.method == "cash" then
                Player.Functions.RemoveMoney('cash', total)
            else
                Player.Functions.RemoveMoney('bank', total)
            end
        end

        return true 
    else
        return false
    end
end)

RegisterNetEvent('izzy-ambulance:clearInventory')
AddEventHandler('izzy-ambulance:clearInventory', function()
    local Player = getPlayer(source)
    if Izzy.RemoveItemsAfterBed then
        if frameworkName == "esx" then
            if Player then
                for i=#Player.inventory, 1, -1 do
                    local item = Player.inventory[i]
                    if item.count > 0 then
                        Player.removeInventoryItem(item.name, item.count)
                    end
                end
            end
        else
            Player.Functions.ClearInventory()
        end
    end
end)

lib.callback.register('izzy-ambulance:getMoney', function(source, id)
    local Player = getPlayer(source)

    local money = 0

    if frameworkName == "esx" then
        money = Player.getMoney()
    else
        money = Player.PlayerData.money["cash"]
    end

    return money
end)

lib.callback.register('izzy-ambulance:addInvoice', function(source, data)
    local database = GetJsonData()

    table.insert(database.invoices, {
        name = data.name,
        price = tonumber(data.price)
    })

    SaveResourceFile(GetCurrentResourceName(), 'data.json', json.encode(database), -1)

    return true
end)

lib.callback.register('izzy-ambulance:isDoctor', function(source)
    local job = getJob(source)

    if job.name == "ambulance" then
        return true
    else
        return false
    end
end)

lib.callback.register('izzy-ambulance:deleteInvoice', function(source, id)
    local database = GetJsonData()

    database.invoices[id] = nil

    SaveResourceFile(GetCurrentResourceName(), 'data.json', json.encode(database), -1)

    return true
end)

lib.callback.register('izzy-ambulance:getInvoices', function(source, data)
    local database = GetJsonData()

    return database.invoices
end)

lib.callback.register('izzy-ambulance:getName', function(source, id)
    if not id then
        id = source
    end

    local Player = getPlayer(id)

    if Player then
        local identifier = Player.identifier or Player.PlayerData.citizenid
        return getName(id, identifier)
    else
        return "Not Found"
    end
end)

RegisterNetEvent('izzy-ambulance:fixBag')
AddEventHandler('izzy-ambulance:fixBag', function(coords)
    TriggerClientEvent('izzy-ambulance:fixBag', -1, coords)
end)

lib.callback.register('izzy-ambulance:getIdentifier', function(source)
    local Player = getPlayer(source)

    return Player.identifier or Player.PlayerData.citizenid
end)

Citizen.CreateThread(function()
    while true do
        for k,v in pairs(calls) do
            local new = v.time-60000
            if new <= 0 then
                calls[k] = nil
            else
                calls[k].time = new
            end
        end
        Citizen.Wait(60000)
    end
end)

RegisterNetEvent("izzy-ambulance:removeSedye", function(netId)
    TriggerClientEvent('izzy-ambulance:removeSedye', -1, netId)
end)

RegisterNetEvent("izzy-ambulance:addSedye", function (netId)
    TriggerClientEvent('izzy-ambulance:addSedye', -1, netId)
end)

lib.callback.register('izzy-ambulance:call', function(source, data, street, coords, dispatch, time)
    local source = source
    local Player = getPlayer(source)
    local identifier = Player.identifier or Player.PlayerData.citizenid

    if not data.name then
        data.name = getName(source, identifier)
        data.reason = getMessage('injured')
    end

    table.insert(calls, {
        id = source,
        street = street,
        name = data.name,
        reason = data.reason,
        coords = coords,
        players = {},
        time = Izzy.CallTimeOut,
        isDead = dispatch,
        date = time
    })


    if dispatch then
        TriggerClientEvent('izzy-ambulance:dispatch', source)

        if frameworkName == "esx" then
            local xPlayers = Framework.GetPlayers()
        
            for i=1, #xPlayers, 1 do
                local xPlayer = Framework.GetPlayerFromId(xPlayers[i])
                if xPlayer.job.name == 'ambulance' then
                    TriggerClientEvent('izzy-ambulance:call', xPlayers[i], {
                        street = street,
                        name = data.name,
                        reason = data.reason,
                        coords = coords,
                        targetId = source
                    })
                end
            end
        else
            local players = Framework.Functions.GetPlayers()
        
            for _, playerId in ipairs(players) do
                local Player = Framework.Functions.GetPlayer(playerId)

                if Player.PlayerData.job.name == 'ambulance' then
                    TriggerClientEvent('izzy-ambulance:call', playerId, {
                        street = street,
                        name = data.name,
                        reason = data.reason,
                        coords = coords,
                        targetId = source
                    })
                end
            end
        end
    end
    return true
end)

function getMedicNumber()
    local number = 0

    if frameworkName == "esx" then
        local xPlayers = Framework.GetPlayers()
    
        for i=1, #xPlayers, 1 do
            local xPlayer = Framework.GetPlayerFromId(xPlayers[i])
            if xPlayer.job.name == 'ambulance' then
                number = number+1
            end
        end
    else
        local players = Framework.Functions.GetPlayers()
    
        for _, playerId in ipairs(players) do
            local Player = Framework.Functions.GetPlayer(playerId)
            if Player.PlayerData.job.name == 'ambulance' then
                number = number+1
            end
        end
    end

    return number
end

function getJob(source)
    local data = {
        name = "unemployed",
        label = "Not Found",
        salary = 0
    }

    local Player = getPlayer(source)

    if frameworkName == "esx" then
        data = {
            name = Player.job.name,
            label = Player.job.grade_label,
            salary = getSalary(Player.job.name, Player.job.grade)
        }
    else
        data = {
            name = Player.PlayerData.job.name,
            label = Player.PlayerData.job.grade.name,
            salary = Player.PlayerData.job.grade.payment or 0
        }
    end
    
    return data
end

function getSalary(job, grade)
    local Info = MySQL.Sync.fetchAll("SELECT salary FROM job_grades WHERE job_name = @job_name AND grade = @grade", {
        ["@job_name"] = job,
        ["@grade"] = grade
    })
    if Info[1] then
        return Info[1].salary
    else
        return 0
    end
end

RegisterServerEvent('izzy-ambulance:animation')
AddEventHandler('izzy-ambulance:animation', function(targetid, playerheading, playerCoords,  playerlocation)
    TriggerClientEvent('izzy-ambulance:animation:victim', targetid, playerheading, playerCoords, playerlocation)
    TriggerClientEvent('izzy-ambulance:animation:doctor', source)
end)

RegisterServerEvent('izzy-ambulance:prop:attachSedye')
AddEventHandler('izzy-ambulance:prop:attachSedye', function(target)
    TriggerClientEvent('izzy-ambulance:prop:attachSedye', target)
end)

if frameworkName == "esx" then
    Framework.RegisterServerCallback('esx_ambulancejob:getDeathStatus', function(source, cb)
        local xPlayer = Framework.GetPlayerFromId(source)
        MySQL.scalar('SELECT is_dead FROM users WHERE identifier = ?', {xPlayer.identifier}, function(isDead)
            cb(isDead)
        end)
    end)
end

if frameworkName == "esx" then
    RegisterNetEvent('esx_ambulancejob:setDeathStatus')
    AddEventHandler('esx_ambulancejob:setDeathStatus', function(isDead)
        local xPlayer = Framework.GetPlayerFromId(source)

        if type(isDead) == 'boolean' then
            MySQL.update('UPDATE users SET is_dead = ? WHERE identifier = ?', {isDead, xPlayer.identifier})
        end
    end)
end

if frameworkName == "qb" then
    RegisterNetEvent('hospital:server:SetDeathStatus', function(isDead)
        local src = source
        local Player = Framework.Functions.GetPlayer(src)
        if Player then
            Player.Functions.SetMetaData('isdead', isDead)
        end
    end)

    for k, v in pairs(Izzy.Items) do
        Framework.Functions.CreateUseableItem(k, function(src, item)
            local Player = Framework.Functions.GetPlayer(src)
            if Player then
                TriggerClientEvent('izzy-ambulance:client:useItem', src, v)
                Player.Functions.RemoveItem(k, 1)
            end
        end)
    end
end

lib.callback.register('izzy-ambulance:server:isHasJob', function(source)
    local src = source
    
    if frameworkName == "qb" then
        local Player = getPlayer(src)
        if Player and Player.job.name == 'ambulance' and Player.job.grade_name == Izzy.BossGrade then
            return true
        end
    else
        local xPlayer = Framework.GetPlayerFromId(src)
        if xPlayer.job.name == 'ambulance' and xPlayer.job.grade_name == 'boss' then
            return true
        end
    end
    
    return false
end)


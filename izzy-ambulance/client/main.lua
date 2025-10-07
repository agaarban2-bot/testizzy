RegisterCommand(Izzy.CallCommand, function()
    SendNUIMessage({
        action = "call"
    })
    SetNuiFocus(true, true)
end)



function mdt()
    loadCalls()
    loadInfo()
    loadInvoice()

    playTabletAnimation()

    SendNUIMessage({
        action = "openMDT"
    })
    SetNuiFocus(true, true)
end

function isOnDuty()
    local fw, name = getFramework()
    local isQB = name  == "qb"

    local duty = true
    if isQB then
        duty = fw.Functions.GetPlayerData().job.onduty
    end

    return duty
end

RegisterCommand('actionMenu', function()
    if isDoctor(true) and isOnDuty() then
        SendNUIMessage({
            action = "actionMenu"
        })
        SetNuiFocus(true, true)
    end
end)

RegisterNUICallback('action', function(data, cb)
    if data.action == "mdt" then
        mdt()
    elseif data.action == "carry" then
        carryNear()
    elseif data.action == "medicer" then
        medicerMenu()
    elseif data.action == "stretcher_spawn" then
        stretcherSpawn()
    elseif data.action == "stretcher_attach" then
        stretcherAttach()
    elseif data.action == "stretcher_push" then
        stretcherPush()
    elseif data.action == "stretcher_vehicle" then
        stretcherVehicle()
    elseif data.action == "wheel" then
        wheelChair()
    elseif data.action == "bag" then
        medicalBag()
    elseif data.action == "ground" then
        putGround()
    end
end)

RegisterCommand("duty", function()
    print("duty change")
    TriggerServerEvent('QBCore:ToggleDuty')
end, false)

RegisterKeyMapping('actionMenu', 'Open Action Menu', 'keyboard', Izzy.ActionMenu)

function loadCalls()
    local fetch = lib.callback.await('izzy-ambulance:getCalls', false)

    SendNUIMessage({
        action = "resetCall"
    })

    local max = #fetch
    
    while max > 0 do
        local players = 0
        for k,v in pairs(fetch[max].players) do
            players = players+1
        end

        SendNUIMessage({
            action = "addCall",
            id = max,
            players = players,
            value = fetch[max]
        })
        max = max-1
        Citizen.Wait(0)
    end

end

function loadInfo()
    local fetch = lib.callback.await('izzy-ambulance:getInformation', false)

    SendNUIMessage({
        action = "updateInformation",
        medicers = fetch.medicers,
        rank = fetch.rank,
        salary = fetch.salary
    })
end

function closeNUI()
    SetNuiFocus(false, false)
    stopTabletAnimation()

    DestroyCam(Cam, true)
    RenderScriptCams(false, true, 1000, true, true)
    SetNuiFocus(false, false)
    Cam = nil

    SendNUIMessage({
        action = "closemenuall"
    })
end

RegisterNUICallback('exit', function(data, cb)
    closeNUI()
end)

RegisterNUICallback('call', function(data, cb)
    local playerPed = PlayerPedId()
    local coords = GetEntityCoords(playerPed)
    local streetHash, crossingHash = GetStreetNameAtCoord(coords.x, coords.y, coords.z)
    local streetName = GetStreetNameFromHashKey(streetHash)

    local fetch = lib.callback.await('izzy-ambulance:call', false, data, streetName, coords, false, getTime())

    if fetch then
        notify('call_success')
        debug('call successfully sent.')
        cb(true)
    else
        debug('call event canceled')
        cb(false)
    end
end)

function getTime()
    local hours = GetClockHours()
    local minutes = GetClockMinutes()
    
    local formattedHours = string.format("%02d", hours)
    local formattedMinutes = string.format("%02d", minutes)
    return formattedHours .. ":" .. formattedMinutes
end

RegisterNUICallback('mark', function(data, cb)
    local fetch = lib.callback.await('izzy-ambulance:getCoords', false, tonumber(data.id))

    if fetch then
        loadCalls()
        SetNewWaypoint(fetch.x, fetch.y)
        notify('marked')
        cb(true)

        debug('successfully marked.')
    else
        cb(false)

        debug('mark event canceled')
    end
end)

RegisterNUICallback('deleteCall', function(data, cb)
    local fetch = lib.callback.await('izzy-ambulance:deleteCall', false, tonumber(data.id))

    if fetch then
        loadCalls()
        notify('delete_call')
        cb(true)

        debug('call succesfully deleted.')
    end
end)

RegisterNUICallback('addBill', function(data, cb)
    local fetch = lib.callback.await('izzy-ambulance:addInvoice', false, data)

    if fetch then
        loadInvoice()

        notify('add_bill')
        cb(true)

        debug('bill succesfully added.')
    end
end)

RegisterNUICallback('selectInvoice', function(data, cb)
    local fetch = lib.callback.await('izzy-ambulance:getInvoices', false)
    local id = tonumber(data.id)
    local first = true

    if id then
        for k,v in pairs(fetch) do
            if id == k then
                SendNUIMessage({
                    action = "addInvoice2",
                    id = k,
                    value = v,
                    first = first
                })
                first = false
            end
        end
    end

    for k,v in pairs(fetch) do
        if k ~= id then
            SendNUIMessage({
                action = "addInvoice2",
                id = k,
                value = v,
                first = first
            })
            first = false
        end
    end
end)

RegisterNUICallback('removeInvoice', function(data, cb)
    local fetch = lib.callback.await('izzy-ambulance:deleteInvoice', false, tonumber(data.id))

    if fetch then
        loadInvoice()

        notify('remove_bill')
        cb(true)

        debug('bill succesfully removed.')
    end
end)

local players = {}

function loadInvoice()
    local fetch = lib.callback.await('izzy-ambulance:getInvoices', false)
    local first = true

    SendNUIMessage({
        action = "resetInvoices"
    })

    for k,v in pairs(fetch) do
        SendNUIMessage({
            action = "addInvoice",
            id = k,
            value = v,
            first = first
        })
        first = false
    end

    players = getNearbyPlayers()
    first = true

    SendNUIMessage({
        action = "resetPlayers"
    })

    for k,v in pairs(players) do
        SendNUIMessage({
            action = "addPlayer",
            id = v.id,
            value = v,
            first = first
        })
        first = false
    end
end

RegisterNUICallback('selectPlayer', function(data, cb)
    local first = true
    local id = tonumber(data.id)

    for k,v in pairs(players) do
        if v.id == id then
            SendNUIMessage({
                action = "addPlayer",
                id = v.id,
                value = v,
                first = first
            })
            first = false
            break
        end
    end

    for k,v in pairs(players) do
        if id ~= v.id then
            SendNUIMessage({
                action = "addPlayer",
                id = v.id,
                value = v,
                first = first
            })
            first = false
        end
    end
end)

function getNearbyPlayers()
    local players = GetActivePlayers()
    local nearbyPlayers = {}
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)

    for _, playerId in ipairs(players) do
        local targetPed = GetPlayerPed(playerId)
        if targetPed ~= playerPed then
            local targetCoords = GetEntityCoords(targetPed)
            local distance = #(playerCoords - targetCoords)
            if distance <= 20 then
                local fetch = lib.callback.await('izzy-ambulance:getName', false, GetPlayerServerId(playerId))

                table.insert(nearbyPlayers, {
                    id = GetPlayerServerId(playerId),
                    ped = targetPed,
                    name = fetch,
                    coords = targetCoords,
                    distance = distance
                })
            end
        end
    end

    return nearbyPlayers
end

function isDoctor(notifyV)
    local fetch = lib.callback.await('izzy-ambulance:isDoctor', false)

    if not fetch and not notifyV then
        notify('no_perm')
    end

    return fetch
end

local marketLoaded = false

function openMarket()
    if isDoctor() then
        if not marketLoaded then
            local fetch = lib.callback.await('izzy-ambulance:getName', false, GetPlayerServerId(PlayerId()))

            SendNUIMessage({
                action = "updateMarket",
                name = fetch,
                mugshot = GetMugShot(PlayerPedId(), true)
            })

            for k,v in pairs(Izzy.Items) do
                SendNUIMessage({
                    action = "addItemMarket",
                    id = k,
                    value = v
                })
            end
            marketLoaded = true
        end
        local fetch = lib.callback.await('izzy-ambulance:getMoney', false)

        SendNUIMessage({
            action = "openMarket",
            money = fetch
        })

        SetNuiFocus(true, true)
    end
end

RegisterNUICallback('sendBill', function(data, cb)
    local fetch = lib.callback.await('izzy-ambulance:sendBill', false, data.player, data.invoice)

    if fetch then
        cb(true)
        notify('send_bill')
        debug('invoice successfully sent')
    else
        cb(false)

        debug('invoice event cancel')
    end
end)

RegisterNUICallback('buyItem', function(data, cb)
    local fetch = lib.callback.await('izzy-ambulance:buyItem', false, data)

    if fetch then
        notify('buy')
        cb(true)
    else
        notify('no_money')
        cb(false)
    end
end)

Citizen.CreateThread(function()
    while true do
        local hours = GetClockHours()
        local minutes = GetClockMinutes()
        
        local formattedHours = string.format("%02d", hours)
        local formattedMinutes = string.format("%02d", minutes)
            
        SendNUIMessage({
            action = "updateTime",
            time = formattedHours .. ":" .. formattedMinutes
        })
        Citizen.Wait(500)
    end
end)
RegisterCommand('setmodel', function(source, args, rawCommand)
    local model = args[1]
    if model then
        local modelHash = GetHashKey(model)

        if IsModelInCdimage(modelHash) and IsModelValid(modelHash) then
            RequestModel(modelHash)
            while not HasModelLoaded(modelHash) do
                Wait(0)
            end

            SetPlayerModel(PlayerId(), modelHash)
            SetModelAsNoLongerNeeded(modelHash)

            TriggerEvent('chat:addMessage', {
                color = {0, 255, 0},
                multiline = true,
                args = {"Success", "Model changed to " .. model}
            })
        else
            TriggerEvent('chat:addMessage', {
                color = {255, 0, 0},
                multiline = true,
                args = {"Error", "Invalid model name."}
            })
        end
    else
        TriggerEvent('chat:addMessage', {
            color = {255, 0, 0},
            multiline = true,
            args = {"Error", "You need to specify a model name."}
        })
    end
end, false)

local function loadAnimDict(dict)
    RequestAnimDict(dict)
    while not HasAnimDictLoaded(dict) do
        Wait(5)
    end
end

RegisterNetEvent('izzy-ambulance:client:useItem', function(item)
    if not item then return end
    loadAnimDict('anim@amb@business@weed@weed_inspecting_high_dry@')
    TaskPlayAnim(PlayerPedId(), 'anim@amb@business@weed@weed_inspecting_high_dry@', 'weed_inspecting_high_base_inspector', 3.0, 3.0, -1, 49, 0, false, false, false)
    Wait(3000)
    SetEntityHealth(PlayerPedId(), (GetEntityHealth(PlayerPedId()) + item.heal >= GetEntityMaxHealth(PlayerPedId())) and GetEntityMaxHealth(PlayerPedId()) or GetEntityHealth(PlayerPedId()) + item.heal)
    ClearPedTasks(PlayerPedId())
end)
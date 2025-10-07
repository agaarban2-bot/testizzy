local Framework, frameworkName = getFramework()

function notify(message)
    if frameworkName == "esx" then
        Framework.ShowNotification(getMessage(message))
    else
        Framework.Functions.Notify(getMessage(message))
    end
end

function getMessage(message)
    return Izzy.Locales[Izzy.Language][message] or "Message Not Found: "..message
end

RegisterNetEvent('izzy-ambulance:dispatch')
AddEventHandler('izzy-ambulance:dispatch', function()
    -- exports['ps-dispatch']:InjuriedPerson()
    -- event for who sent signal to doctors
end)

RegisterNetEvent('izzy-ambulance:call')
AddEventHandler('izzy-ambulance:call', function(street, name, reason, coords, target)
    -- event for all doctors when someone dispatch
end)

function playTabletAnimation()
    local player = PlayerPedId()
    local animDict = "amb@code_human_in_bus_passenger_idles@female@tablet@idle_a"
    local animName = "idle_a"
    local propName = "prop_cs_tablet"
    local bone = 28422
    local propPos = vector3( -0.05, 0.0,0.0)
    local propRot = vector3(0.0, -90.0, 0.0)
    local loop = true
    local moving = true

    -- Load animation dictionary
    RequestAnimDict(animDict)
    while not HasAnimDictLoaded(animDict) do
        Citizen.Wait(100)
    end

    -- Play the animation
    TaskPlayAnim(player, animDict, animName, 8.0, -8.0, -1, loop and 49 or 0, 0, false, false, false)

    -- Create prop and attach to player
    tablet = CreateObject(GetHashKey(propName), 0.0, 0.0, 0.0, true, true, true)
    AttachEntityToEntity(tablet, player, GetPedBoneIndex(player, bone), propPos.x, propPos.y, propPos.z, propRot.x, propRot.y, propRot.z, true, true, false, true, 1, true)
end

function stopTabletAnimation()
    local playerPed = PlayerPedId()
    if not stopAnim then
        ClearPedTasks(playerPed)
    end
    DetachEntity(tablet, true, false)
    DeleteObject(tablet)
end


-- CreateThread(function()
--     while true do
--         local sleep = 1000

--         local 
--     end
-- end)

Citizen.CreateThread(function()
    for category,v in pairs(Izzy.VehicleSpawn) do
        for nmbr, value in pairs(v) do
            lib.zones.sphere({
                coords = value,
                radius = 1,
                debug = false,
                onEnter = function()                        
                    lib.showTextUI(getMessage(category..'_spawn'))
                end,
                onExit = function()
                    lib.hideTextUI()
                end,
                inside = function()
                    if IsControlJustPressed(0, 38) then
                        openVehicleMenu(category)
                    end
                end,
            })
        end
    end

    local info = Izzy.ReviveNpc

    RequestModel(info.model)

    while not HasModelLoaded(info.model) do
        Citizen.Wait(1)
    end

    local ped = CreatePed(4, info.model, info.coords.x, info.coords.y, info.coords.z-1, false)
    SetBlockingOfNonTemporaryEvents(ped, true)
    SetPedDiesWhenInjured(ped, false)
    SetPedCanPlayAmbientAnims(ped, true)
    SetPedCanRagdollFromPlayerImpact(ped, false)
    SetEntityInvincible(ped, true)
    FreezeEntityPosition(ped, true)

    SetEntityHeading(ped, info.coords.w)

    lib.zones.sphere({
        coords = info.coords,
        radius = 2,
        debug = false,
        onEnter = function()                        
            lib.showTextUI(getMessage('bed'))
        end,
        onExit = function()
            lib.hideTextUI()
        end,
        inside = function()
            if IsControlJustPressed(0, 38) then
                sendToBed(true)
            end
        end,
    })

    lib.zones.sphere({
        coords = Izzy.BossMenu,
        radius = 3.0,
        debug = false,
        onEnter = function()
            local response = lib.callback.await('izzy-ambulance:server:isHasJob', false)

            if response then
                lib.showTextUI(getMessage('open_boss'))
            end
        end,
        onExit = function()
            lib.hideTextUI()
        end,
        inside = function()
            if IsControlJustPressed(0, 38) then
                openBossMenu()
            end
        end,
    })

    lib.zones.sphere({
        coords = Izzy.Market,
        radius = 3.0,
        debug = false,
        onEnter = function()
            lib.showTextUI(getMessage('open_market'))
        end,
        onExit = function()
            lib.hideTextUI()
        end,
        inside = function()
            if IsControlJustPressed(0, 38) then
                openMarket()
            end
        end,
    })
end)

function openBossMenu()
    if frameworkName == "qb" then
        TriggerEvent('qb-bossmenu:client:OpenMenu')
    else
        TriggerServerEvent('izzy-ambulance:openBossMenu')
    end
end

local lastStash = nil

function createStash(delete)
    if not delete then
        lastStash = lib.zones.sphere({
            coords = GetEntityCoords(PlayerPedId()),
            radius = 2.5,
            debug = false,
            onEnter = function()                        
                lib.showTextUI(getMessage('open_stash'))
            end,
            onExit = function()
                lib.hideTextUI()
            end,
            inside = function()
                if IsControlJustPressed(0, 38) then
                    openStash()
                end
            end,
        })
    else
        if lastStash then
            lastStash:remove()
            lib.hideTextUI()

            lastStash = false
        end
    end
end

function openStash()
    local fetch = lib.callback.await('izzy-ambulance:getIdentifier', false)

    local name = "ambulance"..fetch
    if GetResourceState('ox_inventory') == 'started' then
        if exports.ox_inventory:openInventory('stash', name) == false then
            TriggerServerEvent('izzy-ambulance:createStash', name, "ox")
            exports.ox_inventory:openInventory('stash', name)
        end
    else
        TriggerServerEvent('inventory:server:OpenInventory', 'stash', name, {
            maxweight = 1000000,
            slots = 75,
        })
        TriggerEvent("inventory:client:SetCurrentStash", name)
    end 
end

function leftNotify(msg, thisFrame, beep, duration)
    AddTextEntry('stg', msg)

	if thisFrame then
		DisplayHelpTextThisFrame('stg', false)
	else
		if beep == nil then beep = true end
		BeginTextCommandDisplayHelp('stg')
		EndTextCommandDisplayHelp(0, false, beep, duration or -1)
	end
end

Citizen.CreateThread(function()
    for k,v in pairs(Izzy.Hospitals) do
        local blip = v.blip
        local blipEntity = AddBlipForCoord(v.coords)
        SetBlipSprite(blipEntity, blip.id)
        SetBlipDisplay(blipEntity, 4)
        SetBlipScale(blipEntity, 0.7)
        SetBlipColour(blipEntity, blip.colour)
        SetBlipAsShortRange(blipEntity, true)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString(blip.label)
        EndTextCommandSetBlipName(blipEntity)
    end
end)


function giveKey(vehicle, plate)
    if Izzy.Framework == "qb" then
        TriggerEvent('vehiclekeys:client:SetOwner', plate)
    else
        -- ...
    end
end

function debug(txt)
    if Izzy.Debug then
        print("[Debug] [izzy-ambulance] "..txt)
    end
end

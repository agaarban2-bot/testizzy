local stretcherProp = "prop_ttmodz_stretcher"
local attachValue = false
inSedye = false

local sedyeler = {}

RegisterNetEvent("izzy-ambulance:addSedye", function(netId)
    print("sedye ekliyor", netId)
    local prop = NetToObj(netId)
    sedyeler[netId] = prop
end)

RegisterNetEvent("izzy-ambulance:removeSedye", function(netId)
    sedyeler[netId] = nil
end)

function stretcherSpawn()
    local prop = getClosestStretcher()

    if not prop then
        local playerPed = PlayerPedId()
        local coords = GetEntityCoords(playerPed)
        local forward = GetEntityForwardVector(playerPed)
        local x, y, z = table.unpack(coords + forward * 1.0)

        local propHash = GetHashKey(stretcherProp)

        RequestModel(propHash)
        while not HasModelLoaded(propHash) do
            Wait(1)
        end

        local propObject = CreateObject(propHash, x, y, z, true, true, false)
        PlaceObjectOnGroundProperly(propObject)
        SetEntityHeading(propObject, GetEntityHeading(playerPed))
        FreezeEntityPosition(propObject, true)
        SetModelAsNoLongerNeeded(propHash)

        NetworkRegisterEntityAsNetworked(propObject)
        TriggerServerEvent('izzy-ambulance:addSedye', NetworkGetNetworkIdFromEntity(propObject))

        SetEntityCollision(propObject, false, false)
        FreezeEntityPosition(propObject, true)
     else
        DetachEntity(prop, true, true)
        DeleteObject(prop)

        local netId = NetworkGetNetworkIdFromEntity(prop)
        TriggerServerEvent("izzy-ambulance:removeSedye", netId)

        NetworkRegisterEntityAsNetworked(prop)
        SetNetworkIdCanMigrate(NetworkGetNetworkIdFromEntity(prop), true)
        SetEntityAsMissionEntity(prop, true, true)

        attachValue = false
    end

    SetNuiFocus(false, false)
end

function stretcherPush()
    local prop = getClosestStretcher()
    print("sakso", prop)

    if prop then
        DetachEntity(PlayerPedId(), true, true)
        DetachEntity(prop, true, true)

        if not attachValue then
            SetEntityAsMissionEntity(prop,true, true)
            AttachEntityToEntity(prop, PlayerPedId(), 28422, -0.035, 1.33, -0.04, -0.00, -2.00, 0.0, false, false, true, false, 2, true)
            RequestAnimDict("anim@heists@box_carry@")
            while not HasAnimDictLoaded("anim@heists@box_carry@") do
                Wait(1)
            end
            TaskPlayAnim(PlayerPedId(), "anim@heists@box_carry@", "idle", 8.0, -8.0, -1, 49, 0, false, false, false)

            FreezeEntityPosition(propObject, false)
            
            attachValue = true
        else
            DetachEntity(prop, true, true)
            attachValue = false

            FreezeEntityPosition(propObject, true)

            ClearPedTasks(PlayerPedId())
        end
    end

    SetNuiFocus(false, false)
end

function stretcherAttach()
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    local closestPlayer = -1
    local closestDistance = 5.0

    for _, playerId in ipairs(GetActivePlayers()) do
        if playerId ~= PlayerId() then
            targetPed = GetPlayerPed(playerId)
            local targetCoords = GetEntityCoords(targetPed)
            local distance = #(playerCoords - targetCoords)
            if distance < closestDistance then
                closestDistance = distance
                closestPlayer = GetPlayerServerId(playerId)
            end
        end
    end
    print("adam attach", closestPlayer)
    if closestPlayer ~= -1 then
        local prop = getClosestStretcher()
        print("adam attach prop", prop)
        -- TriggerServerEvent('izzy-ambulance:carry:sync', tonumber(closestPlayer))
        -- Wait(600)
        -- TriggerServerEvent('izzy-ambulance:carry:stop', tonumber(closestPlayer))

        if prop then
            TriggerServerEvent('izzy-ambulance:prop:attachSedye', tonumber(closestPlayer))
        end
    end

    SetNuiFocus(false, false)
end

local imAttach = false

RegisterNetEvent('izzy-ambulance:prop:attachSedye')
AddEventHandler('izzy-ambulance:prop:attachSedye', function()
    local prop = getClosestStretcher()
    
    print("attach", prop)
    if prop then
        if not imAttach then
            inSedye = true
            local coords = GetEntityCoords(prop)
            local heading = GetEntityHeading(prop)


            SetEntityCoords(PlayerPedId(), coords.x, coords.y, coords.z+1)
            SetEntityHeading(PlayerPedId(), heading)
            
            ClearPedTasksImmediately(PlayerPedId())
            AttachEntityToEntity(PlayerPedId(), prop, 0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, false, false, false, true, 2, true)

            RequestAnimDict("missfbi5ig_0")
            while not HasAnimDictLoaded("missfbi5ig_0") do
                Wait(1)
            end
            TaskPlayAnim(PlayerPedId(), "missfbi5ig_0", "lyinginpain_loop_steve", 8.0, -8.0, -1, 1, 0, false, false, false)
            
            imAttach = true
        else
            inSedye = false
            DetachSedye()
        end
    end
end)


function DetachSedye()
    local prop = getClosestStretcher()
    if prop then
        inSedye = false
        ClearPedTasks(PlayerPedId())
        DetachEntity(PlayerPedId(), true, true)
        DetachEntity(prop, true, true) 
        imAttach = false
        local coords = GetEntityCoords(prop)
        Citizen.Wait(200)
        SetEntityCoords(PlayerPedId(), coords.x+1, coords.y, coords.z+1)

        DetachEntity(PlayerPedId(), true, true)
        ClearPedTasks(PlayerPedId())
    end
end

Citizen.CreateThread(function()
    local sleep = 0
    while true do
        if imAttach and not isDead then
            leftNotify(getMessage("detach_sedye"), true, false, 2000)
            
            if IsControlJustPressed(0, 38) then
                DetachSedye()
            end

            sleep = 0
        else
            sleep = 1000
        end
        Citizen.Wait(sleep)
    end
end)

function getClosestStretcher()
    local playerloc = GetEntityCoords(PlayerPedId())

    local p = promise:new()

    local found = false

    for k, v in pairs(sedyeler) do
        local entityCoords = GetEntityCoords(v)
        local distance = #(playerloc - entityCoords)
        if distance <= 3.0 then
            found = v
            break
        end
    end

    p:resolve(found)

    return Citizen.Await(p)
end

function attachPropToVehicle(prop, vehicle)
    local vehicleCoords = GetEntityCoords(vehicle)
    local vehicleHeading = GetEntityHeading(vehicle)
    local offsetX, offsetY, offsetZ = 0.0, -3.0, 0.7

    AttachEntityToEntity(prop, vehicle, 0, offsetX, offsetY, offsetZ, 0.0, 0.0, 260.0, false, false, false, true, 2, true)
end

function stretcherVehicle()
    local playerPed = PlayerPedId()
    local prop = getClosestStretcher()

    SetNuiFocus(false, false)

    if prop then
        if DoesEntityExist(prop) then
            local vehicle = GetClosestVehicle(GetEntityCoords(playerPed), 10.0, 0, 70)
            if DoesEntityExist(vehicle) then
                if not IsEntityAttachedToEntity(prop, vehicle) then
                    DetachEntity(prop, true, true)    
                    ClearPedTasks(PlayerPedId())
                    attachValue = false

                    SetVehicleDoorOpen(vehicle, 2, false, false)
                    SetVehicleDoorOpen(vehicle, 3, false, false)
                    
                    Citizen.Wait(1000)
                    
                    attachPropToVehicle(prop, vehicle)
                    
                    
                    Citizen.Wait(1000)
                    
                    SetVehicleDoorShut(vehicle, 2, true)
                    SetVehicleDoorShut(vehicle, 3, true)
                else
                    SetVehicleDoorOpen(vehicle, 2, false, false)
                    SetVehicleDoorOpen(vehicle, 3, false, false)

                    Citizen.Wait(1000)

                    DetachEntity(prop, true, true)
                    SetEntityCoords(prop, GetEntityCoords(playerPed))
                    Citizen.Wait(100)
                    stretcherPush()

                    Citizen.Wait(1000)

                    SetVehicleDoorShut(vehicle, 2, true)
                    SetVehicleDoorShut(vehicle, 3, true)
                end
            end
        end
    end
end

local clear = true

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(500)
        if attachValue then
            if not IsEntityPlayingAnim(PlayerPedId(), "anim@heists@box_carry@", "idle", 3) then
                TaskPlayAnim(PlayerPedId(), "anim@heists@box_carry@", "idle", 8.0, -8.0, -1, 49, 0, false, false, false)
                clear = false
            end
        else
            if IsEntityPlayingAnim(PlayerPedId(), "anim@heists@box_carry@", "idle", 3) then
                if not clear then
                    ClearPedTasks(PlayerPedId())
                    clear = true
                end
            end
        end
    end
end)

function wheelChair()
    local vehicle = getClosestWheelchair()

    if not vehicle or not DoesEntityExist(vehicle) then
        local playerPed = PlayerPedId()
        local playerCoords = GetEntityCoords(playerPed)

        RequestModel(GetHashKey("iak_wheelchair"))
        while not HasModelLoaded(GetHashKey("iak_wheelchair")) do
            Citizen.Wait(100)
        end

        wheelchair = CreateVehicle(GetHashKey("iak_wheelchair"), playerCoords.x, playerCoords.y, playerCoords.z, GetEntityHeading(playerPed), true, false)
        SetVehicleOnGroundProperly(wheelchair)
        SetModelAsNoLongerNeeded(GetHashKey("iak_wheelchair"))


        local plate = GetVehicleNumberPlateText(wheelchair)
        giveKey(wheelchair, plate)

        isDrivingWheelchair = true
    else
        DeleteVehicle(vehicle)
    end

    SetNuiFocus(false, false)
end

function getClosestWheelchair()
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    return GetClosestVehicle(playerCoords.x, playerCoords.y, playerCoords.z, 5.0, GetHashKey("iak_wheelchair"), 70)
end

local isBagSpawned = false
local bagObject = nil
local bagAttach = false

function medicalBag()
    local playerPed = PlayerPedId()

    if isBagSpawned then
        if DoesEntityExist(bagObject) then
            DeleteEntity(bagObject)
        end
        isBagSpawned = false
        createStash(true)       
    else
        local x, y, z = table.unpack(GetEntityCoords(playerPed))
        RequestModel("prop_ttmodz_bag")

        while not HasModelLoaded("prop_ttmodz_bag") do
            Citizen.Wait(100)
        end

        bagObject = CreateObject(GetHashKey("prop_ttmodz_bag"), x, y, z, true, true, true)
        AttachEntityToEntity(bagObject, playerPed, GetPedBoneIndex(playerPed, 57005), 0.42, 0.0, 0.0, 0.0, 270.0, 80.0, true, true, false, true, 1, true)
        
        isBagSpawned = true
    end

    SetNuiFocus(false, false)
end

function putGround()
    local playerPed = PlayerPedId()
    if isBagSpawned then
        if not bagAttach then
            local dict = "mp_common"
            local name = "givetake1_a"

            loadDict(dict)

            TaskPlayAnim(playerPed, dict, name, 8.0, 1.0, 2000, 50, 0.0, 0, 0, 0)

            Citizen.Wait(500)

            DetachEntity(bagObject)

            local coords = GetEntityCoords(PlayerPedId())

            FreezeEntityPosition(bagObject, true)

            createStash()

            TriggerServerEvent('izzy-ambulance:fixBag', GetEntityCoords(PlayerPedId()))

            bagAttach = true
        else
            local dict = "mp_common"
            local name = "givetake1_a"

            loadDict(dict)

            TaskPlayAnim(playerPed, dict, name, 8.0, 1.0, 2000, 50, 0.0, 0, 0, 0)
            
            AttachEntityToEntity(bagObject, playerPed, GetPedBoneIndex(playerPed, 57005), 0.42, 0.0, 0.0, 0.0, 270.0, 80.0, true, true, false, true, 1, true)
        
            bagAttach = false

            createStash(true)
        end
    end

    SetNuiFocus(false, false)
end

function getClosestBag(coords)
    local playerloc = coords

    local entity = GetClosestObjectOfType(playerloc, 1.0, GetHashKey("prop_ttmodz_bag"), false, false, false)
    local entityCoords = GetEntityCoords(entity)

    if DoesEntityExist(entity) then
        return entity
    end
    return nil
end

RegisterNetEvent('izzy-ambulance:fixBag')
AddEventHandler('izzy-ambulance:fixBag', function(coords)
    local prop = getClosestBag(coords)

    if prop then
        Citizen.Wait(100)
        PlaceObjectOnGroundProperly(prop)
        Citizen.Wait(100)
        PlaceObjectOnGroundProperly(prop)
        Citizen.Wait(100)
        PlaceObjectOnGroundProperly(prop)
        Citizen.Wait(100)
        PlaceObjectOnGroundProperly(prop)
        Citizen.Wait(100)
        PlaceObjectOnGroundProperly(prop)
        Citizen.Wait(100)
        PlaceObjectOnGroundProperly(prop) 
    end
end)
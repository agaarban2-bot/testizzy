takenBones = {}

victimPed = nil
Cam = false
Pos = false
victimPlayer = nil
doctor = nil

local itemsLoaded = false

Parts = {
    ["head"] = {
        name = "head",
        health = 100,
        bleeding = false,
        boneindex = 98,
        taken_from = {}
    },
    ["body"] = {
        name = "body",
        health = 100,
        bleeding = false,
        boneindex = 0,
        taken_from = {}
    },
    ["leftarm"] = {
        name = "leftarm",
        health = 100,
        bleeding = false,
        boneindex = 41,
        taken_from = {}
    },
    ["rightarm"] = {
        name = "rightarm",
        health = 100,
        bleeding = false,
        boneindex = 70,
        taken_from = {}
    },
    ["leftleg"] = {
        name = "leftleg",
        health = 100,
        bleeding = false,
        boneindex = 3,
        taken_from = {}
    },
    ["rightleg"] = {
        name = "rightleg",
        health = 100,
        bleeding = false,
        boneindex = 22,
        taken_from = {}
    },
    ["leftfoot"] = {
        name = "leftfoot",
        health = 100,
        bleeding = false,
        boneindex = 21,  -- Sol ayak
        taken_from = {}
    },
    ["rightfoot"] = {
        name = "rightfoot",
        health = 100,
        bleeding = false,
        boneindex = 20,  -- Sağ ayak
        taken_from = {}
    }
}


local boneNames = {
    [0] = "body",
    [1] = "body",
    [2] = "body",
    [3] = "leftleg",
    [4] = "leftfoot",
    [5] = "leftleg",
    [6] = "leftfoot",
    [7] = "leftfoot",
    [8] = "leftleg",
    [9] = "body",
    [10] = "leftleg",
    [11] = "leftleg",
    [12] = "body",
    [13] = "leftleg",
    [14] = "body",
    [15] = "leftleg",
    [16] = "rightfoot",
    [17] = "rightleg",
    [18] = "rightfoot",
    [19] = "rightfoot",
    [20] = "rightleg",
    [21] = "body",
    [22] = "rightleg",
    [23] = "rightleg",
    [24] = "body",
    [25] = "rightleg",
    [26] = "body",
    [27] = "body",
    [28] = "body",
    [29] = "body",
    [30] = "body",
    [31] = "body",
    [32] = "body",
    [33] = "body",
    [34] = "body",
    [35] = "body",
    [36] = "body",
    [37] = "body",
    [38] = "body",
    [39] = "head",
    [40] = "head",
    [41] = "leftarm",
    [42] = "leftarm",
    [43] = "leftarm",
    [44] = "leftarm",
    [45] = "leftarm",
    [46] = "leftarm",
    [47] = "leftarm",
    [48] = "leftarm",
    [49] = "leftarm",
    [50] = "leftarm",
    [51] = "leftarm",
    [52] = "leftarm",
    [53] = "leftarm",
    [54] = "leftarm",
    [55] = "leftarm",
    [56] = "leftarm",
    [57] = "leftarm",
    [58] = "leftarm",
    [59] = "leftarm",
    [60] = "leftarm",
    [61] = "leftarm",
    [62] = "leftarm",
    [63] = "leftarm",
    [64] = "leftarm",
    [65] = "leftarm",
    [66] = "leftarm",
    [67] = "leftarm",
    [68] = "head",
    [69] = "rightarm",
    [70] = "rightarm",
    [71] = "rightarm",
    [72] = "rightarm",
    [73] = "rightarm",
    [74] = "rightarm",
    [75] = "rightarm",
    [76] = "rightarm",
    [77] = "rightarm",
    [78] = "rightarm",
    [79] = "rightarm",
    [80] = "rightarm",
    [81] = "rightarm",
    [82] = "rightarm",
    [83] = "rightarm",
    [84] = "rightarm",
    [85] = "rightarm",
    [86] = "rightarm",
    [87] = "rightarm",
    [88] = "rightarm",
    [89] = "rightarm",
    [90] = "rightarm",
    [91] = "rightarm",
    [92] = "rightarm",
    [93] = "rightarm",
    [94] = "rightarm",
    [95] = "rightarm",
    [96] = "rightarm",
    [97] = "head",
    [98] = "head",
    [99] = "head",
    [100] = "head",
    [101] = "head",
    [102] = "head",
    [103] = "head",
    [104] = "head",
    [105] = "head",
    [106] = "head",
    [107] = "head",
    [108] = "head",
    [109] = "head",
    [110] = "head",
    [111] = "head",
    [112] = "head",
    [114] = "head",
    [115] = "head",
    [116] = "head",
    [117] = "head",
    [118] = "head",
    [119] = "head",
    [120] = "head",
    [121] = "head",
    [122] = "head",
    [123] = "head",
    [124] = "head",
    [125] = "body",
    [126] = "body",
    [127] = "body",
}

AddEventHandler("gameEventTriggered", function(event, data)
    if event == "CEventNetworkEntityDamage" then
        local victim = data[1]

        if PlayerPedId() == victim then
            local attacker = data[2]
            local weaponHash = data[3]
            local isFatal = data[4]
            local isMelee = data[10]
            
            local _, boneIndex = GetPedLastDamageBone(victim)
            local boneName = boneNames[GetPedBoneIndex(victim, boneIndex)] or "Unknown Bone"

            local damage1 = 0

            if isMelee then
                local damage = math.random(5, 70)
                damage1 = math.random(1, damage)
            elseif Weapons[GetSelectedPedWeapon(attacker)] then
                if Weapons[GetSelectedPedWeapon(attacker)].name == "weapon_unarmed" then
                    local damage = math.random(5, 40)
                    damage1 = math.random(1, damage)
                else
                    local damage = math.random(10, 80)
                    damage1 = math.random(5, damage)
                end
            else
                damage1 = math.random(0, 20)
            end

            if not Parts[boneName] then return end
            Parts[boneName].health = Parts[boneName].health - damage1
            if Parts[boneName].health <= 0 then
                Parts[boneName].health = 0
            end

            -- if attacker == -1 then
            --     if not IsAlredyTaken(Parts[boneName].name, "fall_damage") then
            --         table.insert(Parts[boneName].taken_from, {label = "Fall Damage", weapontype = "fall_damage"})
            --     end
            -- else
            --     if not IsAlredyTaken(Parts[boneName].name, Weapons[GetSelectedPedWeapon(attacker)]?.weapontype or "unknown") then
            --         table.insert(Parts[boneName].taken_from, {label = Weapons[GetSelectedPedWeapon(attacker)]?.label or "Unknown Weapon", weapontype = Weapons[GetSelectedPedWeapon(attacker)]?.weapontype or "unknown"})
            --     end
            -- end

            if GetEntityHealth(victim) <= 0 then
                -- for boneName, boneData in pairs(Parts) do
                --     if Parts[boneName].health > 50 then
                --         Parts[boneName].health = math.random(10, 50)
                --     end
                    
                --     Parts[boneName].bleeding = false
                -- end

                if isDead then return end

                -- isDead = true

                -- SendNUIMessage({
                --     action = "dead",
                --     bones = Parts
                -- })
            end

            ClearPedLastDamageBone(victim)
        end
    end
end)

CreateThread(function()
    while true do
        Wait(8000)

        if Parts["leftleg"].health < Izzy.Stumble or Parts["rightleg"].health < Izzy.Stumble then
            if IsPedWalking(PlayerPedId()) or IsPedRunning(PlayerPedId()) or IsPedSprinting(PlayerPedId()) then
                SetPedToRagdoll(PlayerPedId(), math.random(0,500), math.random(0,1500), 2, 0, 0, 0)
            end
        end

        if Parts["body"].health <= 5 or Parts["head"].health <= 5 then
            if frameworkName == "qb" then
                if not isDead then
                    isDead = true
                    SetEntityHealth(PlayerPedId(), 0)
                end
            end
        end

        for boneName, boneData in pairs(Parts) do
            if boneData.bleeding then
                boneData.health = boneData.health - 1
                SetEntityHealth(PlayerPedId(), GetEntityHealth(PlayerPedId()) - 3)

                if Parts[boneName].health <= 0 then
                    Parts[boneName].health = 0
                end
            end
        end
    end
end)

RegisterNetEvent("izzy-ambulance:healDoctor", function(data)
    if not Parts[data.part] then return end

    Parts[data.part].health = Parts[data.part].health + data.item.health

    if Parts[data.part].health > 100 then
        Parts[data.part].health = 100
    end

    if data.item.stopBleed then
        Parts[data.part].bleeding = false
    end

    for k,v in pairs(Parts[data.part].taken_from) do
        Parts[data.part].taken_from[k] = nil
    end

    if CheckIsFullHealth(Parts) then
        TriggerEvent("hospital:client:Revive")
        TriggerEvent("esx_ambulancejob:revive")
    end

    local currentHealth = GetEntityHealth(PlayerPedId())
    local newHealth = currentHealth + data.item.health
    SetEntityHealth(PlayerPedId(), newHealth)
end)

RegisterNetEvent("izzy-ambulance:heal", function(boneName)
    if not Parts[boneName] then return end

    Parts[boneName].health = 100
    Parts[boneName].bleeding = false

    for k,v in pairs(Parts[boneName].taken_from) do
        Parts[boneName].taken_from[k] = nil
    end
    
    Config.Notify(string.format(Translations[Config.Locale]["STUMBLE"], boneName), "success", 5000)
end)

RegisterNetEvent("izzy-ambulance:revive", function()
    for boneName, boneData in pairs(Parts) do
        Parts[boneName].health = 100
        Parts[boneName].bleeding = false

        for k,v in pairs(Parts[boneName].taken_from) do
            Parts[boneName].taken_from[k] = nil
        end
    end

    SendNUIMessage({ action = "close" })
    
    isDead = false
end)

RegisterNetEvent("hospital:client:Revive", function()
    for boneName, boneData in pairs(Parts) do
        Parts[boneName].health = 100
        Parts[boneName].bleeding = false

        for k,v in pairs(Parts[boneName].taken_from) do
            Parts[boneName].taken_from[k] = nil
        end
    end

    SendNUIMessage({ action = "close" })

    isDead = false
end)

RegisterNetEvent("esx_ambulancejob:revive", function()
    for boneName, boneData in pairs(Parts) do
        Parts[boneName].health = 100
        Parts[boneName].bleeding = false
        
        for k,v in pairs(Parts[boneName].taken_from) do
            Parts[boneName].taken_from[k] = nil
        end
    end

    SendNUIMessage({ action = "close" })

    isDead = false
end)

function updateBones()
    for k,v in pairs(Parts) do
        SendNUIMessage({
            action = "updateBone",
            id = k,
            value = v.health
        })
    end
end

local isDeadCamera = false
local cam = nil

RegisterNUICallback('camera', function(data)
    if not isDeadCamera then
        isDeadCamera = true
    else
        isDeadCamera = false
    end

    updateCamera()
end)

function updateCamera()
    if isDeadCamera then
        local pedCoords = GetOffsetFromEntityInWorldCoords(victimPed, 0.0, 7.0, 0.3)
        PointCamAtEntity(cam, victimPed, 0.0, 0.0, 0.3, true)
        SetCamCoord(cam, pedCoords.x, pedCoords.y, pedCoords.z)
        RenderScriptCams(true, true, 1000, true, true)
        SetCamActive(cam, true)
        SetCamFov(cam, 15.0)
    else
        local pedCoords = GetOffsetFromEntityInWorldCoords(victimPed, 0.0, 2.0, 9.0)
        PointCamAtEntity(cam, victimPed, 0.0, 0.0, 0.0, true)
        SetCamCoord(cam, pedCoords.x, pedCoords.y, pedCoords.z)
        RenderScriptCams(true, true, 1000, true, true)
        SetCamActive(cam, true)
        SetCamFov(cam, 10.0)
    end
end

function medicerMenu()
    victimPed, victimId = getNearbyPlayer()
    if victimId then
        victimDead = false
        local pedCoords = GetOffsetFromEntityInWorldCoords(victimPed, 0.0, 2.0, 9.0)
        cam = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
        updateCamera()

        -- get victimPed health
        local health = GetEntityHealth(victimPed)
        local maxHealth = GetEntityMaxHealth(victimPed)
        if health < 1 then
            health = 1
            victimDead = true
        end

        if victimDead then
            local _items = {}
            
            for k,v in pairs(Izzy.Items) do
                if v.revive == true then
                    table.insert(_items, {
                        id = k,
                        value = v
                    })
                end
            end

            SendNUIMessage({
                action = "addItems",
                value = _items
            })
        else
            local _items = {}

            for k,v in pairs(Izzy.Items) do
                table.insert(_items, {
                    id = k,
                    value = v
                })
            end

            SendNUIMessage({
                action = "addItems",
                value = _items
            })
        end

        TriggerServerEvent('izzy-ambulance:askBones', victimId)

        SendNUIMessage({
            action = "medicerMenu",
        })
    else
        SetNuiFocus(false, false)
    end
end

CreateThread(function()
    local sleep = 1000

    while true do
        Wait(sleep)

        -- if next(takenBones) then
            for bone, boneData in pairs(Parts) do
                local boneCoords = GetWorldPositionOfEntityBone(victimPed, boneData.boneindex)
                local onscreen, bonex, boney = GetScreenCoordFromWorldCoord(boneCoords.x, boneCoords.y, boneCoords.z)
                local screenResx, screenResy = GetScreenResolution()

                SendNUIMessage({
                    action = "update",
                    bone = bone,
                    health = boneData.health,
                    bleeding = boneData.bleeding,
                    x = bonex * 100,
                    y = boney * 100,
                    onscreen = onscreen
                })

                if onscreen then
                    sleep = 30
                else
                    sleep = 100
                end
            end
        -- else
        --     sleep = 1000
        end
    -- end
end)

function getNearbyPlayer()
    local players = GetActivePlayers()
    local nearbyPlayers = {}
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)

    for _, playerId in ipairs(players) do
        local targetPed = GetPlayerPed(playerId)
        if targetPed ~= playerPed then
            local targetCoords = GetEntityCoords(targetPed)
            local distance = #(playerCoords - targetCoords)
            if distance <= 2 then
                return targetPed, GetPlayerServerId(playerId)
            end
        end
    end
end

RegisterNetEvent('izzy-ambulance:useItem')
AddEventHandler('izzy-ambulance:useItem', function(info, doctor, part, item)
    if isDead then
        if info.revive then
            TriggerServerEvent('izzy-ambulance:removeItem', doctor, item, 1)
            for k,v in pairs(Parts) do
                Parts[k].health = Parts[k].health+info.heal

                if Parts[k].health > 100 then
                    Parts[k].health = 100
                end
            end

            TriggerServerEvent('izzy-ambulance:revive', doctor)
            notify('revived')
        end
    else
        TriggerServerEvent('izzy-ambulance:removeItem', doctor, item, 1)
        if info.revive and info.effectAll then
            for k,v in pairs(Parts) do
                Parts[k].health = Parts[k].health+info.heal
                
                if Parts[k].health > 100 then
                    Parts[k].health = 100
                end
            end
        else
            Parts[part].health = Parts[part].health+info.heal
            
            if Parts[part].health > 100 then
                Parts[part].health = 100
            end
        end
        
        local myHealth = GetEntityHealth(PlayerPedId())
        TriggerServerEvent('izzy-ambulance:heal', doctor)
        notify('heal')

        Citizen.Wait(4000)
        SetEntityHealth(PlayerPedId(), myHealth+info.heal)
    end
end)

RegisterNetEvent('izzy-ambulance:revive')
AddEventHandler('izzy-ambulance:revive', function(parts)
    local playerheading = GetEntityHeading(PlayerPedId())
    local playerlocation = GetEntityForwardVector(PlayerPedId())
    local playerCoords = GetEntityCoords(PlayerPedId())		
-- --burasi amk

    print("annen eskortttt")


    TriggerServerEvent('izzy-ambulance:animation', victimId, playerheading, playerCoords, playerlocation)
end)

RegisterNetEvent('izzy-ambulance:heal')
AddEventHandler('izzy-ambulance:heal', function(parts)
    liftPlayer()
end)

RegisterNetEvent('izzy-ambulance:sendBones')
AddEventHandler('izzy-ambulance:sendBones', function(parts, isDead)
    local bpm = 55
    local status = "NORMAL"

    if isDead then
        bpm = 0
        status = "INJURED"
    end
    
    for k,v in pairs(parts) do
        SendNUIMessage({
            action = "updateOtherBones",
            id = k,
            value = v.health,
            bpm = bpm,
            status = status,
            isDead = isDead
        })
    end

    debug('bones successfully loaded')
end)

RegisterNetEvent('izzy-ambulance:askBones')
AddEventHandler('izzy-ambulance:askBones', function(doctor)
    TriggerServerEvent('izzy-ambulance:sendBones', doctor, Parts, isDead)
end)

RegisterNUICallback('useItem', function(data, cb)
    print(data.item)
    local fetch = lib.callback.await('izzy-ambulance:checkItem', false, data.item)

    if fetch then
        if Izzy.Items[data.item] then
            local info = Izzy.Items[data.item]

            TriggerServerEvent('izzy-ambulance:useItem', info, victimId, data.part, data.item)
            debug('succesfully healed.')
            cb(true)
        else
            notify('no_item')
            debug('no item found')
            cb(false)
        end
    else
        notify('no_item')
        debug('no item found')
        cb(false)
    end
end)

function applyBandage(target)
    local playerPed = PlayerPedId()

    RequestAnimDict("amb@medic@standing@tendtodead@idle_a")

    while not HasAnimDictLoaded("amb@medic@standing@tendtodead@idle_a") do
        Citizen.Wait(0)
    end

    TaskPlayAnim(playerPed, "amb@medic@standing@tendtodead@idle_a", "idle_a", 8.0, -8, -1, 49, 0, false, false, false)
    Citizen.Wait(5000)

    ClearPedTasks(playerPed)
end

function liftPlayer()
    local playerPed = PlayerPedId()
    local targetPed = victimPed

    if DoesEntityExist(targetPed) then
        RequestAnimDict("amb@medic@standing@tendtodead@enter")
        RequestAnimDict("amb@medic@standing@tendtodead@idle_a")
        RequestAnimDict("amb@medic@standing@tendtodead@exit")

        while not HasAnimDictLoaded("amb@medic@standing@tendtodead@enter") or
              not HasAnimDictLoaded("amb@medic@standing@tendtodead@idle_a") or
              not HasAnimDictLoaded("amb@medic@standing@tendtodead@exit") do
            Citizen.Wait(0)
        end

        TaskPlayAnim(playerPed, "amb@medic@standing@tendtodead@enter", "enter", 8.0, -8, 1600, 0, 0, false, false, false)
        Citizen.Wait(1600)

        TaskPlayAnim(playerPed, "amb@medic@standing@tendtodead@idle_a", "idle_a", 8.0, -8, 4000, 0, 0, false, false, false)
        Citizen.Wait(4000)

        TaskPlayAnim(playerPed, "amb@medic@standing@tendtodead@exit", "exit", 8.0, -8, 1600, 0, 0, false, false, false)
        Citizen.Wait(1600)

        ClearPedTasks(playerPed)

        TriggerServerEvent('izzy-ambulance:askBones', victimId)
    end
end
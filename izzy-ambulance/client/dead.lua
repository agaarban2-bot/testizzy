local Framework, frameworkName = getFramework()
local firstSpawn = true
local loadName = false

timer, isDead, isSearched, medic = false, false, false, 0

RegisterNetEvent("esx:playerLoaded")
AddEventHandler(
    "esx:playerLoaded",
    function(xPlayer)
        Framework.PlayerLoaded = true
    end
)

RegisterNetEvent("esx:onPlayerLogout")
AddEventHandler(
    "esx:onPlayerLogout",
    function()
        Framework.PlayerLoaded = false
        firstSpawn = true
    end
)

AddEventHandler(
    "esx:onPlayerSpawn",
    function()
        ClearTimecycleModifier()
        SetPedMotionBlur(PlayerPedId(), false)
        ClearExtraTimecycleModifier()
        EndDeathCam()
        if firstSpawn then
            firstSpawn = false

            while not Framework.PlayerLoaded do
                Wait(1000)
            end

            Framework.TriggerServerCallback(
                "esx_ambulancejob:getDeathStatus",
                function(shouldDie)
                    if shouldDie then
                        Wait(1000)
                        SetEntityHealth(PlayerPedId(), 0)
                    end
                end
            )
        end
    end
)

RegisterNetEvent("esx_ambulancejob:clsearch")
AddEventHandler(
    "esx_ambulancejob:clsearch",
    function(medicId)
        local playerPed = PlayerPedId()

        if isDead then
            local coords = GetEntityCoords(playerPed)
            local playersInArea = Framework.Game.GetPlayersInArea(coords, 50.0)

            for i = 1, #playersInArea, 1 do
                local player = playersInArea[i]
                if player == GetPlayerFromServerId(medicId) then
                    medic = tonumber(medicId)
                    isSearched = true
                    break
                end
            end
        end
    end
)

function OnPlayerDeath()
	if isDead then return end

    isDead = true
    if frameworkName == "esx" then
        Framework.CloseContext()
    end

    ClearTimecycleModifier()
    SetTimecycleModifier("REDMIST_blend")
    SetTimecycleModifierStrength(0.7)
    SetExtraTimecycleModifier("fp_vig_red")
    SetExtraTimecycleModifierStrength(1.0)
    SetPedMotionBlur(PlayerPedId(), true)
    TriggerServerEvent("esx_ambulancejob:setDeathStatus", true)
    TriggerServerEvent("hospital:server:SetDeathStatus", true)
    StartDeathTimer()
    StartDeathCam()

    updateName()
    updateBones()

    local ped = PlayerPedId()

    local coords = GetEntityCoords(ped)
    local heading = GetEntityHeading(ped)

    SetEntityCoordsNoOffset(ped, coords.x, coords.y, coords.z, false, false, false)
    NetworkResurrectLocalPlayer(coords.x, coords.y, coords.z, heading, true, false)
    SetPlayerInvincible(ped, false)
    ClearPedBloodDamage(ped)

    -- TriggerServerEvent("esx:onPlayerSpawn")
    -- TriggerEvent("esx:onPlayerSpawn")
    -- TriggerEvent("playerSpawned")

    SetPlayerInvincible(ped, false)
    ClearPedBloodDamage(ped)

    local player = PlayerPedId()

    SetEntityHealth(player, GetEntityMaxHealth(player))

    SetEntityInvincible(player, true)

    SendNUIMessage(
        {
            action = "dead",
            value = true
        }
    )

    isDead = true
end

function updateName()
    if not loadName then
        local fetch = lib.callback.await("izzy-ambulance:getName", false)

        SendNUIMessage(
            {
                action = "updateName",
                name = fetch
            }
        )

        loadName = true
    end
end

RegisterNetEvent("esx_ambulancejob:useItem")
AddEventHandler(
    "esx_ambulancejob:useItem",
    function(itemName)
        Framework.CloseContext()

        print(itemName)
        if itemName == "medikit" then
            local lib, anim = "anim@heists@narcotics@funding@gang_idle", "gang_chatting_idle01" -- TODO better animations
            local playerPed = PlayerPedId()

            Framework.Streaming.RequestAnimDict(
                lib,
                function()
                    TaskPlayAnim(playerPed, lib, anim, 8.0, -8.0, -1, 0, 0, false, false, false)
                    RemoveAnimDict(lib)

                    Wait(500)
                    while IsEntityPlayingAnim(playerPed, lib, anim, 3) do
                        Wait(0)
                        DisableAllControlActions(0)
                    end

                    TriggerEvent("esx_ambulancejob:heal", "big", true)
                    Framework.ShowNotification("used_medikit")
                end
            )
        elseif itemName == "bandage" then
            local lib, anim = "anim@heists@narcotics@funding@gang_idle", "gang_chatting_idle01" -- TODO better animations
            local playerPed = PlayerPedId()

            Framework.Streaming.RequestAnimDict(
                lib,
                function()
                    TaskPlayAnim(playerPed, lib, anim, 8.0, -8.0, -1, 0, 0, false, false, false)
                    RemoveAnimDict(lib)

                    Wait(500)
                    while IsEntityPlayingAnim(playerPed, lib, anim, 3) do
                        Wait(0)
                        DisableAllControlActions(0)
                    end

                    TriggerEvent("esx_ambulancejob:heal", "small", true)
                    Framework.ShowNotification("used_bandage")
                end
            )
        end
    end
)

local sendCall = false
local canSpawn = false

Citizen.CreateThread(
    function()
        while true do
            if isDead then
                if IsControlJustPressed(0, 22) then
                    if not sendCall then
                        sendCall = true

                        local playerPed = PlayerPedId()
                        local coords = GetEntityCoords(playerPed)
                        local streetHash, crossingHash = GetStreetNameAtCoord(coords.x, coords.y, coords.z)
                        local streetName = GetStreetNameFromHashKey(streetHash)

                        local fetch =
                            lib.callback.await("izzy-ambulance:call", false, {}, streetName, coords, true, getTime())

                        if fetch then
                            notify("call_success")
                            debug("call successfully sent.")

                            SendNUIMessage(
                                {
                                    action = "hide",
                                    value = true
                                }
                            )
                        else
                            debug("call event canceled")
                        end
                    end

                    if IsControlJustPressed(0, 22) then
                        if canSpawn then
                            sendToBed()
                            canSpawn = false
                        end
                    end
                end
            end
            Citizen.Wait(1)
        end
    end
)

function SendDistressSignal()
    local playerPed = PlayerPedId()
    local coords = GetEntityCoords(playerPed)

    Framework.ShowNotification("distress_sent")
    TriggerServerEvent("esx_ambulancejob:onPlayerDistress")
end

function DrawGenericTextThisFrame()
    SetTextFont(4)
    SetTextScale(0.0, 0.5)
    SetTextColour(255, 255, 255, 255)
    SetTextDropshadow(0, 0, 0, 0, 255)
    SetTextDropShadow()
    SetTextOutline()
    SetTextCentre(true)
end

function secondsToClock(seconds)
    local seconds, hours, mins, secs = tonumber(seconds), 0, 0, 0

    if seconds <= 0 then
        return 0, 0
    else
        local hours = string.format("%02.f", math.floor(seconds / 3600))
        local mins = string.format("%02.f", math.floor(seconds / 60 - (hours * 60)))
        local secs = string.format("%02.f", math.floor(seconds - hours * 3600 - mins * 60))

        return mins, secs
    end
end

function mathRaund(value, numDecimalPlaces)
    if numDecimalPlaces then
        local power = 10 ^ numDecimalPlaces
        return math.floor((value * power) + 0.5) / (power)
    else
        return math.floor(value + 0.5)
    end
end

function StartDeathTimer()
    local canPayFine = false

    local earlySpawnTimer = mathRaund(Izzy.EarlyRespawnTimer / 1000)
    local bleedoutTimer = mathRaund(Izzy.BleedoutTimer / 1000)
    CreateThread(function()
        while earlySpawnTimer > 0 and isDead do
            Wait(1000)

            if earlySpawnTimer > 0 then
                earlySpawnTimer = earlySpawnTimer - 1
            end

            SendNUIMessage(
                {
                    action = "timer",
                    time = earlySpawnTimer
                }
            )
        end

        SendNUIMessage(
            {
                action = "hide",
                value = true
            }
        )

        SendNUIMessage(
            {
                action = "last",
                value = false
            }
        )

        sendCall = true
        canSpawn = true

        while bleedoutTimer > 0 and isDead do
            Wait(1000)

            if bleedoutTimer > 0 then
                bleedoutTimer = bleedoutTimer - 1
            end

            SendNUIMessage(
                {
                    action = "timer",
                    time = bleedoutTimer
                }
            )
        end
    end)
end

function GetClosestRespawnPoint()
    local PlyCoords = GetEntityCoords(PlayerPedId())
    local ClosestDist, ClosestHospital, ClosestCoord = 10000, {}, nil

    for k, v in pairs(Izzy.RespawnPoints) do
        local Distance = #(PlyCoords - vector3(v.coords.x, v.coords.y, v.coords.z))
        if Distance <= ClosestDist then
            ClosestDist = Distance
            ClosestHospital = v
            ClosestCoord = vector3(v.coords.x, v.coords.y, v.coords.z)
        end
    end

    return ClosestCoord, ClosestHospital
end

function RespawnPed(ped, coords, heading)
    SetEntityCoordsNoOffset(ped, coords.x, coords.y, coords.z, false, false, false)
    NetworkResurrectLocalPlayer(coords.x, coords.y, coords.z, heading, true, false)
    SetPlayerInvincible(ped, false)
    ClearPedBloodDamage(ped)

    TriggerServerEvent("esx:onPlayerSpawn")
    TriggerEvent("esx:onPlayerSpawn")
    TriggerEvent("playerSpawned")
end

RegisterNetEvent("esx_phone:loaded")
AddEventHandler(
    "esx_phone:loaded",
    function(phoneNumber, contacts)
        local specialContact = {
            name = "Ambulance",
            number = "ambulance",
            base64Icon = "data:image/png;base64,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"
        }

        TriggerEvent(
            "esx_phone:addSpecialContact",
            specialContact.name,
            specialContact.number,
            specialContact.base64Icon
        )
    end
)

AddEventHandler(
    "esx:onPlayerDeath",
    function(data)
        OnPlayerDeath()
    end
)

function GameEventTriggered(eventName, data)
    if eventName == "CEventNetworkEntityDamage" then
        victim = tonumber(data[1])
        attacker = tonumber(data[2])
        victimDied = tonumber(data[4]) == 1 and true or false
        weaponHash = tonumber(data[5])
        isMeleeDamage = tonumber(data[10]) ~= 0 and true or false
        vehicleDamageTypeFlag = tonumber(data[11])
        local FoundLastDamagedBone, LastDamagedBone = GetPedLastDamageBone(victim)
        local bonehash = -1
        if FoundLastDamagedBone then
            bonehash = tonumber(LastDamagedBone)
        end

        local PPed = PlayerPedId()
        local distance = IsEntityAPed(attacker) and #(GetEntityCoords(attacker) - GetEntityCoords(victim)) or -1
        if victim == PPed then
            local isplayer = IsPedAPlayer(attacker)

            local attackerid =
                isplayer and GetPlayerServerId(NetworkGetPlayerIndexFromPed(attacker)) or
                tostring(attacker == -1 and " " or attacker)

            local victimName = GetPlayerName(PlayerId())
            lastAttacker = attackerid
            attackerWeapon = GetSelectedPedWeapon(attacker)
        end

        if GetEntityHealth(victim) <= 0 and vicmtim == PlayerPedId() then
            repeat
                Wait(100)
            until not IsPedRagdoll(victim)
            OnPlayerDeath()
        end
    end
end

AddEventHandler(
    "gameEventTriggered",
    function(name, args)
        GameEventTriggered(name, args)
    end
)

RegisterNetEvent("hospital:client:Revive")
AddEventHandler(
    "hospital:client:Revive",
    function()
        TriggerEvent("esx_ambulancejob:revive")
        TriggerServerEvent("hospital:server:SetDeathStatus", false)
    end
)



RegisterNetEvent("esx_ambulancejob:revive")
AddEventHandler(
    "esx_ambulancejob:revive",
    function()
        local playerPed = PlayerPedId()
        local coords = GetEntityCoords(playerPed)
        TriggerServerEvent("esx_ambulancejob:setDeathStatus", false)
        TriggerServerEvent("hospital:server:SetDeathStatus", false)


        DoScreenFadeOut(800)

        while not IsScreenFadedOut() do
            Wait(50)
        end

        local formattedCoords = {x = mathRaund(coords.x, 1), y = mathRaund(coords.y, 1), z = mathRaund(coords.z, 1)}

        RespawnPed(playerPed, formattedCoords, 0.0)
        ClearTimecycleModifier()
        SetPedMotionBlur(playerPed, false)
        ClearExtraTimecycleModifier()
        EndDeathCam()
        DoScreenFadeIn(800)

        SetEntityInvincible(player, false)

        SendNUIMessage(
            {
                action = "dead",
                value = false
            }
        )

        SendNUIMessage(
            {
                action = "hide",
                value = false
            }
        )

        SendNUIMessage(
            {
                action = "last",
                value = true
            }
        )

        canSpawn = false
        sendCall = false
        TriggerServerEvent("izzy-ambulance:resetStats")
    end
)

local cam = nil
local angleY = 0.0

local angleZ = 0.0
SetEntityInvincible(PlayerPedId(), false)

-------------------------------------------------------

-----------------DEATH CAMERA FUNCTIONS ---------------

--------------------------------------------------------

-- initialize camera

function StartDeathCam()
    ClearFocus()
    local playerPed = PlayerPedId()
    cam = CreateCamWithParams("DEFAULT_SCRIPTED_CAMERA", GetEntityCoords(playerPed), 0, 0, 0, GetGameplayCamFov())
    SetCamActive(cam, true)
    RenderScriptCams(true, true, 1000, true, false)
end

-- destroy camera

function EndDeathCam()
    ClearFocus()
    RenderScriptCams(false, false, 0, true, false)
    DestroyCam(cam, false)
    cam = nil
	timer = false
end
-- process camera controls
function ProcessCamControls()
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    -- disable 1st person as the 1st person camera can cause some glitches
    DisableFirstPersonCamThisFrame()
    -- calculate new position
    local newPos = ProcessNewPosition()
    SetFocusArea(newPos.x, newPos.y, newPos.z, 0.0, 0.0, 0.0)
    -- set coords of cam
    SetCamCoord(cam, newPos.x, newPos.y, newPos.z)
    -- set rotation
    PointCamAtCoord(cam, playerCoords.x, playerCoords.y, playerCoords.z + 0.5)
end

function ProcessNewPosition()
    local mouseX = 0.0
    local mouseY = 0.0
    -- keyboard
    if (IsInputDisabled(0)) then
        -- controller
        -- rotation
        mouseX = GetDisabledControlNormal(1, 1) * 8.0

        mouseY = GetDisabledControlNormal(1, 2) * 8.0
    else
        mouseX = GetDisabledControlNormal(1, 1) * 1.5

        mouseY = GetDisabledControlNormal(1, 2) * 1.5
    end

    angleZ = angleZ - mouseX -- around Z axis (left / right)

    angleY = angleY + mouseY -- up / down
    -- limit up / down angle to 90°

    if (angleY > 89.0) then
        angleY = 89.0
    elseif (angleY < -89.0) then
        angleY = -89.0
    end
    local pCoords = GetEntityCoords(PlayerPedId())
    local behindCam = {
        x = pCoords.x + ((Cos(angleZ) * Cos(angleY)) + (Cos(angleY) * Cos(angleZ))) / 2 * (5.5 + 0.5),
        y = pCoords.y + ((Sin(angleZ) * Cos(angleY)) + (Cos(angleY) * Sin(angleZ))) / 2 * (5.5 + 0.5),
        z = pCoords.z + (Sin(angleY)) * (5.5 + 0.5)
    }
    local rayHandle =
        StartShapeTestRay(
        pCoords.x,
        pCoords.y,
        pCoords.z + 0.5,
        behindCam.x,
        behindCam.y,
        behindCam.z,
        -1,
        PlayerPedId(),
        0
    )

    local a, hitBool, hitCoords, surfaceNormal, entityHit = GetShapeTestResult(rayHandle)

    local maxRadius = 1.9
    if (hitBool and Vdist(pCoords.x, pCoords.y, pCoords.z + 0.5, hitCoords) < 5.5 + 0.5) then
        maxRadius = Vdist(pCoords.x, pCoords.y, pCoords.z + 0.5, hitCoords)
    end

    local offset = {
        x = ((Cos(angleZ) * Cos(angleY)) + (Cos(angleY) * Cos(angleZ))) / 2 * maxRadius,
        y = ((Sin(angleZ) * Cos(angleY)) + (Cos(angleY) * Sin(angleZ))) / 2 * maxRadius,
        z = (Sin(angleY)) * maxRadius
    }

    local pos = {x = pCoords.x + offset.x, y = pCoords.y + offset.y, z = pCoords.z + offset.z}

    return pos
end

function loadDict(dict)
    while not HasAnimDictLoaded(dict) do
        Citizen.Wait(10)
        RequestAnimDict(dict)
    end
end

stopAnim = false

Citizen.CreateThread(
    function()
        while true do
            Citizen.Wait(0)
            if isDead and not stopAnim and not inSedye then
                local playerPed = PlayerPedId()
                if not IsEntityPlayingAnim(playerPed, "combat@damage@writheidle_a", "writhe_idle_a", 3) then
                    loadDict("combat@damage@writheidle_a")
                    TaskPlayAnim(
                        playerPed,
                        "combat@damage@writheidle_a",
                        "writhe_idle_a",
                        8.0,
                        8.0,
                        -1,
                        1,
                        0,
                        false,
                        false,
                        false
                    )
                end
            end

            if stopAnim then
                DisableAllControlActions(0)
            end
        end
    end
)

RegisterNetEvent("izzy-ambulance:animation:victim")
AddEventHandler(
    "izzy-ambulance:animation:victim",
    function(playerheading, playercoords, playerlocation)
        stopAnim = true

        playerPed = GetPlayerPed(-1)

        local x, y, z = table.unpack(playercoords + playerlocation * 1.0)

        SetEntityCoords(GetPlayerPed(-1), x, y, z - 0.50)
        SetEntityHeading(GetPlayerPed(-1), playerheading - 270.0)

        ClearPedTasksImmediately(playerPed)

        Citizen.Wait(200)

        loadDict("mini@cpr@char_b@cpr_str")
        loadDict("mini@cpr@char_b@cpr_def")

        TaskPlayAnim(playerPed, "mini@cpr@char_b@cpr_def", "cpr_intro", 8.0, 8.0, -1, 0, 0, false, false, false)
        Citizen.Wait(15800 - 900)

        for i = 1, 15, 1 do
            Citizen.Wait(900)
            TaskPlayAnim(playerPed, "mini@cpr@char_b@cpr_str", "cpr_pumpchest", 8.0, 8.0, -1, 0, 0, false, false, false)
        end

        TaskPlayAnim(playerPed, "mini@cpr@char_b@cpr_str", "cpr_success", 8.0, 8.0, 30590, 0, 0, false, false, false)
        Citizen.Wait(30590)

        TriggerEvent("esx_ambulancejob:revive")
        stopAnim = false
    end
)

RegisterNetEvent("izzy-ambulance:animation:doctor")
AddEventHandler(
    "izzy-ambulance:animation:doctor",
    function()
        stopAnim = true

        playerPed = GetPlayerPed(-1)
        ClearPedTasksImmediately(playerPed)

        Citizen.Wait(200)

        loadDict("mini@cpr@char_a@cpr_def")
        loadDict("mini@cpr@char_a@cpr_str")

        TaskPlayAnim(playerPed, "mini@cpr@char_a@cpr_def", "cpr_intro", 8.0, 8.0, -1, 0, 0, false, false, false)
        Citizen.Wait(15800 - 900)

        for i = 1, 15, 1 do
            Citizen.Wait(900)
            TaskPlayAnim(playerPed, "mini@cpr@char_a@cpr_str", "cpr_pumpchest", 8.0, 8.0, -1, 0, 0, false, false, false)
        end

        TaskPlayAnim(playerPed, "mini@cpr@char_a@cpr_str", "cpr_success", 8.0, 8.0, 30590, 0, 0, false, false, false)
        Citizen.Wait(33590 - 3000)

        stopAnim = false
        closeNUI()
        TriggerServerEvent("izzy-ambulance:askBones", victimId)
    end
)

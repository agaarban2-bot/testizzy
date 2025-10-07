local Framework, frameworkName = getFramework()
local carry = {
	InProgress = false,
	targetSrc = -1,
	type = "",
	personCarrying = {
		animDict = "missfinale_c2mcs_1",
		anim = "fin_c2_mcs_1_camman",
		flag = 49,
	},
	personCarried = {
		animDict = "nm",
		anim = "firemans_carry",
		attachX = 0.27,
		attachY = 0.15,
		attachZ = 0.63,
		flag = 33,
	}
}

local function drawNativeNotification(text)
    SetTextComponentFormat("STRING")
    AddTextComponentString(text)
    DisplayHelpTextFromStringLabel(0, 0, 1, -1)
end

function GetClosestPlayer(radius)
    if frameworkName == "esx" then
        local players = Framework.Game.GetPlayersInArea(GetEntityCoords(PlayerPedId()), radius)
        if #players > 0 then
            return players[1]
        end
    else
        local players = Framework.Functions.GetPlayers()
        local closestDistance = -1
        local closestPlayer = -1
        local playerPed = PlayerPedId()
        local playerCoords = GetEntityCoords(playerPed)
        
        for _, playerId in ipairs(players) do
            local targetPed = GetPlayerPed(playerId)
            if targetPed ~= playerPed then
                local targetCoords = GetEntityCoords(targetPed)
                local distance = #(targetCoords - playerCoords)
                if closestDistance == -1 or closestDistance > distance then
                    closestPlayer = playerId
                    closestDistance = distance
                end
            end
        end
        if closestDistance ~= -1 and closestDistance <= radius then
            return closestPlayer
        end
    end
    return nil
end

local function ensureAnimDict(animDict)
    if not HasAnimDictLoaded(animDict) then
        RequestAnimDict(animDict)
        while not HasAnimDictLoaded(animDict) do
            Wait(0)
        end        
    end
    return animDict
end

function carryNear()
    if not carry.InProgress then
        local closestPlayer = GetClosestPlayer(3)
        if closestPlayer then
            local targetSrc = GetPlayerServerId(closestPlayer)
            if targetSrc ~= -1 then
                carry.InProgress = true
                carry.targetSrc = targetSrc
                TriggerServerEvent("izzy-ambulance:carry:sync", targetSrc)
                ensureAnimDict(carry.personCarrying.animDict)
                carry.type = "carrying"
            else
                drawNativeNotification("~r~No one nearby to carry!")
            end
        else
            drawNativeNotification("~r~No one nearby to carry!")
        end
    else
        carry.InProgress = false
        ClearPedSecondaryTask(PlayerPedId())
        DetachEntity(PlayerPedId(), true, false)
        TriggerServerEvent("izzy-ambulance:carry:stop", carry.targetSrc)
        carry.targetSrc = 0
    end
    SetNuiFocus(false, false)
end

RegisterNetEvent("izzy-ambulance:carry:syncTarget")
AddEventHandler("izzy-ambulance:carry:syncTarget", function(targetSrc)
    local targetPed = GetPlayerPed(GetPlayerFromServerId(targetSrc))
    carry.InProgress = true
    ensureAnimDict(carry.personCarried.animDict)
    AttachEntityToEntity(PlayerPedId(), targetPed, 0, carry.personCarried.attachX, carry.personCarried.attachY, carry.personCarried.attachZ, 0.5, 0.5, 180, false, false, false, false, 2, false)
    carry.type = "beingcarried"
end)

RegisterNetEvent("izzy-ambulance:carry:cl_stop")
AddEventHandler("izzy-ambulance:carry:cl_stop", function()
    carry.InProgress = false
    ClearPedSecondaryTask(PlayerPedId())
    DetachEntity(PlayerPedId(), true, false)
end)

RegisterNetEvent("izzy-ambulance:carry:cl_stop2")
AddEventHandler("izzy-ambulance:carry:cl_stop2", function()
    ClearPedSecondaryTask(PlayerPedId())
    DetachEntity(PlayerPedId(), true, false)
end)

Citizen.CreateThread(function()
    while true do
        if carry.InProgress then
            if carry.type == "beingcarried" then
                if not IsEntityPlayingAnim(PlayerPedId(), carry.personCarried.animDict, carry.personCarried.anim, 3) then
                    TaskPlayAnim(PlayerPedId(), carry.personCarried.animDict, carry.personCarried.anim, 8.0, -8.0, 100000, carry.personCarried.flag, 0, false, false, false)
                end
            elseif carry.type == "carrying" then
                if not IsEntityPlayingAnim(PlayerPedId(), carry.personCarrying.animDict, carry.personCarrying.anim, 3) then
                    TaskPlayAnim(PlayerPedId(), carry.personCarrying.animDict, carry.personCarrying.anim, 8.0, -8.0, 100000, carry.personCarrying.flag, 0, false, false, false)
                end
            end
        end
        Wait(0)
    end
end)

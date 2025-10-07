inBedDict = "anim@gangops@morgue@table@"
inBedAnim = "body_search"

local getOutDict = 'switch@franklin@bed'
local getOutAnim = 'sleep_getup_rubeyes'

function GetAvailableBed(bedId)
    local pos = GetEntityCoords(PlayerPedId())
    local retval = nil
    if bedId == nil then
        for k, _ in pairs(Izzy.Beds) do
            if not Izzy.Beds[k].taken then
                retval = k
            end
        end
    else
        if not Izzy.Beds[bedId].taken then
            retval = bedId
        end
    end
    return retval
end

local waitBed = true

function sendToBed(value)

    if value then
        waitBed = false
    end

    local bedId = GetAvailableBed()
    if bedId then
        TriggerServerEvent("hospital:server:SendToBed", bedId, true)
    else
        sendToBed()
    end
end

RegisterNetEvent('hospital:client:SendToBed', function(id, data, isRevive)
    bedOccupying = id
    bedOccupyingData = data
    TriggerEvent('esx_ambulancejob:revive')

    if waitBed then
        TriggerServerEvent('izzy-ambulance:clearInventory')
        Citizen.Wait(3000)
    else
        Citizen.Wait(1000)
    end

    SetBedCam()
end)

RegisterNetEvent('hospital:client:SetBed', function(id, isTaken)
    Izzy.Beds[id].taken = isTaken
end)

function SetBedCam()
    waitBed = true
    local player = PlayerPedId()

    DoScreenFadeOut(1000)

    while not IsScreenFadedOut() do
        Wait(100)
    end

	if IsPedDeadOrDying(player) then
		local pos = GetEntityCoords(player, true)
		NetworkResurrectLocalPlayer(pos.x, pos.y, pos.z, GetEntityHeading(player), true, false)
    end

    bedObject = GetClosestObjectOfType(bedOccupyingData.coords.x, bedOccupyingData.coords.y, bedOccupyingData.coords.z, 1.0, bedOccupyingData.model, false, false, false)
    FreezeEntityPosition(bedObject, true)

    SetEntityCoords(player, bedOccupyingData.coords.x, bedOccupyingData.coords.y, bedOccupyingData.coords.z + 0.02)
    Wait(500)
    FreezeEntityPosition(player, true)

    loadDict(inBedDict)

    TaskPlayAnim(player, inBedDict , inBedAnim, 8.0, 1.0, -1, 1, 0, 0, 0, 0 )
    SetEntityHeading(player, bedOccupyingData.coords.w)

    cam = CreateCam("DEFAULT_SCRIPTED_CAMERA", 1)
    SetCamActive(cam, true)
    RenderScriptCams(true, false, 1, true, true)
    AttachCamToPedBone(cam, player, 31085, 0, 1.0, 1.0 , true)
    SetCamFov(cam, 90.0)
    local heading = GetEntityHeading(player)
    heading = (heading > 180) and heading - 180 or heading + 180
    SetCamRot(cam, -45.0, 0.0, heading, 2)

    DoScreenFadeIn(1000)

    Wait(1000)
    FreezeEntityPosition(player, true)
    if lib.progressBar({
        duration = 15000,
        label = getMessage('healing'),
        useWhileDead = true,
        canCancel = false,
        disable = {
            car = true,
        },
        anim = {
            dict = false,
            clip = false
        },
        prop = {
            model = false,
            pos = vec3(0.03, 0.03, 0.02),
            rot = vec3(0.0, 0.0, -1.5)
        },
    }) then
        LeaveBed()
    end
end
DoScreenFadeIn(1000)

function LeaveBed()
    local player = PlayerPedId()

    RequestAnimDict(getOutDict)
    while not HasAnimDictLoaded(getOutDict) do
        Wait(0)
    end

    FreezeEntityPosition(player, false)
    SetEntityInvincible(player, false)
    SetEntityHeading(player, bedOccupyingData.coords.w + 90)
    TaskPlayAnim(player, getOutDict , getOutAnim, 100.0, 1.0, -1, 8, -1, 0, 0, 0)
    Wait(4000)
    ClearPedTasks(player)
    TriggerServerEvent('hospital:server:LeaveBed', bedOccupying)
    FreezeEntityPosition(bedObject, true)
    RenderScriptCams(0, true, 200, true, true)
    DestroyCam(cam, false)

    bedOccupying = nil
    bedObject = nil
    bedOccupyingData = nil
end
local MugshotsCache = {}
local myMugshot = nil

function GetMugShot(Ped, cache, model)
  if not Ped then return "" end

  local Handle = RegisterPedheadshot(Ped)

  local timer = 2000
  while ((not Handle or not IsPedheadshotReady(Handle) or not IsPedheadshotValid(Handle)) and timer > 0) do
    Citizen.Wait(10)
    timer = timer - 10
  end

  local MugShotTxd = 'none'
  if (IsPedheadshotReady(Handle) and IsPedheadshotValid(Handle)) then

    if not cache then
      MugshotsCache[model] = Handle
    else
      myMugshot = Handle
    end

    MugShotTxd = GetPedheadshotTxdString(Handle)
  end
  return "https://nui-img/"..MugShotTxd.."/"..MugShotTxd
end

function resetMugshot(model)
  UnregisterPedheadshot(MugshotsCache[model])
end

AddEventHandler('onResourceStop', function(resourceName)
  if (GetCurrentResourceName() ~= resourceName) then
    return
  end
  for k,v in pairs(MugshotsCache) do
    UnregisterPedheadshot(v)
  end
  UnregisterPedheadshot(myMugshot)
end)
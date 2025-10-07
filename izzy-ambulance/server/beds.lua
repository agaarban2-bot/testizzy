RegisterNetEvent('hospital:server:SendToBed', function(bedId, isRevive)
	local src = source

	TriggerClientEvent('hospital:client:SendToBed', src, bedId, Izzy["Beds"][bedId], isRevive)
	TriggerClientEvent('hospital:client:SetBed', -1, bedId, true)
end)
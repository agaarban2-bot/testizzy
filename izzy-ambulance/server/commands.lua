local Framework, frameworkName = getFramework()

if frameworkName == "esx" then
    Framework.RegisterCommand('revive', 'admin', function(xPlayer, args, showError)
        local id = tonumber(args[1]) or xPlayer.source

        print(id)
        TriggerClientEvent('esx_ambulancejob:revive', id)
    end)

    Framework.RegisterCommand('reviveall', "admin", function(xPlayer, args, showError)
        TriggerClientEvent('esx_ambulancejob:revive', -1)
    end, false)
else
    Framework.Commands.Add('revive', 'Revive a player', {{name = 'id', help = 'Player ID'}}, true, function(source, args)
        local src = source
        local id = tonumber(args[1]) or src

        TriggerClientEvent('esx_ambulancejob:revive', id)
    end, 'god')

    Framework.Commands.Add('reviveall', 'Revive all players', {}, true, function(source, args)
        TriggerClientEvent('esx_ambulancejob:revive', -1)
    end, 'god')    
end
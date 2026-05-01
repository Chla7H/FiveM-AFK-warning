local function getPlayerNameSafe(source)
    local name = GetPlayerName(source)
    if name and name ~= '' then
        return name
    end

    return ('ID %s'):format(source)
end

local function notifyAdmins(message)
    if not Config.NotifyAdmins then
        return
    end

    for _, playerId in ipairs(GetPlayers()) do
        playerId = tonumber(playerId)
        if IsPlayerAceAllowed(playerId, Config.AdminAce) then
            TriggerClientEvent('neam_afk:client:adminNotify', playerId, message)
        end
    end

    print(message)
end

RegisterNetEvent('neam_afk:server:playerAfk', function(timeText)
    local source = source
    local playerName = getPlayerNameSafe(source)
    notifyAdmins(Config.Messages.admin:format(playerName, timeText))
end)

RegisterNetEvent('neam_afk:server:kickAfk', function()
    DropPlayer(source, Config.Messages.kick)
end)

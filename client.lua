local framework = nil
local esx = nil
local qb = nil
local lastCoords = nil
local lastCamRot = nil
local lastActivity = 0
local sentReminders = {}
local sentWarning = false
local warningAt = nil

local function now()
    return GetGameTimer()
end

local function secondsToText(seconds)
    seconds = math.floor(seconds)
    local minutes = math.floor(seconds / 60)
    local rest = seconds % 60

    if minutes > 0 and rest > 0 then
        return ('%d min %d sec'):format(minutes, rest)
    end

    if minutes > 0 then
        return ('%d min'):format(minutes)
    end

    return ('%d sec'):format(rest)
end

local function detectFramework()
    if Config.Framework == 'qb' or (Config.Framework == 'auto' and GetResourceState('qb-core') == 'started') then
        framework = 'qb'
        if GetResourceState('qb-core') == 'started' then
            qb = exports['qb-core']:GetCoreObject()
        end
        return
    end

    if Config.Framework == 'esx' or (Config.Framework == 'auto' and GetResourceState('es_extended') == 'started') then
        framework = 'esx'
        if GetResourceState('es_extended') == 'started' then
            esx = exports['es_extended']:getSharedObject()
        end
        return
    end

    framework = 'standalone'
end

local function notify(message, notifyType)
    notifyType = notifyType or 'inform'

    if (Config.Notification == 'auto' or Config.Notification == 'ox') and GetResourceState('ox_lib') == 'started' then
        exports.ox_lib:notify({
            title = 'NEAM Admin',
            description = message,
            type = notifyType
        })
        return
    end

    if (Config.Notification == 'auto' or Config.Notification == 'qb') and framework == 'qb' and qb then
        TriggerEvent('QBCore:Notify', message, notifyType == 'error' and 'error' or 'primary')
        return
    end

    if (Config.Notification == 'auto' or Config.Notification == 'esx') and framework == 'esx' and esx then
        esx.ShowNotification(message)
        return
    end

    if Config.Notification == 'chat' then
        TriggerEvent('chat:addMessage', {
            color = {255, 80, 80},
            multiline = true,
            args = {'NEAM Admin', message}
        })
        return
    end

    BeginTextCommandThefeedPost('STRING')
    AddTextComponentSubstringPlayerName(message)
    EndTextCommandThefeedPostTicker(false, true)
end

local function resetAfk()
    lastActivity = now()
    sentReminders = {}
    sentWarning = false
    warningAt = nil
end

local function hasActivity(ped)
    if IsPauseMenuActive() then
        return false
    end

    for _, control in ipairs(Config.ActivityControls) do
        if IsControlPressed(0, control) or IsDisabledControlPressed(0, control) then
            return true
        end
    end

    local coords = GetEntityCoords(ped)
    if not lastCoords then
        lastCoords = coords
        return true
    end

    if #(coords - lastCoords) >= Config.MoveDistance then
        lastCoords = coords
        return true
    end

    if Config.CheckCameraMovement then
        local camRot = GetGameplayCamRot(2)
        if not lastCamRot then
            lastCamRot = camRot
            return true
        end

        local camDiff = math.abs(camRot.x - lastCamRot.x) + math.abs(camRot.z - lastCamRot.z)
        if camDiff >= Config.CameraThreshold then
            lastCamRot = camRot
            return true
        end
    end

    return false
end

CreateThread(function()
    detectFramework()
    resetAfk()

    while true do
        Wait(1000)

        local ped = PlayerPedId()
        if not DoesEntityExist(ped) or IsEntityDead(ped) then
            resetAfk()
            goto continue
        end

        if hasActivity(ped) then
            resetAfk()
            goto continue
        end

        local inactiveSeconds = math.floor((now() - lastActivity) / 1000)

        for _, reminderSecond in ipairs(Config.ReminderSeconds) do
            if inactiveSeconds >= reminderSecond and inactiveSeconds < Config.AfkSeconds and not sentReminders[reminderSecond] then
                sentReminders[reminderSecond] = true
                notify(Config.Messages.reminder:format(secondsToText(inactiveSeconds)), 'inform')
            end
        end

        if inactiveSeconds >= Config.AfkSeconds and not sentWarning then
            sentWarning = true
            warningAt = now()
            local timeText = secondsToText(inactiveSeconds)
            notify(Config.Messages.warning:format(timeText), 'error')
            TriggerServerEvent('neam_afk:server:playerAfk', timeText)
        end

        if Config.KickAfterWarning and sentWarning and warningAt and (now() - warningAt) >= (Config.KickGraceSeconds * 1000) then
            TriggerServerEvent('neam_afk:server:kickAfk')
            Wait(5000)
        end

        ::continue::
    end
end)

RegisterNetEvent('neam_afk:client:adminNotify', function(message)
    notify(message, 'error')
end)

Config = {}

-- Framework: 'auto', 'qb', 'esx', 'standalone'
Config.Framework = 'auto'

-- Notification: 'auto', 'ox', 'qb', 'esx', 'chat', 'native'
Config.Notification = 'auto'

-- How long player must be inactive before the warning appears.
-- Examples:
-- 10 minutes = 10 * 60
-- 5 minutes  = 5 * 60
-- 1 minute   = 1 * 60
Config.AfkSeconds = 10 * 60

-- Send earlier reminders before the final AFK warning.
-- Example: with AfkSeconds = 600, these warn at 300s and 540s.
Config.ReminderSeconds = {
    5 * 60,
    9 * 60
}

-- Player must move farther than this many meters to reset AFK timer.
Config.MoveDistance = 1.5

-- Camera movement also resets the timer.
Config.CheckCameraMovement = true
Config.CameraThreshold = 2.0

-- Controls that reset the timer when pressed.
Config.ActivityControls = {
    30, 31, 32, 33, 34, 35, -- movement
    24, 25, 38, 44, 45, 140, 141, 142, -- action/combat
    172, 173, 174, 175, 191, 194 -- menus/arrows/confirm/back
}

-- Notify online admins when a player reaches AFK warning.
Config.NotifyAdmins = true

-- ACE permission for admins:
-- add_ace group.admin afk.notify allow
Config.AdminAce = 'afk.notify'

-- Optional kick after final warning.
Config.KickAfterWarning = false
Config.KickGraceSeconds = 60

Config.Messages = {
    reminder = 'Rak ba9i f blastk %s. Ghadi tjik AFK warning ila bqiti bla activity.',
    warning = 'AFK warning: rak ba9i f blastk %s.',
    admin = '[AFK] %s ba9i f blasto %s.',
    kick = 'Tkickiti hit knti AFK bzaf.'
}

# NEAM AFK System

FiveM AFK warning resource compatible with QBCore, ESX, ox_lib, and standalone servers.

## Install

1. Put `afk_system` inside your server `resources` folder.
2. Add this to `server.cfg`:

```cfg
ensure afk_system
add_ace group.admin afk.notify allow
```

3. Make sure your admins are in `group.admin`, or change `Config.AdminAce` in `config.lua`.

## Change AFK Time

Open `config.lua`:

```lua
Config.AfkSeconds = 10 * 60 -- 10 minutes
```

Examples:

```lua
Config.AfkSeconds = 5 * 60 -- 5 minutes
Config.AfkSeconds = 1 * 60 -- 1 minute
```

## Notifications

Default is automatic:

```lua
Config.Notification = 'auto'
```

You can force:

```lua
Config.Notification = 'ox'
Config.Notification = 'qb'
Config.Notification = 'esx'
Config.Notification = 'chat'
Config.Notification = 'native'
```

## Optional Kick

```lua
Config.KickAfterWarning = true
Config.KickGraceSeconds = 60
```

This kicks the player 60 seconds after the final AFK warning if they still do not move.

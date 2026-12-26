-- Optional private server.cfg setting. Use set, never setr or sets.
local logUrl = GetConvar('lx_merryweather_webhook', '')
ServerConfig = {Webhooks = {
 Enabled=logUrl~="",
 RobberyStarted=logUrl,
 RobberyCompleted=logUrl,
 RobberyFailed=logUrl,
 PlayerEliminated=logUrl,
 RewardLogs=logUrl,
 SuspiciousActivity=logUrl,
 AdminLogs=logUrl
}}
MW={prefix='lx_merryweather_v2:', groups={}, invites={}, cd={}, rate={}, recovering={}}
-- Only create missing tables. Never drop, truncate or alter an existing table.
ServerConfig.CreateMissingTables=true

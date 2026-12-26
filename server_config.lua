-- Resolve the secret only on the server. All public settings live in config.lua.
local logs=Config.Logs
local url=GetConvar(logs.Convar,'')
ServerConfig={CreateMissingTables=Config.CreateMissingTables, Webhooks={Enabled=logs.Enabled and url~=''}}
for event,enabled in pairs(logs.Events) do
 if enabled then ServerConfig.Webhooks[event]=url end
end
MW={prefix='lx_scripts_merry_whether_v2:', groups={}, invites={}, cd={}, rate={}, recovering={}}

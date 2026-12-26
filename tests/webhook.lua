function vector3(x,y,z)return {x=x,y=y,z=z} end
vector4=vector3
dofile('config.lua')
function GetConvar(k,v) assert(k=='lx_merryweather_webhook') return v end
dofile('server_config.lua')
assert(not ServerConfig.Webhooks.Enabled and ServerConfig.Webhooks.RobberyStarted=='')
function GetConvar()return 'https://example.invalid/mock' end
dofile('server_config.lua')
local url=ServerConfig.Webhooks.RobberyStarted
assert(ServerConfig.Webhooks.Enabled and url=='https://example.invalid/mock')
local count=0
json={encode=function(obj) return obj.embeds[1].title end}
function SetTimeout(_,fn) fn() end
function PerformHttpRequest(dest,done,method,data,headers)
 assert(dest==url and method=='POST' and headers['Content-Type']=='application/json')
 assert(data:find('LX scripts Merry whether V2',1,true))
 count=count+1
 done(204)
end
dofile('server/webhook.lua')
for _,kind in ipairs({'RobberyStarted','RobberyCompleted','RobberyFailed','PlayerEliminated','RewardLogs','SuspiciousActivity','AdminLogs'}) do
 MW.log(kind,'local test')
end
assert(count==7)
print('PASS all seven categories route to the configured webhook (mock HTTP)')

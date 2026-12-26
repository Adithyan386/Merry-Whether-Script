local M=MW
local res=GetCurrentResourceName()
AddEventHandler('onResourceStop',function(r)
 if r~=res then return end
 if M.active then M.active.live=false M.clean(M.active) end
 M.retry()
end)
M.block='BOOT'
local function bootstrap()
 M.block='INSTANCE'

 assert(Config.Team.MaxPlayers<=4 and Config.Team.MinPlayers>=2 and #Config.Entries>0)
 assert(Config.Timer.SoloDuration>0 and Config.Timer.TeamDuration>0 and Config.Waves.NPCPerWave>0 and Config.Waves.TotalWaves>0)
 SetRoutingBucketPopulationEnabled(Config.Bucket,false)
 SetRoutingBucketEntityLockdownMode(Config.Bucket,'strict')
 M.sweep()
 M.block='DB'
 M.schema(ServerConfig.CreateMissingTables~=false)
 M.boot()
 if Config.LocalTest then print('[MW] LOCAL TEST enabled. Set Config.LocalTest=false before live deployment.') end
 print('[MW] Ready | core='..(M.core() or 'missing')..' | ambulance='..(M.med() or 'missing')..' | database=ready')
end
local function initialize()
 if M.initializing or M.active or M.online or M.block=='MONEY' then return end
 M.initializing=true
 local ok,err=pcall(bootstrap)
 M.initializing=false
 if not ok then
  M.online=false
  M.fault(M.block or 'boot',err)
  print('[MW] After correcting the issue, run '..Config.Commands.Retry..' from the server console.')
 end
end
MySQL.ready(function()
 M.dbReady=true
 initialize()
end)
RegisterCommand(Config.Commands.Retry,function(id)
 if id~=0 then return end
 if not M.dbReady then return print('[MW] Waiting for oxmysql. Check mysql_connection_string and oxmysql startup.') end
 initialize()
 M.doctor()
end,true)
RegisterNetEvent(M.prefix..'action',function(a,arg)
 local id=source
 if M.throttle(id,(a=='leave' or a=='decline') and 'exit' or 'act',180) or type(a)~='string' or #a>16 then return M.bad(id,'invalid request') end
 if not M.online then return M.issue(id,M.block or 'BOOT') end
 if not M.core() then return M.issue(id,'CORE') end
 local number=type(arg)=='number' and arg or (type(arg)=='string' and tonumber(arg) or nil)
 local ok,err=pcall(M.action,id,a,number)
 if not ok then
  M.fault('request '..a,err)
  M.issue(id,'REQUEST')
 end
end)
RegisterNetEvent(M.prefix..'down',function(sid)
 local id=source
 local s=M.active
 local p=s and s.live and s.by[id]
 if not p or s.id~=sid or p.status~='Alive' or M.throttle(id,'down',500) then return end
 -- A client notice only accelerates detection with server-side evidence.
 if M.dead(id) then p.down=true end
end)
AddEventHandler('playerDropped',function()
 local id=source
 M.rate[id]=nil M.recovering[id]=nil M.invites[id]=nil
 if M.groups[id] then M.remove(M.groups[id],id) end
 local s=M.active
 local p=s and not s.ended and s.by[id]
 if p then
  M.disconnect(p)
  s.changed=true
  if p.lead and s.live then M.tick(s)
  elseif s.live then M.tell(s,Text.left,p.name) end
 end
end)
RegisterCommand(Config.Commands.Cancel,function(id)
 local s=M.active
 if s and s.live then M.log('AdminLogs',s.id..' cancelled by '..id) M.finish(s,'Administrator cancellation') end
end,true)
CreateThread(function()
 while true do
  Wait(M.active and Config.Performance.ActiveMs or Config.Performance.IdleMs)
  local s=M.active
  if s and s.live then
   local ok,err=pcall(M.tick,s)
   if not ok then M.fault('tick '..s.id,err) M.finish(s,'Session error. Check [MW] tick in the server console.') end
  end
  M.expire()
  M.retry()
 end
end)

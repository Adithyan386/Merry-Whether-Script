-- Run from resource root using Lua 5.4. Fake transport, SQL, characters and entities.
local t=0
local vec={__len=function(a)return math.sqrt(a.x*a.x+a.y*a.y+a.z*a.z) end,
 __sub=function(a,b)return vector3(a.x-b.x,a.y-b.y,a.z-b.z) end}
function vector3(x,y,z)return setmetatable({x=x,y=y,z=z},vec)end
vector4=vector3
local events,players,hp,pos,bucket,sent,timers,claims={},{},{},{},{},{},{},{}
local spawned,amount=0,0
local received={}
function GetGameTimer()return t end
function Wait(n)t=t+n end
function SetTimeout(n,f) timers[#timers+1]=f end
function RegisterNetEvent(k,f)events[k]=f end
AddEventHandler=RegisterNetEvent
local commands={}
function RegisterCommand(k,fn)commands[k]=fn end
function CreateThread()end
function GetCurrentResourceName()return 'lx_scripts_merry_whether_v2' end
function TriggerClientEvent(k,id,d)
 assert(id>0 and id<=5)
 sent[id]=sent[id] or {}
 sent[id][k:sub(#MW.prefix+1)]=d or true
end
function GetResourceState()return 'started' end
function GetPlayers()return {'1','2','3','4','5'} end
function GetVehiclePedIsIn()return 0 end
function GetPlayerPed(id)return id end
function GetPlayerName(id)return 'Tester'..id end
function GetPlayerIdentifierByType(id,k)return k..id end
function GetEntityHealth(id)return hp[id] end
function GetEntityCoords(id)return pos[id] end
function SetEntityCoords(id,x,y,z)pos[id]=vector3(x,y,z) end
function GetPlayerRoutingBucket(id)return bucket[id] or 0 end
GetEntityRoutingBucket=GetPlayerRoutingBucket
function SetPlayerRoutingBucket(id,b)bucket[id]=b end
SetEntityRoutingBucket=SetPlayerRoutingBucket
function GetPedArmour()return 5 end
function Player()return {state={}} end
function joaat()return 33 end
function GetEntityModel()return 33 end
function SetEntityOrphanMode()end
function Entity()return {state={set=function()end}} end
function NetworkGetNetworkIdFromEntity(e)return e end
function NetworkGetEntityOwner()return 1 end
function DoesEntityExist(e)return hp[e]~=nil end
function DeleteEntity(e)assert(e>10) hp[e]=nil end
local headings={}
function CreatePed(_,_,x,y,z,heading)
 spawned=spawned+1
 local id=10+spawned
 headings[id]=heading
 hp[id]=200 pos[id]=vector3(x,y,z)
 return id
end
exports={qbx_core={GetPlayer=function(_,id)return players[id]end,AddMoney=function(_,id,k,n)error("Unexpected framework cash payment") end},
 ox_inventory={
  CanCarryItem=function(_,id,item,n) return item=='black_money' and n>0 end,
  AddItem=function(_,id,item,n)
   assert(item=='black_money' and not received[id])
   received[id]=n
   amount=amount+n
   return true
  end
 },
 wasabi_ambulance_v2={RevivePlayer=function(_,id)hp[id]=200 end}}
MySQL={ready=function()end,transaction={await=function(q)
 for _,stmt in ipairs(q) do
  local _,n=stmt.query:gsub('%?','')
  assert(n==#stmt.values,stmt.query)
 end
 return true
end},update={await=function(_,a)if claims[a[1]] then return 0 end claims[a[1]]=true return 1 end}}
function GetConvar(_,default)return default end
dofile('config.lua') dofile('locales/en.lua') dofile('server_config.lua')
assert(not Config.LocalTest and not Config.ResetTestCooldownsOnRestart and not Config.Debug and not ServerConfig.Webhooks.Enabled)
for f in io.open('fxmanifest.lua'):read('a'):gmatch("'([%w/]+%.lua)'") do
 if f:match('^server/') or f:match('^bridge/server/') then dofile(f) end
end
local M=MW
M.online=true
local function init()
 assert(not M.active)
 M.cd={} M.recovering={} M.rate={} timers={} sent={} amount=0 spawned=0 received={}
 for i=1,5 do
  players[i]={PlayerData={citizenid='C'..i,charinfo={firstname='Test',lastname=tostring(i)},metadata={}}}
  pos[i]=vector3(565+i,-3121.4592,18.7686)
  hp[i]=200 bucket[i]=0
 end
 pos[5]=vector3(500,-3100,0)
end
local function invite(i)
 M.action(1,'invite')
 assert(M.invites[i] and not M.invites[5])
 M.action(i,'accept')
 M.action(i,'ready')
end
local function candidates(skip)
 local result={}
 for i,e in ipairs(Config.Entries) do
  if i~=skip then
   local a=e.Center
   for x=-1,1 do for y=-1,1 do
    local px,py=a.x+x*2.7,a.y+y*2.7
    result[#result+1]={x=px,y=py,z=a.z,entry=i,exit={x=px+Config.Spawn.ExitLength,y=py,z=a.z}}
   end end
  end
 end
 return result
end
local function start(n)
 init()
 if n==1 then M.action(1,'solo')
 else
  M.action(1,'create')
  M.action(1,'invite')
  M.invites[2].untilAt=0
  M.action(2,'accept')
  assert(not M.groups[2])
  for i=2,n do invite(i) end
  M.action(1,'start') assert(not M.active)
  M.action(1,'ready')
  M.action(1,'start')
 end
 local s=assert(M.active)
 assert(#s.list==n and s.diff==Config.Difficulty[n].Label)
 local points=candidates()
 source=1 events[M.prefix..'ground'](s.id,points)
 t=t+10000 M.tick(s)
 local seconds=n==1 and 600 or 900
 assert(s.duration==seconds and s.deadline==t+seconds*1000 and #s.slots==20)
 for i=1,n do assert(sent[i].hud.ms==seconds*1000 and sent[i].hud.duration==seconds) end
 assert(not sent[5] or not sent[5].hud)
 return s
end
local function clear(s,die)
 for w=1,5 do
  assert(s.wave==w and spawned==20*w)
  for i,n in ipairs(s.slots) do
   events.weaponDamageEvent(1,{hitGlobalId=n.net,hitComponent=i%2==0 and 31086 or 3})
   hp[n.ent]=0
  end
  M.tick(s) t=t+250 M.tick(s)
  assert(s.total==w*20)
  M.count(s,s.slots[1],t)
  assert(s.total==w*20)
  if w<5 then
   local old=s.deadline
   local held=M.combatLeft(s,t)
   assert(sent[1].hud.phase=='break' and sent[1].hud.delay==30000)
   t=t+15000 M.tick(s)
   assert(sent[1].hud.ms==held and sent[1].hud.delay==15000 and not sent[1].hud.running)
   t=t+15000 M.tick(s)
   assert(s.deadline>=old+30000 and M.combatLeft(s,t)==held and sent[1].hud.wave==w+1)
  end
 end
 if die then hp[1]=0 end
 t=t+550 M.tick(s)
 assert(not M.active and s.win==not die)
 assert(s.list[1].head==50 and s.list[1].body==50)
 for _,n in ipairs(s.entities) do assert(not DoesEntityExist(n.ent)) end
 assert(M.left('*')>=7199)
 for _,p in ipairs(s.list) do assert(M.cd[p.key]==M.cd["*"] and M.left(p.key)<=7200) end
end
for n=1,4 do
 local s=start(n)
 clear(s,false)
 assert(amount==(n==1 and 100000 or 400000))
 local expected=({{100000},{200000,200000},{133334,133333,133333},{100000,100000,100000,100000}})[n]
 for i,p in ipairs(s.list) do assert(received[p.id]==expected[i] and p.reward==expected[i] and p.payment=='paid') end
 assert(sent[1].result.paid==amount)
 assert(MySQL.update.await('',{s.list[1].ref})==0)
 print('PASS',n,s.diff,amount)
end
local s=start(4)
hp[2]=0 sent[2].hud=nil
M.tick(s)
assert(s.list[2].status=='Eliminated' and s.diff=='Extreme' and not sent[2].hud)
timers[1]()
assert(hp[2]==200 and pos[2].x==Config.RespawnLocation.x)
source=3 events.playerDropped()
clear(s,false)
assert(amount==300000 and received[2]==100000 and not received[3] and sent[2].result and s.list[3].reward==0)
s=start(1) clear(s,true) assert(amount==0 and s.reason==Text.leader)
s=start(2) source=1 events.playerDropped() assert(s.reason==Text.drop and amount==0)
for _,count in ipairs({1,4}) do
 s=start(count)
 t=s.deadline-1 M.tick(s) assert(s.live)
 t=s.deadline M.tick(s)
 assert(s.reason==Text.time and amount==0 and s.elapsed==(count==1 and 600 or 900))
end
s=start(1) hp[s.slots[1].ent]=nil M.tick(s)
assert(spawned==20)
t=t+Config.Spawn.MissingGraceMs M.tick(s)
assert(spawned==21 and s.total==0 and #s.slots==20)
M.action(1,'abandon') assert(s.reason==Text.abandon and amount==0)
print('PASS elimination, revival, disconnects, simultaneous death, timeout, replacement and abandonment')
init()
Config.LocalTest=false
local untilAt=os.time()+7200
MySQL.query={await=function(sql)
 if sql:find('JOIN') then return {{cooldown_key='char:C1',is_leader=1}} end
 return {{identifier='*',expires_at=untilAt}}
end}
M.boot()
assert(M.left('*')>7190 and M.left('char:C1')>7190)
M.action(1,'solo') assert(not M.active)
M.cd['*']=0
M.action(1,'create') assert(not M.groups[1])
print('PASS simulated interrupted session and cooldown reload')
s=start(2)
local original=MySQL.update.await
MySQL.update.await=function()return 0 end
clear(s,false)
assert(s.paid==0 and amount==0 and s.list[1].payment=='review')
MySQL.update.await=original
print('PASS lost payment claims cannot trigger payouts')
s=start(1)
local npc=s.slots[1]
npc.hp=200 hp[npc.ent]=0 M.tick(s)
t=t+300 M.tick(s)
assert(s.total==1 and s.list[1].kills==0)
t=t+15000 M.tick(s)
assert(not DoesEntityExist(npc.ent))
events.onResourceStop(GetCurrentResourceName())
assert(bucket[1]==0)
for _,n in ipairs(s.entities) do assert(not DoesEntityExist(n.ent)) end
print('PASS unattributed death, timed corpse cleanup and shutdown')

-- Exercise the real net action handler, not just internal Lua calls.
M.active=nil
init()
Config.LocalTest=false
local oldState=GetResourceState
function GetResourceState(name)
 if name:find('wasabi') then return 'missing' end
 return oldState(name)
end
local function request(a)
 source=1
 t=t+500
 events[M.prefix..'action'](a,'')
end
request('open') assert(sent[1].menu)
request('solo')
assert(not M.active and sent[1].note.title:find('MED') and M.online)
function GetResourceState(name)
 if name=='wasabi_ambulancev2' then return 'started' end
 if name:find('wasabi') then return 'missing' end
 return oldState(name)
end
assert(M.med()=='wasabi_ambulancev2')
local trans=MySQL.transaction.await
MySQL.transaction.await=function() return false end
request('solo')
assert(not M.active and sent[1].note.title:find('SAVE') and M.online)
MySQL.transaction.await=trans
request('solo')
assert(M.active and M.active.live and sent[1].begin)
M.finish(M.active,Text.abandon)
init()
request('create')
invite(2)
request('ready')
MySQL.transaction.await=function() error('simulated write failure') end
request('start')
assert(not M.active and M.groups[1]==M.groups[2] and M.groups[1] and M.online)
MySQL.transaction.await=trans
request('start')
assert(M.active and M.active.live and #M.active.list==2)
M.finish(M.active,Text.abandon)
print('PASS missing/alternate Wasabi name, failed solo and team writes, immediate retry')
local tables,creates={},0
function LoadResourceFile(_,name)
 local file=assert(io.open(name))
 local text=file:read('a')
 file:close()
 return text
end
MySQL.query.await=function(sql)
 if sql:find('information_schema') then return tables end
 local name=sql:match('^CREATE TABLE IF NOT EXISTS (%w[%w_]+)')
 if name then
  assert(sql:find('ENGINE=InnoDB') and not sql:find(';'))
  tables[#tables+1]={mwname=name}
  creates=creates+1
 else assert(sql:find('LIMIT 0')) end
 return {}
end
assert(not pcall(M.schema,false))
M.schema(true) assert(creates==4)
M.schema(true) assert(creates==4)
M.schema(false)
print('PASS schema checks and create-only-missing behavior')
Config.LocalTest=true
Config.ResetTestCooldownsOnRestart=true
GetResourceState=function(name)
 if name:find('wasabi') or name=='qbx_medical' or name=='qb-ambulancejob' then return 'missing' end
 return 'started'
end
assert(M.med()=='native-test')
local transport=TriggerClientEvent
function TriggerClientEvent(k,id,d)
 transport(k,id,d)
 if k==M.prefix..'testRevive' then hp[id]=200 end
end
s=start(1)
hp[1]=0
M.tick(s)
assert(not M.active and s.reason==Text.leader and amount==0)
timers[1]()
assert(sent[1].testRevive==s.id and sent[1].heal==s.id and hp[1]==200)
s=start(2)
hp[2]=0
M.tick(s)
timers[1]()
assert(sent[2].testRevive==s.id and s.live and s.list[2].status=='Eliminated')
M.finish(s,Text.abandon)
print('PASS no ambulance resource, solo leader death, member recovery and team continuation')
local testState=GetResourceState
GetResourceState=function(name) if name=='qbx_medical' then return 'started' end return testState(name) end
exports.qbx_medical={Revive=function(_,id) hp[id]=200 end}
s=start(1)
hp[1]=0 M.tick(s) timers[1]()
assert(hp[1]==200 and sent[1].heal==s.id and not sent[1].testRevive)
GetResourceState=function(name) if name=='qb-ambulancejob' then return 'started' end return testState(name) end
assert(M.med()=='qb-ambulancejob')
print('PASS QBox medical routing and QB ambulance detection')

-- Simulate persistent records from an older localhost build and a restart mid-wave.
GetResourceState=testState
init()
assert(M.temporaryCooldowns())
local realTransaction=MySQL.transaction.await
local interrupted,dbReads=false,0
MySQL.transaction.await=function(q)
 for _,stmt in ipairs(q) do
  assert(not stmt.query:find('rc_merryweather_cooldowns'))
  if stmt.query:find("status='interrupted'") then interrupted=true end
 end
 return realTransaction(q)
end
MySQL.query.await=function(sql)
 if sql:find('rc_merryweather_cooldowns') then
  dbReads=dbReads+1
  local now=os.time()
  return {{identifier='*',expires_at=now+7200},
   {identifier='char:C1',cooldown_type='personal',started=now,expires_at=now+86400},
   {identifier='char:old',cooldown_type='personal',started=now-7300,expires_at=now+79100}}
 end
 return {{cooldown_key='char:C1',is_leader=1}}
end
M.cd={['*']=os.time()+7200,['char:C1']=os.time()+86400}
M.boot()
assert(interrupted and dbReads==0 and M.left('*')==0 and M.left('char:C1')==0)
request('open')
assert(sent[1].menu.global==0 and sent[1].menu.personal==0)
request('solo')
assert(M.active and M.active.live)
events.onResourceStop(GetCurrentResourceName())
assert(bucket[1]==0)
M.active=nil
M.boot()
request('create') invite(2) request('ready') request('start')
assert(M.active and M.active.live and #M.active.list==2)
M.finish(M.active,Text.abandon)
assert(M.left('*')>0 and M.left('char:C2')>0)
commands.mwresettest(1)
assert(M.left('*')>0)
commands.mwresettest(0)
assert(M.left('*')==0 and M.left('char:C2')==0)
request('solo')
assert(M.active and M.active.live)
M.finish(M.active,Text.abandon)
M.boot()
assert(M.left('*')==0 and M.left('char:C1')==0 and dbReads==0)
print('PASS localhost restart, legacy rows ignored, solo/team relaunch and console reset')
MySQL.transaction.await=realTransaction
Config.LocalTest=false
M.boot()
commands.mwresettest(0)
assert(M.cd['*']==M.cd['char:C1'] and M.left('char:old')==0)
print('PASS legacy personal records respect the original two-hour window')
assert(dbReads==1 and M.left('*')>0 and M.left('char:C1')>0)
Config.LocalTest=true
Config.ResetTestCooldownsOnRestart=false
assert(not M.temporaryCooldowns())
print('PASS production cooldowns restored and reset command disabled')

assert(not Config.Spawn.LocalReserve)
Config.Spawn.LocalReserve=true
-- Reproduce the solo transition with zero usable ground probes.
Config.LocalTest=true
Config.ResetTestCooldownsOnRestart=true
local function prepare()
 init()
 request('solo')
 local mission=assert(M.active)
 assert(mission.wave==0 and not mission.points)
 t=mission.prep-1
 M.tick(mission)
 assert(spawned==0)
 return mission
end
local function deploy(mission)
 t=mission.prep
 M.tick(mission)
 assert(mission.live and mission.wave==1 and #mission.slots==20)
 assert(mission.deadline==mission.slots[1].born+600000)
 local unique={}
 for _,n in ipairs(mission.slots) do
  assert(n.net>0 and not unique[n.net] and M.exists(n))
  unique[n.net]=true
 end
end
s=prepare()
deploy(s)
assert(s.verified==0 and s.remaining==20 and s.live)
for _,n in ipairs(s.slots) do assert(n.point.reserve) end
clear(s,false)
assert(s.total==100 and amount==100000)
print('PASS localhost NO report, deployment at ten seconds, all 5 waves, 100 guards')
s=prepare()
local few=candidates()
events[M.prefix..'ground'](s.id,{few[1],few[2],few[3]})
deploy(s)
local checked=0
for _,n in ipairs(s.slots) do if not n.point.reserve then checked=checked+1 end end
assert(checked==3 and s.verified==3)
M.finish(s,Text.abandon)
print('PASS partial scan uses all checked points before reserves')
s=prepare()
events[M.prefix..'ground'](s.id,candidates())
deploy(s)
local groups={0,0,0,0,0,0,0,0,0}
for _,n in ipairs(s.slots) do assert(headings[n.ent]==(Config.Entries[n.point.entry].Heading or 0)) groups[n.point.entry]=groups[n.point.entry]+1 end
for _,count in ipairs(groups) do assert(count==2 or count==3) end
local west,east=false,false
for _,n in ipairs(s.slots) do
 local a=n.point.approach
 if a then if a.x<565 then west=true else east=true end end
end
assert(west and east)
clear(s,false)
assert(s.total==100 and amount==100000)
print('PASS nine areas, two approaches and five full waves on checked points')
Config.Spawn.LocalReserve=false
s=prepare()
t=s.prep+Config.Spawn.ProbeGraceMs M.tick(s)
assert(not s.live and spawned==0 and M.left('*')==0)
print('PASS strict deployment without reserve positions')
Config.Spawn.LocalReserve=true
s=prepare()
local pts=candidates(2)
pts[#pts+1]={entry=1,x=0,y=0,z=0,exit={x=0,y=0,z=0}}
events[M.prefix..'ground'](s.id,pts)
local create,netId=CreatePed,NetworkGetNetworkIdFromEntity
local failures,lag=2,3
function CreatePed(...)
 if failures>0 then failures=failures-1 return 0 end
 return create(...)
end
function NetworkGetNetworkIdFromEntity(e)
 if lag>0 then lag=lag-1 return 0 end
 return netId(e)
end
deploy(s)
for _,n in ipairs(s.slots) do assert(n.point.entry~=2) end
assert(s.verified==72 and spawned==20 and failures==0 and lag==0)
M.finish(s,Text.abandon)
print('PASS partial points, invalid point rejection, two failed creations and delayed network ID')
NetworkGetNetworkIdFromEntity=netId
s=prepare()
events[M.prefix..'ground'](s.id,candidates())
CreatePed=function(...) if spawned>=4 then return 0 end return create(...) end
t=s.prep
M.tick(s)
assert(s.live and spawned==4 and s.remaining==20 and s.slots[5].waiting)
local oldDeadline=s.deadline
CreatePed=create
t=t+Config.Spawn.RepairDelayMs
for i=1,16 do M.tick(s) t=t+100 end
assert(spawned==20 and s.deadline==oldDeadline and s.total==0)
print('PASS partial deployment retried without mission failure')
for i=1,6 do t=t+46000 M.tick(s) end
assert(s.live and spawned==20)
print('PASS stationary guards retained for 276 seconds')
for i=1,8 do
 local guard=s.slots[1]
 hp[guard.ent]=nil
 M.tick(s)
 t=t+Config.Spawn.MissingGraceMs M.tick(s)
 assert(s.live and M.exists(s.slots[1]) and s.total==0 and s.remaining==20)
end
assert(spawned==28)
print('PASS eight separate losses of one slot without failing or awarding kills')
local lost=s.slots[2]
hp[lost.ent]=nil M.tick(s)
CreatePed=function()return 0 end
for i=1,7 do t=t+9000 M.tick(s) end
assert(s.live and s.slots[2].waiting and s.remaining==20)
for i,n in ipairs(s.slots) do if i~=2 then hp[n.ent]=0 end end
M.tick(s) t=t+300 M.tick(s)
assert(s.live and s.remaining==1 and not s.nextAt and s.total==19)
CreatePed=create
t=t+9000 M.tick(s)
assert(s.live and M.exists(s.slots[2]) and s.remaining==1)
M.tick(s)
hp[s.slots[2].ent]=0 M.tick(s) t=t+300 M.tick(s)
assert(s.total==20 and s.nextAt and s.deadline>oldDeadline)
assert(sent[1].rescan.wave==1)
source=1
events[M.prefix..'ground'](s.id,candidates(9),0)
assert(s.refreshed==nil)
events[M.prefix..'ground'](s.id,candidates(9),1)
assert(s.refreshed and #s.refreshed==72)
local held=M.combatLeft(s,t)
CreatePed=function()return 0 end
t=s.nextAt M.tick(s)
assert(s.live and s.wave==2 and s.slots[1].waiting)
assert(#s.entries[9]==0 and not s.refreshed)
print('PASS server rejects stale scans and refreshes wave two without blocked area')
CreatePed=create
t=t+2000
for i=1,20 do M.tick(s) t=t+100 end
assert(s.live and s.wave==2 and s.remaining==20 and s.deadline>oldDeadline and M.combatLeft(s,t)>=held-2000)
for _,n in ipairs(s.slots) do assert(M.exists(n)) end
M.finish(s,Text.abandon)
for _,n in ipairs(s.entities) do assert(not DoesEntityExist(n.ent)) end
print('PASS sustained outage, no phantom kills, reinforcement recovery, unchanged timer and cleanup')
s=start(1)
local guard=s.slots[1]
local ent,net,entry,gun=guard.ent,guard.net,guard.point.entry,guard.gun
hp[ent]=135
local function blocked() events[M.prefix..'blocked'](s.id,net,s.wave) end
source=1 blocked() assert(guard.revision==0)
t=t+Config.Spawn.BlockedMs+100
M.tick(s)
source=5 blocked() assert(guard.revision==0)
source=1 blocked()
assert(guard.revision==1 and guard.point.entry~=entry)
assert(guard.net==net and guard.ent==ent and hp[ent]==135 and guard.gun==gun)
assert(s.remaining==20 and s.total==0 and spawned==20)
blocked() assert(guard.revision==1)
t=t+13000
pos[ent]=vector3(580,-3120,6)
M.tick(s) blocked() assert(guard.revision==1)
print('PASS server movement checks, replay guard, same entity/health/gun, alternate entry and zero extra kills')

-- Use the actual scan and its event payload against the server handler.
M.finish(s,Text.abandon)
local groundTransport=TriggerClientEvent
local threads={}
local realThread,realWait=CreateThread,Wait
function CreateThread(fn)threads[#threads+1]=fn end
function Wait(ms)t=t+math.max(34,ms)end
function RequestCollisionAtCoord()end
function GetGroundZFor_3dCoord()return true,6.0693 end
function GetSafeCoordForPed()return false,nil end
function IsPositionOccupied()return 0 end
local seq=0
local traces={}
function StartShapeTestCapsule()
 seq=seq+1
 traces[seq]=t
 return seq
end
function GetShapeTestResult(h)
 local age=t-traces[h]
 if age==0 then return 1,false end
 if age>34 then return 0,false end
 return 2,false
end
function PlayerPedId()return 1 end
function AddRelationshipGroup()end
function SetRelationshipBetweenGroups()end
RC={reset=function()end,on=function(k,fn)RC[k]=fn end,
 emit=function(k,sid,points)
  source=1
  events[M.prefix..k](sid,points)
 end}
dofile('client/combat.lua')
init()
request('solo')
s=assert(M.active)
RC.begin(sent[1].begin)
threads[2]()
assert(t<s.prep and s.points and #s.points>=20)
CreateThread,Wait=realThread,realWait
deploy(s)
for _,n in ipairs(s.slots) do assert(not n.point.reserve) end
print('PASS client scan to server deployment with numeric native flags and one-frame shape result lifetime')
M.finish(s,Text.abandon)
Config.Rewards.TeamRewardPerPlayer=true
s=start(4)
clear(s,false)
assert(amount==1600000)
for i=1,4 do assert(received[i]==400000) end
Config.Rewards.TeamRewardPerPlayer=false
print('PASS optional per-player setting')
-- These fights exceeded the old wall-clock deadline but fit the combat budget.
for _,size in ipairs({1,2,3,4}) do
 local mission=start(size)
 local waveBudget=size==1 and 119000 or 179000
 local began=t
 for wave=1,5 do
  assert(mission.wave==wave and not mission.pausedAt)
  t=t+waveBudget
  M.tick(mission)
  for _,guard in ipairs(mission.slots) do hp[guard.ent]=0 end
  M.tick(mission)
  t=t+250 M.tick(mission)
  assert(mission.live and mission.remaining==0)
  if wave<5 then
   local held=M.combatLeft(mission,t)
   assert(mission.nextAt-t==30000)
   t=t+29999 M.tick(mission)
   for i=1,size do
    local msg=sent[i].hud
    assert(msg.phase=='break' and msg.wave==wave and msg.ms==held and msg.delay==1 and msg.remaining==0)
   end
   t=t+1 M.tick(mission)
   for i=1,size do
    local msg=sent[i].hud
    assert(msg.phase=='combat' and msg.wave==wave+1 and msg.ms==held and msg.remaining==20)
   end
  end
 end
 t=t+501 M.tick(mission)
 assert(t-began>mission.duration*1000)
 assert(mission.win and mission.total==100 and mission.cleared==5 and mission.left==5)
 assert(amount==(size==1 and 100000 or 400000))
 print('PASS near-limit run',size,'elapsed combat',mission.elapsed,'remaining',mission.left)
end
for _,size in ipairs({1,4}) do
 local mission=start(size)
  M.tick(mission)
 for _,guard in ipairs(mission.slots) do hp[guard.ent]=0 end
 M.tick(mission) t=t+250 M.tick(mission)
 t=mission.nextAt M.tick(mission)
 t=mission.deadline M.tick(mission)
 assert(mission.reason==Text.time and mission.left==0 and amount==0)
 print('PASS true combat timeout after break',size)
end

-- First-wave transport failure must not consume either combat budget.
for _,size in ipairs({1,4}) do
 init()
 if size==1 then request('solo') else
  request('create')
  for i=2,size do invite(i) end
  request('ready') request('start')
 end
 local mission=assert(M.active)
 source=1 events[M.prefix..'ground'](mission.id,candidates())
 CreatePed=function()return 0 end
 t=mission.prep M.tick(mission)
 assert(mission.live and not mission.deadline and sent[1].hud.phase=='deploy')
 assert(sent[1].hud.remaining==0 and sent[1].hud.pending==20 and not sent[1].hud.running)
 t=t+12000
 CreatePed=create
 M.tick(mission)
 assert(mission.deadline==t+mission.duration*1000 and sent[1].hud.remaining==1)
 assert(sent[1].hud.ms==mission.duration*1000 and sent[1].hud.pending==19)
 M.finish(mission,Text.abandon)
 print('PASS slow deployment starts full clock',size)
end
local clock=os.time
Config.LocalTest=true
Config.ResetTestCooldownsOnRestart=true
for _,win in ipairs({true,false}) do
 local now=1000000
 os.time=function()return now end
 M.cd={}
 local run={list={{lead=true,key='lead'},{lead=false,key='member'}}}
 M.cool(run,win,{})
 assert(run.globalEnd==now+7200 and run.personalEnd==run.globalEnd)
 for _,elapsed in ipairs({7199,7200,7201}) do
  now=1000000+elapsed
  for _,key in ipairs({'*','lead','member'}) do assert(M.left(key)==math.max(0,7200-elapsed)) end
 end
end
os.time=clock
print('PASS simultaneous global, leader and member expiry on success and failure')
init()
Config.LocalTest=false
Config.RequiredPolice=1
local roster=GetResourceState
GetResourceState=function() return 'started' end
players[1].PlayerData.job={name='police',onduty=true}
players[2].PlayerData.job={name='police',onduty=false}
M.action(1,'solo')
assert(not M.active)
players[2].PlayerData.job.onduty=true
M.action(1,'solo')
assert(M.active and M.active.live)
M.finish(M.active,Text.abandon)
GetResourceState=roster
print('PASS optional police check excludes crew and off-duty officers')

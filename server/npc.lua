local M,C=MW,Config.Spawn
local function coord(v)
 if type(v)~='table' or type(v.x)~='number' or type(v.y)~='number' or type(v.z)~='number' then return end
 if math.abs(v.x)<20000 and math.abs(v.y)<20000 and math.abs(v.z)<3000 then return vector3(v.x,v.y,v.z) end
end
RegisterNetEvent(M.prefix..'ground',function(sid,points,refresh)
 local s=M.active
 if not s or not s.live or s.id~=sid or source~=s.list[1].id or (refresh or 0)~=s.wave or (s.wave>0 and not s.nextAt) or type(points)~='table' or #points>120 or #points==0 then return end
 if M.throttle(source,'ground',90) and not (#points>=Config.Waves.NPCPerWave and #(s.points or {})<Config.Waves.NPCPerWave) then return end
 local out={}
 for _,v in ipairs(points) do
  local pos=coord(v)
  local e=pos and Config.Entries[v.entry]
  local exit=e and coord(v.exit)
  if exit and #(pos-e.Center)<=(e.Radius or C.Radius)+0.1 and math.abs(pos.z-e.Center.z)<=C.MaxZ
   and math.abs(exit.z-pos.z)<=0.75 and math.abs(#(exit-pos)-C.ExitLength)<0.2 then
   local ok=true
   for _,b in ipairs(out) do if #(pos-b.pos)<C.Spacing-0.01 then ok=false break end end
   if ok then out[#out+1]={pos=pos,entry=v.entry,exit={x=exit.x,y=exit.y,z=exit.z}} end
  end
 end
 if s.wave>0 then
  if #out>=Config.Waves.NPCPerWave and #out>#(s.refreshed or {}) then s.refreshed=out end
 elseif #out>#(s.points or {}) then s.points=out end
end)
-- Local testing must not depend on a single leader's shape-test result.
-- Spread reserve slots around the entry centers, never over a checked point.
local function addReserves(groups,points)
 local prior={}
 for _,p in ipairs(points) do prior[#prior+1]=p.pos end
 local function offer(group,i,pos)
  for _,v in ipairs(prior) do if #(pos-v)<C.Spacing then return end end
  prior[#prior+1]=pos
  group[#group+1]={entry=i,pos=pos,reserve=true}
 end
 local step=C.Spacing+0.6
 for i,e in ipairs(Config.Entries) do
  local group=groups[i]
  local a=e.Center
  offer(group,i,a)
  for ring=1,2 do
   local radius=step*ring
   if radius<=(e.Radius or C.Radius) then
    for j=0,ring*5-1 do
     local angle=2*math.pi*j/(ring*5)
     offer(group,i,vector3(a.x+radius*math.cos(angle),a.y+radius*math.sin(angle),a.z))
    end
   end
  end
 end
end
function M.preparePoints(s)
 local points=s.points or {}
 local groups={}
 for i in ipairs(Config.Entries) do groups[i]={cursor=0} end
 for _,p in ipairs(points) do
  local group=groups[p.entry]
  group[#group+1]=p
 end
 -- Split lower-level guards between two checked approaches. Custom routes win.
 local lanes={}
 for _,id in ipairs(Config.Approaches or {}) do
  local group=groups[id]
  if group and group[1] and group[1].exit then lanes[#lanes+1]=group[1].exit end
 end
 local ordered={}
 for _,p in ipairs(points) do
  local e=Config.Entries[p.entry]
  if #lanes>0 and #(e.Route or {})==0 and p.pos.z<Config.Assault.Start.z-5 then
   ordered[#ordered+1]=p
  end
 end
 table.sort(ordered,function(a,b) return a.pos.x<b.pos.x end)
 for i,p in ipairs(ordered) do
  p.approach=lanes[math.ceil(i*#lanes/#ordered)]
 end
 s.entries=groups
 s.verified=#points
 local counts={}
 for i,e in ipairs(Config.Entries) do counts[i]=e.Name..'='..#groups[i] end
 print('[MW:ENTRIES] Checked points '..table.concat(counts,' '))
 if Config.LocalTest and C.LocalReserve and #points<Config.Waves.NPCPerWave then
  addReserves(groups,points)
  print(('[MW:RESERVE] Local deployment enabled after %d checked points.'):format(#points))
 end
 for _,group in ipairs(groups) do if #group>0 then return true end end
 return false
end
function M.deploymentFailed(s,reason)
 if not s.live then return end
 M.fault('SPAWN '..s.id..' wave '..s.wave,reason)
 s.deploymentError=true
 M.finish(s,Text.spawn..' '..reason)
end
local function vacant(s,pos,minimum)
 for _,p in ipairs(s.list) do
  if p.status=='Alive' and #(M.pos(p.id)-pos)<minimum then return false end
 end
 for _,n in pairs(s.slots) do
  if not n.dead and not n.waiting then
   if n.origin and #(n.origin-pos)<C.Spacing and GetGameTimer()-(n.placed or n.born)<2000 then return false end
   if M.exists(n) and #(GetEntityCoords(n.ent)-pos)<C.Spacing then return false end
  end
 end
 return true
end
-- Rotate the assigned approach each wave. Prefer another entry for a stuck guard.
local function pick(s,first,avoid)
 local order,used={},{}
 for _,guard in pairs(s.slots) do
  if guard.point and not guard.dead then
   local entry=guard.point.entry
   used[entry]=(used[entry] or 0)+1
  end
 end
 for i=1,#s.entries do order[i]=i end
 table.sort(order,function(a,b)
  if not avoid and (used[a] or 0)~=(used[b] or 0) then return (used[a] or 0)<(used[b] or 0) end
  return (a-first)%#s.entries<(b-first)%#s.entries
 end)
 for tier=1,2 do
  for _,index in ipairs(order) do
   local group=s.entries[index]
   for _=1,#group do
    group.cursor=group.cursor%#group+1
    local pt=group[group.cursor]
    if (pt.reserve==true)==(tier==2) and (not avoid or #(pt.pos-avoid)>5.0)
     and vacant(s,pt.pos,avoid and C.RelocateDistance or C.SafeDistance) then
     return pt
    end
   end
  end
 end
end
local function state(n)
 return {sid=n.session,w=n.wave,size=n.size,slot=n.slot,gun=n.gun,reserve=n.point.reserve,entry=n.point.entry,exit=n.point.exit,approach=n.point.approach,revision=n.revision}
end
-- An owner may report a blocked guard, but never supplies a destination.
RegisterNetEvent(M.prefix..'blocked',function(sid,net,wave)
 local s=M.active
 local id=source
 if not s or not s.live or sid~=s.id or wave~=s.wave or type(net)~='number' then return end
 local player=s.by[id]
 local n=s.net[net]
 if not player or player.status~='Alive' or not n or n.dead or n.zero or n.pending or s.slots[n.slot]~=n then return end
 if not M.exists(n) or NetworkGetEntityOwner(n.ent)~=id or GetEntityHealth(n.ent)<=0 then return end
 local now=GetGameTimer()
 if now-(n.lastMove or n.born)<C.BlockedMs or (n.hit and now-n.hit.t<C.RecentHitMs) then return end
 if now-(n.checkedAt or n.born)<3000 then return end
 n.checkedAt=now
 local current=GetEntityCoords(n.ent)
 if #(current-n.pos)>C.MoveThreshold then return end
 for _,p in ipairs(s.list) do
  if p.status=='Alive' and #(M.pos(p.id)-current)<C.SafeDistance then return end
 end
 local pt=pick(s,n.point.entry%#s.entries+1,current)
 if not pt then return end
 -- Keep the same server entity, weapon, damage and slot. No kill registration.
 SetEntityCoords(n.ent,pt.pos.x,pt.pos.y,pt.pos.z+0.15,false,false,false,false)
 n.point=pt
 n.pos=pt.pos
 n.origin=pt.pos
 n.placed=now
 n.lastMove=now
 n.revision=n.revision+1
 Entity(n.ent).state:set('rcMWArrived',false,true)
 Entity(n.ent).state:set('rcMWGuard',state(n),true)
 if Config.LocalTest or Config.Debug then
  print(('[MW:UNSTUCK] wave=%d slot=%d entry=%s'):format(s.wave,n.slot,Config.Entries[pt.entry].Name))
 end
end)

local function register(s,i,pt,model,limit)
 local pos=pt.pos
 local ent=CreatePed(4,model,pos.x,pos.y,pos.z+0.15,Config.Entries[pt.entry].Heading or 0.0,true,true)
 if not ent or ent<=0 then return false,'CreatePed returned no handle' end
 local n={ent=ent,model=model,wave=s.wave,session=s.id,slot=i,pos=pos,origin=pos,pending=true}
 n.point=pt
 n.gun=Config.NPCWeapons[math.random(#Config.NPCWeapons)]
 n.size=#s.list
 n.revision=0
 s.entities[#s.entities+1]=n
 local untilAt=math.min(limit,GetGameTimer()+C.RegisterTimeoutMs)
 while not DoesEntityExist(ent) and s.live and GetGameTimer()<untilAt do Wait(25) end
 if not s.live then return false,'session ended' end
 if not DoesEntityExist(ent) then return false,'entity registration timed out' end
 SetEntityRoutingBucket(ent,Config.Bucket)
 if SetEntityOrphanMode then SetEntityOrphanMode(ent,2) end
 repeat
  if not s.live or not DoesEntityExist(ent) then return false,'guard lost during setup' end
  local net=NetworkGetNetworkIdFromEntity(ent)
  if net and net>0 and GetEntityRoutingBucket(ent)==Config.Bucket then
   n.net=net
   n.pending=nil
   n.born=GetGameTimer()
   s.net[net]=n
   s.slots[i]=n
   Entity(ent).state:set('rcMWGuard',state(n),true)
   return true
  end
  Wait(25)
 until GetGameTimer()>=untilAt
 return false,'OneSync network ID or bucket timed out'
end
function M.spawn(s,i,t,repair)
 local limit=s.deployLimit or (GetGameTimer()+C.DeployTimeoutMs)
 local err='no safe unoccupied point'
 local budget=repair and 1 or C.Retries
 for try=1,budget do
  if not s.live or GetGameTimer()>=limit then return false,err end
  local pt=pick(s,(i+s.wave+try-3)%#s.entries+1)
  if not pt then return false,'no safe unoccupied point' end
  local model=joaat(Config.NPCModels[math.random(#Config.NPCModels)])
  local idx=#s.entities
  local called,ok,reason=pcall(register,s,i,pt,model,limit)
  if called and ok then M.guardReady(s,GetGameTimer()) return true end
  if not s.live then return false,'session ended' end
  err=called and reason or 'CreatePed or setup native failed'
  if not called then M.fault('guard native',ok) end
  if #s.entities>idx then
   local n=s.entities[#s.entities]
   if n.net then s.net[n.net]=nil end
   if s.slots[i]==n then s.slots[i]=nil end
   M.delete(n)
   if DoesEntityExist(n.ent) then return false,err end
  end
  if try<budget then Wait(75) end
 end
 return false,err
end
-- A slot can be waiting, alive or confirmed dead. Only a confirmed death
-- changes the wave counter. Failed registrations retry on later server ticks.
function M.queueGuard(s,i,t,reason,tries)
 if not s.live then return end
 tries=tries or 1
 local backoff=math.min(C.MaxRepairDelayMs,C.RepairDelayMs*tries)
 s.slots[i]={waiting=true,retryAt=t+backoff,tries=tries}
 if not s.lastRepairLog or t-s.lastRepairLog>=5000 then
  print(('[MW:RECOVERY] wave=%d slot=%d retry=%d %s'):format(s.wave,i,tries,reason))
  s.lastRepairLog=t
 end
end

local function retire(s,i,n,t)
 -- Do not duplicate a guard that merely migrated owners or buckets.
 if n.ent and DoesEntityExist(n.ent) and NetworkGetNetworkIdFromEntity(n.ent)==n.net
   and (GetEntityModel(n.ent) & 0xffffffff)==(n.model & 0xffffffff) then
  if GetEntityRoutingBucket(n.ent)~=Config.Bucket then
   SetEntityRoutingBucket(n.ent,Config.Bucket)
   n.missing=nil
   return
  end
  M.delete(n)
  if DoesEntityExist(n.ent) then return end
 end
 n.deleted=true
 if s.net[n.net]==n then s.net[n.net]=nil end
 s.slots[i]={waiting=true,retryAt=t,tries=0}
end

function M.scan(s,t)
 local replace
 for i=1,Config.Waves.NPCPerWave do
  local n=s.slots[i]
  if not n then
   M.queueGuard(s,i,t,'unassigned slot')
  elseif n.dead then
   if Config.Waves.RemoveDeadNPCs and t-n.dead>=Config.Cleanup.DeadNPCDelay*1000 then M.delete(n) end
  elseif not n.waiting then
   if not M.exists(n) then
    n.missing=n.missing or t
    if t-n.missing>=C.MissingGraceMs then retire(s,i,n,t) end
   else
    n.missing=nil
    local hp=GetEntityHealth(n.ent)
    if hp<=0 then
     n.zero=n.zero or math.max(n.born,t-100)
     if t-n.zero>=200 and (n.hp or n.hit) then M.count(s,n,t)
     elseif t-n.zero>3000 then retire(s,i,n,t) end
    else
     n.zero=nil
     n.hp=hp
     local pos=GetEntityCoords(n.ent)
     if #(pos-n.pos)>C.MoveThreshold then n.pos=pos n.lastMove=t end
     local outside=#(pos-Config.HeistLocation)>Config.HeistRadius+15 or pos.z<Config.NPCSpawnLocation.z-5
     if outside then
      n.outside=n.outside or t
      if t-n.outside>=3000 then retire(s,i,n,t) end
     else n.outside=nil end
    end
   end
  end
  local current=s.slots[i]
  if current and current.waiting and current.retryAt<=t and not replace then replace=i end
 end
 M.syncCombat(s,t)
 if replace and s.live then
  local slot=s.slots[replace]
  local ok,reason=M.spawn(s,replace,t,true)
  if not ok then M.queueGuard(s,replace,GetGameTimer(),reason,slot.tries+1) end
 end
end

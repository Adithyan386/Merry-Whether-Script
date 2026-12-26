local R=RC
-- Only the current OneSync owner aligns a reserve guard, once per placement.
local function alignReserve(p,d)
 if not d.reserve or not Config.LocalTest then return end
 local bag=Entity(p).state
 if bag.rcMWAligned==d.revision then return end
 local a=GetEntityCoords(p)
 local center=Config.Entries[d.entry].Center
 local function safe(x,y)
  local ok,v=GetSafeCoordForPed(x,y,center.z+0.45,true,0)
  if not ok or ok==0 or not v or math.abs(v.z-center.z)>Config.Spawn.MaxZ then return end
  if (v.x-a.x)^2+(v.y-a.y)^2>36 then return end
  local busy=IsPositionOccupied(v.x,v.y,v.z+1.0,0.75,false,true,true,false,false,p,false)
  if busy==true or busy==1 then return end
  for _,id in ipairs(R.targets) do
   local idx=GetPlayerFromServerId(id)
   if idx~=-1 and #(GetEntityCoords(GetPlayerPed(idx))-v)<Config.Spawn.SafeDistance then return end
  end
  return v
 end
 local v=safe(a.x,a.y)
 for j=1,6 do
  if v then break end
  local angle=j*math.pi/3
  v=safe(a.x+2.6*math.cos(angle),a.y+2.6*math.sin(angle))
 end
 if v and #(v-a)>0.45 then
  SetEntityCoordsNoOffset(p,v.x,v.y,v.z+0.12,false,false,false)
 end
 bag:set('rcMWAligned',d.revision,true)
end

local function setup(p,d)
 local base=Config.Difficulty[d.size]
 local k=Config.Waves.DynamicDifficulty and d.w-1 or 0
 local mod=Config.Scale
 local function scaled(key) return math.min(mod['Max'..key],base[key]+k*mod[key]) end
 SetPedRelationshipGroupHash(p,R.group)
 SetCanAttackFriendly(p,false,false)
 SetBlockingOfNonTemporaryEvents(p,true)
 SetPedDropsWeaponsWhenDead(p,false)
 SetPedCanRagdoll(p,true)
 SetPedFleeAttributes(p,0,false)
 SetPedCombatAttributes(p,0,d.slot%4==0)
 SetPedCombatAttributes(p,4,true)
 SetPedCombatAttributes(p,21,true)
 SetPedCombatAttributes(p,52,true)
 SetPedCombatAttributes(p,58,true)
 SetPedAlertness(p,3)
 SetPedShootRate(p,Config.Assault.FireRate)
 SetPedAsEnemy(p,true)
 SetPedCombatAttributes(p,5,true)
 SetPedCombatAttributes(p,42,true)
 SetPedCombatAttributes(p,1,false)
 SetPedCombatAttributes(p,13,true)
 SetPedCombatAttributes(p,46,true)
 SetPedCombatMovement(p,Config.Assault.CombatMovement)
 SetPedCombatRange(p,Config.Assault.CombatRange)
 SetPedCombatAbility(p,base.CombatAbility)
 SetPedAccuracy(p,math.min(mod.MaxAccuracy,scaled('Accuracy')+Config.Assault.AccuracyBonus))
 SetPedSeeingRange(p,Config.HeistRadius*Config.Assault.VisionMultiplier)
 SetPedHearingRange(p,Config.HeistRadius)
 local hp=100+scaled('Health') -- 100 base plus usable HP
 SetPedMaxHealth(p,hp)
 if (d.revision or 0)==0 and not Entity(p).state.rcMWInit then
  SetEntityHealth(p,hp)
  SetPedArmour(p,scaled('Armour'))
  Entity(p).state:set('rcMWInit',true,true)
 end
 if not HasPedGotWeapon(p,joaat(d.gun),false) then GiveWeaponToPed(p,joaat(d.gun),Config.Assault.Ammo,false,true) end
 SetPedInfiniteAmmo(p,Config.Assault.InfiniteAmmo,joaat(d.gun))
end
local A=Config.Assault

-- Resolve each player once per AI pass. Immediate state updates resolve fresh targets.
local function targets()
 local out={}
 for i,id in ipairs(R.targets) do
  local player=GetPlayerFromServerId(id)
  if player~=-1 then
   local ped=GetPlayerPed(player)
   if ped~=0 and DoesEntityExist(ped) and not IsEntityDead(ped) then
    out[#out+1]={index=i,ped=ped,pos=GetEntityCoords(ped)}
   end
  end
 end
 return out
end
local function chooseTarget(d,origin,list)
 local best,score
 for _,row in ipairs(list or targets()) do
  local dist=#(row.pos-origin)
  if (d.slot-1)%#R.targets==row.index-1 then dist=dist*A.TargetWeight end
  if not score or dist<score then best,score=row,dist end
 end
 if best then return best.ped,best.pos end
end

local function update(p,d,list)
 if not NetworkHasControlOfEntity(p) then R.guards[p]=nil return end
 local now=GetGameTimer()
 local origin=GetEntityCoords(p)
 local rec=R.guards[p]
 if not rec or rec.data~=d.slot or rec.wave~=d.w or rec.net~=PedToNet(p) or rec.revision~=d.revision then
  if d.reserve then
   local aligned,why=pcall(alignReserve,p,d)
   if not aligned and Config.Debug then print('[MW:ALIGN] '..tostring(why)) end
  end
  setup(p,d)
  local route={}
  if d.exit then route[1]=vector3(d.exit.x,d.exit.y,d.exit.z) end
  local entry=Config.Entries[d.entry]
  if d.approach then route[#route+1]=vector3(d.approach.x,d.approach.y,d.approach.z) end
  if entry then for _,point in ipairs(entry.Route or {}) do route[#route+1]=point end end
  for _,point in ipairs(A.Route) do route[#route+1]=point end
  rec={revision=d.revision,route=route,blockedAt=now,data=d.slot,wave=d.w,net=PedToNet(p),waypoint=1,pos=origin,moved=now,issued=0,stalls=0,
       arrived=Entity(p).state.rcMWArrived==true}
  R.guards[p]=rec
 end
 local target,enemy=chooseTarget(d,origin,list)
 if not target then
  if rec.target then ClearPedTasks(p) rec.target=nil rec.mode=nil end
  return
 end
 local distance=#(enemy-origin)
 local visible=HasEntityClearLosToEntity(p,target,17)
 if not rec.arrived and #(origin-A.Start)<=A.ArrivalRadius then
  rec.arrived=true
  Entity(p).state:set('rcMWArrived',true,true)
 end
 while rec.route[rec.waypoint] and #(origin-rec.route[rec.waypoint])<A.WaypointRadius do
  rec.waypoint=rec.waypoint+1
 end
 if #(origin-rec.pos)>Config.Spawn.MoveThreshold then
  rec.pos=origin rec.moved=now rec.stalls=0 rec.blockedAt=now
 end
 local shooting=IsPedShooting(p)
 if shooting or (visible and IsPedInCombat(p,target) and rec.stalls<2) or IsPedRagdoll(p) or IsPedInCover(p,false) then
  rec.blockedAt=now
 elseif now-rec.blockedAt>=Config.Spawn.BlockedMs and now-(rec.reported or -10000)>Config.Spawn.ReportMs then
  rec.reported=now
  R.emit('blocked',d.sid,rec.net,d.w)
 end
 local stalled=now-rec.moved>=A.StalledMs and not shooting
 if stalled then
  rec.moved=now rec.stalls=rec.stalls+1
  if rec.stalls==2 and rec.route[rec.waypoint] then rec.waypoint=rec.waypoint+1 end
 end
 local goal=rec.arrived and enemy or rec.route[rec.waypoint] or A.Start
 local mode
 if visible and (distance<=A.CloseRange or rec.arrived) then
  mode='combat'
 elseif visible then
  mode='advance'
 else
  mode='rush'
 end
 local changed=rec.target~=target or rec.mode~=mode or rec.step~=rec.waypoint
 local due=now-rec.issued>=A.RetaskMs
 if not changed and not stalled then
  if mode=='combat' then
   if IsPedInCombat(p,target) or now-rec.issued<1500 then return end
  elseif not due then return end
 end
 rec.target=target rec.issued=now rec.mode=mode rec.step=rec.waypoint
 if mode=='combat' or (stalled and rec.stalls%2==1) then
  -- Combat AI can use cover, ladders and alternate paths when a direct route fails.
  TaskCombatPed(p,target,0,16)
 elseif mode=='advance' and TaskGoToCoordWhileAimingAtEntity then
  TaskGoToCoordWhileAimingAtEntity(p,goal.x,goal.y,goal.z,target,A.RunSpeed,true,1.5,2.0,true,0,true,
   joaat(A.FiringPattern),A.RetaskMs+1000)
 else
  TaskFollowNavMeshToCoord(p,goal.x,goal.y,goal.z,A.RunSpeed,A.RetaskMs+1500,1.5,0,0.0)
 end
 SetPedKeepTask(p,true)
end
local lastError
local function drive(p,d,list)
 local ok,err=pcall(update,p,d,list)
 if not ok then
  if not lastError or GetGameTimer()-lastError>5000 then
   lastError=GetGameTimer()
   print('[MW:AI] '..tostring(err))
  end
  if NetworkHasControlOfEntity(p) then
   local target=chooseTarget(d,GetEntityCoords(p))
   if target then TaskCombatPed(p,target,0,16) end
  end
 end
end
-- Track streamed guards, including ones owned by other clients during migration.
-- Reconcile periodically for state changes delivered before the entity exists.
local function track(p,d)
 R.tracked=R.tracked or {}
 R.tracked[p]=d
end
AddStateBagChangeHandler('rcMWGuard',nil,function(bag,_,value)
 if not R.sid then return end
 local p=GetEntityFromStateBagName(bag)
 if p==0 then return end
 if not value or value.sid~=R.sid then
  track(p,nil)
  R.guards[p]=nil
 elseif DoesEntityExist(p) and not IsEntityDead(p) then
  track(p,value)
  drive(p,value)
 end
end)
CreateThread(function()
 while true do
  Wait(R.sid and A.UpdateMs or 1000)
  if R.sid then
   local now=GetGameTimer()
   if not R.nextScan or now>=R.nextScan then
    R.nextScan=now+A.ScanMs
    for _,p in ipairs(GetGamePool('CPed')) do
     if not IsPedAPlayer(p) and NetworkGetEntityIsNetworked(p) and not IsEntityDead(p) then
      local d=Entity(p).state.rcMWGuard
      if d and d.sid==R.sid then track(p,d) end
     end
    end
   end
   local list
   for p,known in pairs(R.tracked or {}) do
    local d=DoesEntityExist(p) and not IsEntityDead(p) and NetworkGetEntityIsNetworked(p)
     and Entity(p).state.rcMWGuard
    if not d or d.sid~=R.sid or d.slot~=known.slot or d.w~=known.w then
     R.tracked[p]=nil
     R.guards[p]=nil
    elseif NetworkHasControlOfEntity(p) then
     list=list or targets()
     drive(p,d,list)
    else
     R.guards[p]=nil
    end
   end
  end
 end
end)

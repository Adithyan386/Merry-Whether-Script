local time,submitted,workers=0,{},{}
local mt={__len=function(v)return math.sqrt(v.x^2+v.y^2+v.z^2) end,
 __sub=function(a,b)return vector3(a.x-b.x,a.y-b.y,a.z-b.z)end}
function vector3(x,y,z)return setmetatable({x=x,y=y,z=z},mt)end
vector4=vector3
function GetGameTimer()return time end
dofile('config.lua')
local origin=Config.NPCSpawnLocation
local visible=false
local owner=true
local event,task,rate,movement
local state={set=function(self,key,v) self[key]=v end}
RC={sid='a',guards={},targets={1,2},group=42}
function AddStateBagChangeHandler(_,_,cb)event=cb end
local worker
function CreateThread(fn)worker=fn end
function GetEntityFromStateBagName()return 40 end
function IsEntityDead()return false end
function DoesEntityExist()return true end
function NetworkHasControlOfEntity()return owner end
function GetEntityCoords(p)
 if p==40 then return origin end
 if p==1 then return Config.HeistLocation end
 return vector3(570,-3121,18)
end
function GetPlayerFromServerId(id)return id end
function GetPlayerPed(id)return id end
function Entity()return {state=state}end
function HasPedGotWeapon()return false end
function HasEntityClearLosToEntity()return visible end
local reports,shooting,cover=0,false,false
function RC.emit(k,sid,net,wave)
 assert(k=='blocked' and sid=='a' and net==42 and wave==1)
 reports=reports+1
end
function IsPedShooting()return shooting end
function IsPedInCover()return cover end
function IsPedRagdoll()return false end
function IsPedInCombat()return true end
function PedToNet()return 42 end
function joaat()return 3 end
function SetPedShootRate(_,r)rate=r end
function SetPedCombatMovement(_,m)movement=m end
for n in string.gmatch([[
 SetPedRelationshipGroupHash SetCanAttackFriendly SetBlockingOfNonTemporaryEvents SetPedDropsWeaponsWhenDead
 SetPedCanRagdoll SetPedFleeAttributes SetPedCombatAttributes SetPedAlertness SetPedAsEnemy SetPedCombatRange
 SetPedCombatAbility SetPedAccuracy SetPedSeeingRange SetPedHearingRange SetPedMaxHealth SetEntityHealth
 SetPedArmour GiveWeaponToPed SetPedInfiniteAmmo SetPedKeepTask
]],'%S+')do _G[n]=function()end end
function TaskCombatPed(p,target) task={'combat',target} end
function TaskFollowNavMeshToCoord(p,x,y,z)task={'rush',x,y,z}end
function TaskGoToCoordWhileAimingAtEntity(p,x,y,z,target,speed,shoot)task={'advance',target,shoot}end
function ClearPedTasks()task={'clear'}end
dofile('client/npc.lua')
local function update()
 task=nil
 event('',nil,{sid='a',slot=1,w=1,size=1,gun='WEAPON_SMG'})
end
update()
local a=Config.HeistLocation
assert(task[1]=='rush' and task[2]==a.x and task[3]==a.y and task[4]==a.z)
assert(movement==3 and rate==850)
time=350 update() assert(not task)
visible=true update() assert(task[1]=='advance' and task[2]==1 and task[3])
origin=a time=2500 update() assert(task[1]=='combat' and task[2]==1)
RC.targets={2} update() assert(task[1]=='combat' and task[2]==2)
owner=false update() assert(not task)
owner=true update() assert(task[1]=='combat' and task[2]==2)
RC.targets={} update() assert(task[1]=='clear')
print('PASS rush start coordinates, advance firing, close combat, retarget, owner handoff and disengage')
RC.targets={1}
RC.guards={}
state.rcMWArrived=false
origin=Config.NPCSpawnLocation
visible=false
local function approach()
 event('',nil,{sid='a',slot=1,w=1,size=1,gun='WEAPON_SMG',entry=1,revision=0,
  exit={x=origin.x+3.5,y=origin.y,z=origin.z}})
end
approach()
assert(task[1]=='rush' and task[2]==origin.x+3.5)
cover=true time=time+13000 approach() assert(reports==0)
cover=false shooting=true time=time+13000 approach() assert(reports==0)
shooting=false time=time+13000 approach() assert(reports==1)
print('PASS exit routing and blocked-only reports, excluding cover and firing')
local snaps=0
function GetSafeCoordForPed(x,y,z)return true,vector3(x+0.7,y,6.07)end
function IsPositionOccupied()return false end
function SetEntityCoordsNoOffset(p,x,y,z)
 assert(p==40)
 snaps=snaps+1
end
local reserve={sid='a',slot=1,w=2,size=1,gun='WEAPON_SMG',entry=1,revision=0,reserve=true}
event('',nil,reserve)
RC.guards={}
event('',nil,reserve)
assert(snaps==0)
print('PASS public mode skips unchecked reserve alignment')
local hp,arm,acc
function SetEntityHealth(_,v) hp=v end
function SetPedArmour(_,v) arm=v end
function SetPedAccuracy(_,v) acc=v end
for size=1,4 do for w=1,5 do
 state.rcMWInit=nil
 hp,arm,acc=nil,nil,nil
 RC.guards={}
 local info={sid='a',slot=1,w=w,size=size,gun='WEAPON_SMG',entry=1,revision=0,approach={x=547,y=-3141,z=17}}
 event('',nil,info)
 assert(hp==200 and arm==200 and acc==100)
 assert(task[1]=='rush' and task[2]==547)
 hp,arm,acc=nil,nil,nil
 info.revision=1
 event('',nil,info)
 assert(hp==nil and arm==nil and acc==100)
end end
print('PASS 100 usable HP, 200 armour, 100 accuracy for all sizes and waves, route and relocation')

-- Exercise the actual periodic worker with simulated OneSync state.
local scans,lookups=0,0
local pool,states={},{}
for i=1,20 do
 local ped=i+39
 pool[i]=ped
 states[ped]={rcMWInit=true,rcMWGuard={sid='a',slot=i,w=3,size=4,gun='WEAPON_SMG',entry=1,revision=0}}
end
function Entity(p)return {state=states[p]} end
function GetGamePool()scans=scans+1 return pool end
function IsPedAPlayer()return false end
function NetworkGetEntityIsNetworked()return true end
function GetPlayerFromServerId(id)lookups=lookups+1 return id end
function Wait(ms)coroutine.yield(ms)end
function GetEntityCoords(p)if p>=40 then return origin end return a end
RC.targets={1,2,3,4}
RC.tracked={} RC.guards={}
local thread=coroutine.create(worker)
local function step()
 local ok,ms=coroutine.resume(thread)
 assert(ok,ms)
 time=time+ms
end
step()
for i=1,8 do step() end
assert(scans==1 and lookups==32 and RC.guards[59])
owner=false step()
assert(not next(RC.guards) and scans==2 and lookups==32)
owner=true step()
assert(RC.guards[40] and lookups==36)
states[40].rcMWGuard=nil
step()
assert(not RC.guards[40] and not RC.tracked[40])
RC.sid=nil
step()
assert(scans==2)
print('PASS 20 guards, shared target lookups, ownership changes, stale handle removal and idle')

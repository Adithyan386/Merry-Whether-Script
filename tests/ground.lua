local time,submitted,workers=0,{},{}
local mt={__len=function(v)return math.sqrt(v.x^2+v.y^2+v.z^2) end,
 __sub=function(a,b)return vector3(a.x-b.x,a.y-b.y,a.z-b.z)end}
function vector3(x,y,z)return setmetatable({x=x,y=y,z=z},mt)end
vector4=vector3
function GetGameTimer()return time end
function Wait(ms)time=time+math.max(ms,34) end
function RequestCollisionAtCoord()end
function GetGroundZFor_3dCoord()return true,6.0693 end
function GetSafeCoordForPed()return false,nil end
function IsPositionOccupied()return false end
function StartShapeTestCapsule()return 1 end
function PlayerPedId()return 1 end
function GetShapeTestResult()return 2,false end
function CreateThread(f)workers[#workers+1]=f end
function AddRelationshipGroup()end
function SetRelationshipBetweenGroups()end
function joaat()return 3 end
RC={reset=function()end,on=function(k,fn)RC[k]=fn end,
 emit=function(k,sid,points)
  assert(k=='ground' and sid=='solo')
  submitted[#submitted+1]={n=#points,t=time,points=points}
 end}
dofile('config.lua')
dofile('client/combat.lua')
RC.begin({sid='solo',lead=true})
workers[2]()
local enough
for _,entry in ipairs(submitted) do
 if entry.n>=20 then enough=entry.t break end
end
assert(enough and enough<Config.PreparationTime*1000)
print('PASS simulated 30 FPS with unavailable navmesh, first 20 ground points by '..enough..'ms')
-- Block the eastern sector with simulated wall collisions.
local traces={}
function StartShapeTestCapsule(x,y,z,ex,ey,ez)
 traces[#traces+1]=x>570 or ex>570
 return #traces
end
function GetShapeTestResult(handle)return 2,traces[handle] end
workers={} submitted={} time=0
RC.begin({sid='solo',lead=true})
workers[2]()
local last=assert(submitted[#submitted])
assert(last.n>=20)
for _,pt in ipairs(last.points) do
 assert(pt.x<=570 and pt.exit.x<=570)
end
print('PASS wall and blocked exit rejection')
function GetGroundZFor_3dCoord(x,y,z) return true,z-2.25 end
function StartShapeTestCapsule(x,y,z,ex,ey,ez,r,mask) assert(mask==31) return 1 end
function GetShapeTestResult()return 2,false end
workers={} submitted={} time=0
RC.begin({sid='solo',lead=true})
workers[2]()
local seen={}
for _,pt in ipairs(submitted[#submitted].points) do
 local a=Config.Entries[pt.entry].Center
 if #(a-vector3(pt.x,pt.y,pt.z))<0.01 then seen[pt.entry]=true end
end
for i=6,9 do assert(seen[i]) end
print('PASS all four elevated center positions on supported surfaces')
source=65535
RC.deployed='solo'
function IsPositionOccupied(x) return x>585 end
RC.rescan({sid='solo',waitMs=10,wave=1})
workers[4]()
for _,pt in ipairs(submitted[#submitted].points) do assert(pt.x<=585) end
print('PASS inter-wave scan rejects new obstructions')

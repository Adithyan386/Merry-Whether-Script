local R,C=RC,Config.Spawn
local function ground(sid,refresh)
 local points,coords,counts={},{},{}
 local last,lastAt=0,0
 local function submit()
  if R.sid==sid and #points>last then
   R.emit('ground',sid,points,refresh or 0)
   last,lastAt=#points,GetGameTimer()
  end
 end
 -- Collect both corridor tests in the same frame. Each completed handle is read once.
 local function clear(...)
  local pending={...}
  local left=#pending
  for _=1,8 do
   if R.sid~=sid then return false end
   for i=1,select('#',...) do
    local handle=pending[i]
    if handle then
     local state,hit=GetShapeTestResult(handle)
     if state==2 then
      if hit~=false and hit~=0 then return false end
      pending[i]=false
      left=left-1
     elseif state~=1 then return false end
    end
   end
   if left==0 then return true end
   Wait(0)
  end
  return false
 end
 local function floor(x,y,a)
  local ok,z=GetGroundZFor_3dCoord(x,y,a.z+C.MaxZ+0.45,false)
  if ok and ok~=0 and z and math.abs(z-a.z)<=C.MaxZ then return z end
  local nav,node=GetSafeCoordForPed(x,y,a.z+0.4,true,0)
  if nav and nav~=0 and node and math.abs(node.z-a.z)<=C.MaxZ and
    (node.x-x)^2+(node.y-y)^2<1.0 then return node.z end
 end
 local function candidate(x,y,index)
  local a=Config.Entries[index].Center
  local z=floor(x,y,a)
  if not z then return end
  -- Reject ledges where the center is supported but the footprint is not.
  local function supported(x,y,z)
   for _,d in ipairs({{C.ProbeRadius,0},{-C.ProbeRadius,0},{0,C.ProbeRadius},{0,-C.ProbeRadius}}) do
    local h=floor(x+d[1],y+d[2],a)
    if not h or math.abs(h-z)>C.LedgeTolerance then return false end
   end
   return true
  end
  local nav,safe=GetSafeCoordForPed(x,y,z+0.35,true,0)
  if (x~=a.x or y~=a.y) and nav and nav~=0 and safe and #(safe-vector3(x,y,z))<1.5 then
   local nz=floor(safe.x,safe.y,a)
   if nz then x,y,z=safe.x,safe.y,nz end
  end
  local v=vector3(x,y,z)
  if #(v-a)>(Config.Entries[index].Radius or C.Radius) then return end
  for _,p in ipairs(coords) do if #(v-p)<C.Spacing then return end end
  if not supported(x,y,z) then return end
  local occupied=IsPositionOccupied(x,y,z+1.0,0.75,false,true,true,false,false,0,false)
  if occupied==true or occupied==1 then return end
  -- Check clearance at the feet, shoulders and head, with world and props included.
  if not clear(StartShapeTestCapsule(x,y,z+0.7,x,y,z+1.62,C.Clearance,31,PlayerPedId(),7)) then return end
  local dest=(Config.Entries[index].Route or {})[1] or (Config.Assault.Route or {})[1] or Config.Assault.Start
  local angle=math.atan(dest.y-y,dest.x-x)
  for _,offset in ipairs({0,0.95,-0.95}) do
   local ex=x+math.cos(angle+offset)*C.ExitLength
   local ey=y+math.sin(angle+offset)*C.ExitLength
   local ez=floor(ex,ey,a)
   local mid=floor((x+ex)/2,(y+ey)/2,a)
   if ez and mid and math.abs(mid-z)<0.6 and math.abs(ez-z)<0.7 then
    -- An empty spot in a corner must also have a clear walk-out corridor.
    local low=StartShapeTestCapsule(x,y,z+0.68,ex,ey,ez+0.68,0.40,31,PlayerPedId(),7)
    local high=StartShapeTestCapsule(x,y,z+1.5,ex,ey,ez+1.5,0.40,31,PlayerPedId(),7)
    if clear(low,high) then
     coords[#coords+1]=v
     points[#points+1]={x=x,y=y,z=z,entry=index,exit={x=ex,y=ey,z=ez}}
     counts[index]=counts[index]+1
     return
    end
   end
  end
 end
 local total=#Config.Entries
 for i,e in ipairs(Config.Entries) do
  counts[i]=0
  RequestCollisionAtCoord(e.Center.x,e.Center.y,e.Center.z)
 end
 Wait(300)
 local grace=(Config.LocalTest and C.LocalReserve) and 0 or C.ProbeGraceMs
 local endAt=GetGameTimer()+Config.PreparationTime*1000+grace-650
 local goal=math.min(100,Config.Waves.NPCPerWave*3)
 for i=0,1600 do
  if R.sid~=sid or GetGameTimer()>=endAt or (not refresh and R.deployed==sid) then break end
  if GetGameTimer()>=endAt-grace and #points>=Config.Waves.NPCPerWave then break end
  local index=i%total+1
  local a=Config.Entries[index].Center
  local j=math.floor(i/total)
  local angle=j*2.39996323+index*1.570796
  local r=(Config.Entries[index].Radius or C.Radius)*math.sqrt((j*37%127)/127)
  if counts[index]<math.ceil(goal/total) or j>70 then
   candidate(a.x+math.cos(angle)*r,a.y+math.sin(angle)*r,index)
  end
  if #points>=goal then break end
  if (#points>=Config.Waves.NPCPerWave and last<Config.Waves.NPCPerWave) or GetGameTimer()-lastAt>=550 then submit() end
  if i%16==15 then Wait(0) end
 end
 submit()
 if Config.LocalTest or Config.Debug then print(('[MW:GROUND] %d checked points by entry: %s'):format(last,table.concat(counts,'/'))) end
end
R.on('rescan',function(d)
 if source~=65535 or R.sid~=d.sid then return end
 CreateThread(function()
  Wait(d.waitMs)
  if R.sid==d.sid then ground(d.sid,d.wave) end
 end)
end)
local function preload(sid)
 local models={}
 for _,name in ipairs(Config.NPCModels) do
  local model=joaat(name)
  if IsModelInCdimage(model) and IsModelAPed(model) then
   RequestModel(model)
   models[#models+1]=model
  end
 end
 while R.sid==sid do Wait(500) end
 for _,model in ipairs(models) do SetModelAsNoLongerNeeded(model) end
end
R.on('begin',function(d)
 R.reset()
 R.sid=d.sid
 R.lastSid=d.sid
 AddRelationshipGroup('RC_MW_GUARDS')
 R.group=joaat('RC_MW_GUARDS')
 SetRelationshipBetweenGroups(0,R.group,R.group)
 SetRelationshipBetweenGroups(5,R.group,joaat("PLAYER"))
 CreateThread(function() preload(d.sid) end)
 if d.lead then CreateThread(function()
  local ok,err=pcall(ground,d.sid)
  if not ok then print('[MW:GROUND] '..tostring(err)) end
 end) end
 CreateThread(function()
  while R.sid==d.sid do
   if R.dead() then R.ui('reset') R.emit('down',d.sid) end
   Wait(Config.Performance.DeathCheckMs)
  end
 end)
end)

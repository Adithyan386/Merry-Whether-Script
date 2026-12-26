local M=MW
local function wasabi()
 local a=Config.Ambulance
 if a and a~='auto' and a~='wasabi_ambulance' then
  if M.up(a) then return a end
  return nil
 end
 for _,name in ipairs({'wasabi_ambulance_v2','wasabi_ambulance','wasabi_ambulancev2','wasabi_ambulance-v2'}) do
  if M.up(name) then return name end
 end
 if GetNumResources then
  for i=0,GetNumResources()-1 do
   local name=GetResourceByFindIndex(i)
   if name and name:lower():gsub('[^a-z0-9]',''):match('^wasabiambulancev?2?$') and M.up(name) then return name end
  end
 end
 return nil
end
function M.med()
 local provider=wasabi()
 if provider then return provider end
 if Config.LocalTest==true then
  if M.up('qbx_medical') then return 'qbx_medical' end
  if M.up('qb-ambulancejob') then return 'qb-ambulancejob' end
  return 'native-test'
 end
 return nil
end
function M.dead(id)
 local obj=M.player(id)
 local meta=obj and obj.PlayerData.metadata or {}
 local st=Player(id).state
 return GetEntityHealth(GetPlayerPed(id))<=0 or meta.isdead or meta.inlaststand or st.isDead==true or (tonumber(st.isDead) or 0)>0 or type(st['wasabi:lastStandAnim'])=='table' or st.dead=='dead' or st.dead=='laststand' or st.dead==true or st.laststand==true or (not Config.LocalTest and (tonumber(st.deathState) or 0)>0)
end
function M.revive(p,s)
 local d=Config.DeathSystem
 local id=p.id
 local function log(status)
  M.log('PlayerEliminated',s.id..' '..M.identity(p)..' wave '..p.exitWave..' kills '..p.kills..' | '..status)
 end
 log('Eliminated')
 if not d.Enabled or not d.AutoRevive then return end
 M.recovering[id]=p
 SetTimeout(d.ReviveDelay,function()
  if M.recovering[id]~=p then return end
  local ok,err=pcall(function()
   assert(M.same(p))
   local provider=assert(M.med(),'No medical provider')
   if provider=='native-test' then
    assert(Config.LocalTest==true)
    M.send(id,'testRevive',s.id)
   elseif provider=='qbx_medical' then
    exports.qbx_medical:Revive(id)
   elseif provider=='qb-ambulancejob' then
    TriggerClientEvent('hospital:client:Revive',id)
   else
    exports[provider]:RevivePlayer(id)
   end
   Wait(1400)
   assert(M.same(p) and M.recovering[id]==p)
   local v=d.RespawnLocation
   SetEntityCoords(GetPlayerPed(id),v.x,v.y,v.z,false,false,false,false)
   M.send(id,'heal',s.id)
   Wait(1800)
   assert(M.same(p))
   local near=#(GetEntityCoords(GetPlayerPed(id))-vector3(v.x,v.y,v.z))<8
   log(('Revived %s | relocated %s'):format(tostring(not M.dead(id)),tostring(near)))
   assert(near and not M.dead(id))
  end)
  if not ok then
   log('Recovery unconfirmed '..tostring(err))
   if M.same(p) then M.note(id,Text.medical) end
  end
  if M.recovering[id]==p then M.recovering[id]=nil end
 end)
end

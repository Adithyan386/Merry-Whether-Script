local M=MW
local pending={}
function M.exists(n)
 return not n.deleted and not n.pending and n.ent and DoesEntityExist(n.ent) and NetworkGetNetworkIdFromEntity(n.ent)==n.net and (GetEntityModel(n.ent) & 0xffffffff)==(n.model & 0xffffffff) and GetEntityRoutingBucket(n.ent)==Config.Bucket
end
function M.delete(n)
 if n.pending and not n.deleted then
  if DoesEntityExist(n.ent) and (GetEntityModel(n.ent) & 0xffffffff)==(n.model & 0xffffffff) then
   DeleteEntity(n.ent)
  end
  n.deleted=true
  return
 end
 if M.exists(n) then
  DeleteEntity(n.ent)
  if M.exists(n) then pending[n]=true else n.deleted=true end
 end
end
function M.retry()
 for n in pairs(pending) do
  if not M.exists(n) then pending[n]=nil n.deleted=true else DeleteEntity(n.ent) end
 end
 return not next(pending)
end
function M.restore(p)
 if GetPlayerName(p.id) and GetPlayerRoutingBucket(p.id)==Config.Bucket then SetPlayerRoutingBucket(p.id,0) end
 if M.same(p) then M.send(p.id,'reset') end
end
function M.clean(s)
 for _,n in ipairs(s.entities) do M.delete(n) end
 for _,p in ipairs(s.list) do if not p.gone and p.status=='Alive' then M.restore(p) end end
 s.cleanup=M.retry() and 'verified' or 'retrying'
end
function M.sweep()
 local playerPeds={}
 for _,id in ipairs(GetPlayers()) do playerPeds[GetPlayerPed(id)]=true end
 for _,ped in ipairs(GetAllPeds()) do
  if GetEntityRoutingBucket(ped)==Config.Bucket and not playerPeds[ped] and Entity(ped).state.rcMWGuard then
   M.delete({ent=ped,net=NetworkGetNetworkIdFromEntity(ped),model=GetEntityModel(ped)})
  end
 end
 for _,id in ipairs(GetPlayers()) do
  if GetPlayerRoutingBucket(id)==Config.Bucket then SetPlayerRoutingBucket(id,0) end
 end
end

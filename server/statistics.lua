local M=MW
-- Damage packets provide attribution hints only. Entity health decides death.
AddEventHandler('weaponDamageEvent',function(sender,data)
 local s=M.active
 if not s or not s.live then return end
 local id=tonumber(sender)
 local n=s.net[data.hitGlobalId]
 if not n or n.dead then return end
 local p=s.by[id]
 if not p or p.status~='Alive' or GetPlayerRoutingBucket(id)~=Config.Bucket or not M.exists(n) then return CancelEvent() end
 local bone=data.hitComponent
 n.hit={p=p,t=GetGameTimer(),kind=(bone==31086 or bone==20) and 'head' or (bone and bone>0 and 'body' or 'other')}
end)
RegisterNetEvent(M.prefix..'bone',function(net,bone)
 local id=source
 if type(net)~='number' or type(bone)~='number' or M.throttle(id,'bone',25) then return end
 local s=M.active
 local n=s and s.live and s.net[net]
 if not n or n.dead or not s.by[id] or s.by[id].status~='Alive' then return end
 if n.hit and n.hit.p.id~=id and GetGameTimer()-n.hit.t<1000 then return end
 if not n.hit and (not M.exists(n) or NetworkGetEntityOwner(n.ent)~=id) then return end
 n.hit={p=s.by[id],t=GetGameTimer(),kind=bone==31086 and 'head' or (bone>0 and 'body' or 'other')}
end)
function M.count(s,n,t)
 if n.dead then return end
 n.dead=t
 s.remaining=s.remaining-1
 s.total=s.total+1
 local h=n.hit
 if not h or t-h.t>Config.KillCreditMs or h.p.status~='Alive' then return end
 local p=h.p
 p.kills=p.kills+1
 p[h.kind]=p[h.kind]+1
 p.streak=p.streak+1
 p.best=math.max(p.best,p.streak)
 p.last=t
 M.send(p.id,'kill',{kind=h.kind,kills=p.kills,streak=p.streak})
end

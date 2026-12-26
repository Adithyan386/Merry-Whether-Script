local M=MW
function M.send(id,k,d) if id and id>0 then TriggerClientEvent(M.prefix..k,id,d) end end
function M.note(id,t,b) M.send(id,'note',{title=t,description=b}) end
function M.pos(id) return GetEntityCoords(GetPlayerPed(id)) end
function M.near(a,b) return #(M.pos(a)-M.pos(b))<=Config.Team.InviteDistance end
function M.key(id,cid)
 if Config.AccountWide then return GetPlayerIdentifierByType(id,'license') end
 return 'char:'..cid
end
function M.valid(id,g,leader)
 local o=M.player(id)
 if not o or M.active or M.recovering[id] or M.groups[id]~=g or M.left('*')>0 or GetPlayerRoutingBucket(id)~=0 or GetPlayerPed(id)==0 then return end
 local d=o.PlayerData
 if not d or not d.citizenid then return end
 local meta,info=d.metadata or {},d.charinfo or {}
 local name=((info.firstname or '')..' '..(info.lastname or '')):match('^%s*(.-)%s*$')
 if name=='' then name=GetPlayerName(id) or d.citizenid end
 local key=M.key(id,d.citizenid)
 local st=Player(id).state
 if not key or M.left(key)>0 or M.dead(id) or meta.ishandcuffed or st.cuffed or st.restrained or st.unconscious or meta.isrestrained then return end
 if GetVehiclePedIsIn(GetPlayerPed(id),false)~=0 then return end
 if leader and #(M.pos(id)-Config.HeistLocation)>Config.InteractionDistance then return end
 return {id=id,cid=d.citizenid,key=key,name=name,discord=GetPlayerIdentifierByType(id,'discord'),lead=leader==true,ready=false,status='Alive',kills=0,body=0,head=0,other=0,best=0,streak=0,deaths=0,waves=0,reward=0,payment='none'}
end
function M.throttle(id,k,ms)
 local t=GetGameTimer()
 M.rate[id]=M.rate[id] or {}
 local r=M.rate[id]
 if (r[k] or 0)>t then return true end
 r[k]=t+ms
end
function M.bad(id,reason)
 if not M.throttle(id,'log',5000) then M.log('SuspiciousActivity',id..' | '..reason) end
end

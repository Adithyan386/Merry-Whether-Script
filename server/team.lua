local M,T=MW,Config.Team
function M.rows(g)
 local rows={}
 for i,p in ipairs(g.list) do
  local row={}
  for _,k in ipairs({'id','name','lead','ready','status','kills','head','body','other','streak','best','deaths','waves','reward','payment','hp','armour'}) do row[k]=p[k] end
  rows[i]=row
 end
 return rows
end
local function refresh(g)
 local rows=M.rows(g)
 for _,p in ipairs(g.list) do M.send(p.id,'lobby',{rows=rows,me=p.id,seconds=g.untilAt-os.time()}) end
end
local function clear(id)
 M.invites[id]=nil
 M.send(id,'close')
end
function M.disband(g)
 for id,v in pairs(M.invites) do if v.group==g then clear(id) end end
 for _,p in ipairs(g.list) do M.groups[p.id]=nil M.send(p.id,'close') end
end
function M.remove(g,id)
 if g.list[1].id==id then return M.disband(g) end
 for i,p in ipairs(g.list) do
  if p.id==id then
   table.remove(g.list,i)
   g.by[id]=nil
   M.groups[id]=nil
   M.send(id,'close')
   refresh(g)
   return
  end
 end
end
function M.expire()
 for id,v in pairs(M.invites) do if os.time()>=v.untilAt then clear(id) end end
 for id,g in pairs(M.groups) do
  if os.time()>=g.untilAt then M.disband(g)
  elseif not M.same(g.by[id]) then M.remove(g,id) end
 end
end
local function invite(id,g)
 if #g.list>=T.MaxPlayers or not M.valid(id,g,true) then return M.note(id,Text.denied) end
 local origin=M.pos(id)
 local best,dist=nil,T.InviteDistance
 for _,n in ipairs(GetPlayers()) do
  local j=tonumber(n)
  if not M.groups[j] and not M.invites[j] and GetPlayerPed(j)~=0 then
   local d=#(M.pos(j)-origin)
   if d<=dist and M.valid(j) then best,dist=j,d end
  end
 end
 if best then M.note(id,'Invitation sent',GetPlayerName(best)) end
 if not best then return M.note(id,Text.noone) end
 M.invites[best]={group=g,untilAt=os.time()+T.InviteTimeout,cid=M.player(best).PlayerData.citizenid}
 M.send(best,'invite',{name=g.list[1].name,count=#g.list,seconds=T.InviteTimeout})
end
function M.action(id,a,arg)
 local g,v=M.groups[id],M.invites[id]
 if M.active and M.active.by[id] and a~='abandon' then return end
 local obj=M.player(id)
 if not obj then return M.issue(id,'CHARACTER') end
 if a=='open' then
  if g then return refresh(g) end
  if v or #(M.pos(id)-Config.HeistLocation)>Config.InteractionDistance then return end
  if M.active and M.active.by[id] and M.active.by[id].status=='Alive' then return end
  return M.send(id,'menu',{busy=M.active~=nil,global=M.left('*'),personal=M.left(M.key(id,obj.PlayerData.citizenid))})
 end
 if a=='abandon' then
  local s=M.active
  if s and s.live and s.list[1].id==id and M.same(s.list[1]) then return M.finish(s,Text.abandon) end
  return
 end
 if a=='decline' then return clear(id) end
 if a=='accept' then
  clear(id)
  local p=M.valid(id)
  local h=v and v.group
  if not p or not h or p.cid~=v.cid or os.time()>=v.untilAt or os.time()>=h.untilAt or #h.list>=T.MaxPlayers or not M.same(h.list[1]) or not M.near(id,h.list[1].id) then return M.note(id,Text.expired) end
  h.list[#h.list+1]=p
  h.by[id]=p
  M.groups[id]=h
  return refresh(h)
 end
 if a=='solo' or a=='create' then
  local p=M.valid(id,nil,true)
  if not p or v then return M.note(id,Text.denied) end
  local h={list={p},by={[id]=p},untilAt=os.time()+T.LobbyTimeout}
  if a=='solo' then p.ready=true return M.start(h) end
  M.groups[id]=h
  return refresh(h)
 end
 if not g or not M.same(g.by[id]) or g.untilAt<=os.time() then return M.bad(id,'invalid lobby') end
 if a=='leave' then return M.remove(g,id) end
 if a=='ready' then g.by[id].ready=not g.by[id].ready return refresh(g) end
 if g.list[1].id~=id then return M.bad(id,'leader only') end
 if a=='invite' then return invite(id,g) end
 if a=='kick' and arg~=id and M.groups[arg]==g then return M.remove(g,arg) end
 if a=='start' and #g.list>=T.MinPlayers then return M.start(g) end
 M.bad(id,'invalid action')
end

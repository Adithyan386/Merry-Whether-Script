local M=MW
function M.start(g)
 local leader=g.list[1].id
 if M.active then return M.issue(leader,'BUSY') end
 if not M.online then return M.issue(leader,M.block or 'BOOT') end
 if not M.retry() then return M.issue(leader,'CLEAN') end
 if M.medRequired() and not M.med() then return M.issue(leader,'MED','Config.Ambulance='..tostring(Config.Ambulance)) end
 if #g.list>Config.Team.MaxPlayers then return M.issue(leader,'SIZE') end
 local seen={}
 for _,p in ipairs(g.list) do
  local v=M.valid(p.id,#g.list>1 and g or nil,p.lead)
  if not v or v.cid~=p.cid or seen[v.key] or not M.near(leader,p.id) or (Config.Team.RequireReady and not p.ready) then return M.note(leader,Text.ready) end
  seen[v.key]=true
 end
 -- Check the roster once, before any session or cooldown is created.
 if Config.RequiredPolice>0 then
  local count=0
  for _,raw in ipairs(GetPlayers()) do
   local officer=M.player(tonumber(raw))
   local job=officer and officer.PlayerData and officer.PlayerData.job
   if job and Config.PoliceJobs[job.name] and (not Config.PoliceOnDutyOnly or job.onduty==true)
    and not g.by[tonumber(raw)] then count=count+1 end
  end
  if count<Config.RequiredPolice then return M.note(leader,Text.police:format(Config.RequiredPolice)) end
 end
 local solo=#g.list==1
 local list,by={},{}
 for i,p in ipairs(g.list) do list[i]=p by[p.id]=p end
 local s={duration=solo and Config.Timer.SoloDuration or Config.Timer.TeamDuration,list=list,by=by,id=('LX-MW-%d-%08x'):format(os.time(),math.random(0,0x7fffffff)),mode=solo and 'Solo' or 'Team',
 diff=Config.Difficulty[#g.list].Label,pool=solo and Config.Rewards.SoloReward or Config.Rewards.TeamReward*(Config.Rewards.TeamRewardPerPlayer and #list or 1),
 total=0,remaining=0,wave=0,cleared=0,entities={},net={},slots={},sync=0,cursor=0,paid=0}
 M.active=s
 local saved,inserted=pcall(M.insert,s)
 if not saved or not inserted then
  M.active=nil
  if not saved then M.fault('session insert',inserted) end
  return M.issue(leader,'SAVE',s.id)
 end
 for _,h in pairs(M.groups) do M.disband(h) end
 M.disband(g)
 s.prep=GetGameTimer()+Config.PreparationTime*1000
 s.live=true
 local reported,reportErr=pcall(M.report,s,'RobberyStarted')
 if not reported then M.fault('start log',reportErr) end
 for _,p in ipairs(s.list) do
  if M.same(p) and GetPlayerRoutingBucket(p.id)==0 then
   SetPlayerRoutingBucket(p.id,Config.Bucket)
   M.send(p.id,'begin',{sid=s.id,lead=p.lead})
  else p.gone=true p.status='Disconnected' end
 end
 M.tick(s)
end
function M.finish(s,reason)
 if not s.live then return end
 local t=GetGameTimer()
 if not reason then
  if not M.same(s.list[1]) then reason=Text.drop
  elseif M.dead(s.list[1].id) then reason=Text.leader
  elseif not s.deadline or M.combatLeft(s,t)<=0 then reason=Text.time
  elseif s.cleared~=Config.Waves.TotalWaves or s.total~=Config.Waves.NPCPerWave*Config.Waves.TotalWaves then reason=Text.spawn end
 end
 s.live=false
 s.ended=true
 s.win=not reason
 s.reason=reason or ''
 s.mvp=s.list[1]
 s.left=math.ceil(M.combatLeft(s,t)/1000)
 if s.deadline then s.deadlineUnix=os.time()+s.left end
 s.elapsed=s.duration-s.left
 for _,p in ipairs(s.list) do
  if p.kills>s.mvp.kills then s.mvp=p end
  if reason and M.same(p) then M.note(p.id,Text.failed,reason) end
 end
 M.clean(s)
 local ok,err=pcall(M.settle,s)
 if not ok then
  M.online=false M.block='MONEY'
  print('MW settlement halted',err)
  M.log('AdminLogs',s.id..' database review required')
  for _,p in ipairs(s.list) do if p.payment=='pending' then p.payment='review' end end
 end
 if M.retry() then s.cleanup='verified' end
 local rows=M.rows(s)
 for _,p in ipairs(s.list) do
  if M.same(p) then
   M.send(p.id,'result',{win=s.win,reason=s.reason,rows=rows,total=s.total,remaining=s.remaining,paid=s.paid,mvp=s.mvp.id,
   waves=s.cleared,diff=s.diff,elapsed=s.elapsed,left=s.left,global=M.left('*'),personal=M.left(p.key),review=not ok})
  end
 end
 local reported,reportErr=pcall(M.report,s,s.win and 'RobberyCompleted' or 'RobberyFailed')
 if not reported then M.fault('result log',reportErr) end
 M.active=nil
end
function M.disconnect(p)
 p.gone=true
 p.status='Disconnected'
 p.streak=0
end
function M.tick(s)
 local t=GetGameTimer()
 local fail
 for _,p in ipairs(s.list) do
  if p.status=='Alive' then
   local id=p.id
   if not M.same(p) or GetPlayerRoutingBucket(id)~=Config.Bucket then
    if not p.gone and GetPlayerName(id) then
     if GetPlayerRoutingBucket(id)==Config.Bucket then SetPlayerRoutingBucket(id,0) end
     M.send(id,'reset')
    end
    M.disconnect(p)
    s.changed=true
   elseif M.dead(id) or p.down then
    p.status='Eliminated'
    p.deaths=1
    p.streak=0
    p.exitWave=s.wave
    s.changed=true
    M.restore(p)
    M.revive(p,s)
    if not p.lead then M.tell(s,Text.member,Text.out:format(p.name)) end
   else
    if p.last and t-p.last>Config.StreakSeconds*1000 then p.streak=0 end
    if p.lead and Config.Failure.LeaveArea and #(M.pos(id)-Config.HeistLocation)>Config.HeistRadius then
     if not p.out then M.note(id,Text.returnNow) p.out=t end
     if t-p.out>=Config.Failure.LeaveAreaGracePeriod*1000 then fail=Text.abandon end
    else p.out=nil end
   end
  end
 end
 local l=s.list[1]
 if l.status~='Alive' then fail=l.gone and Text.drop or Text.leader end
 if fail then return M.finish(s,fail) end
 M.clock(s,t)
end

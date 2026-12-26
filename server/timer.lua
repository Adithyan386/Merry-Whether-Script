local M,W=MW,Config.Waves
function M.tell(s,title,desc)
 for _,p in ipairs(s.list) do if p.status=='Alive' then M.note(p.id,title,desc) end end
end

-- Keep one combat budget. Only the server can pause it or move its deadline.
function M.combatLeft(s,now)
 return s.deadline and math.max(0,s.deadline-(s.pausedAt or now)) or s.duration*1000
end
function M.pauseCombat(s,now)
 if not s.deadline or s.pausedAt or now>=s.deadline then return end
 s.pausedAt=now
 s.changed=true
end
local function resume(s,now)
 if s.pausedAt then
  s.deadline=s.deadline+(now-s.pausedAt)
  s.pausedAt=nil
  s.deadlineUnix=os.time()+math.ceil((s.deadline-now)/1000)
  s.changed=true
 end
end
local function activeGuards(s)
 local count=0
 for _,n in pairs(s.slots) do
  if not n.dead and not n.waiting and not n.pending and not n.missing and not n.zero then count=count+1 end
 end
 return count
end
function M.syncCombat(s,now)
 if not s.deadline or s.nextAt or s.check then return end
 if activeGuards(s)==0 then M.pauseCombat(s,now) else resume(s,now) end
end

-- One server timestamp and sequence per snapshot, shared by all active players.
function M.snapshot(s,now,force)
 if not s.live then return end
 local alive=activeGuards(s)
 local phase='prepare'
 if s.nextAt then phase='break'
 elseif s.check then phase='confirm'
 elseif s.wave>0 then phase=alive>0 and 'combat' or 'deploy'
 elseif s.waitingGround then phase='ground' end
 if not force and now<s.sync and s.sent==s.total and s.shown==alive and s.phase==phase and not s.changed then return end
 s.sync=now+1000
 s.sent=s.total
 s.shown=alive
 s.phase=phase
 s.changed=false
 s.seq=(s.seq or 0)+1
 local left=s.wave==0 and s.prep-now or M.combatLeft(s,now)
 -- Only sample vitals when publishing a squad snapshot.
 if Config.UI.Vitals and #s.list>1 then
  for _,p in ipairs(s.list) do
   if p.status=='Alive' then
    local ped=GetPlayerPed(p.id)
    p.hp=GetEntityHealth(ped)
    p.armour=GetPedArmour and GetPedArmour(ped) or 0
   end
  end
 end
 local rows=M.rows(s)
 for _,p in ipairs(s.list) do
  if p.status=='Alive' then
   M.send(p.id,'hud',{sid=s.id,me=p.id,rows=rows,duration=s.duration,wave=s.wave,waves=W.TotalWaves,
    seq=s.seq,phase=phase,remaining=alive,pending=math.max(0,s.remaining-alive),total=s.total,
    ms=math.max(0,left),delay=s.nextAt and math.max(0,s.nextAt-now),running=phase=='combat' or phase=='prepare'})
  end
 end
end

function M.guardReady(s,t)
 resume(s,t)
 if s.waveReady then return end
 s.waveReady=true
 if not s.deadline then
  s.deadline=t+s.duration*1000
  s.deadlineUnix=os.time()+s.duration
 end
 local last=s.wave==W.TotalWaves
 M.tell(s,last and Text.final or Text.wave:format(s.wave,W.TotalWaves),last and Text.finish or Text.incoming:format(W.NPCPerWave))
 M.snapshot(s,t,true)
end

function M.clock(s,t)
 if s.deadline and M.combatLeft(s,t)<=0 then return M.finish(s,Text.time) end
 if s.wave==0 then
  if t>=s.prep then
   if not (Config.LocalTest and Config.Spawn.LocalReserve) and #(s.points or {})<W.NPCPerWave and t<s.prep+Config.Spawn.ProbeGraceMs then
    if not s.waitingGround then
     s.waitingGround=true
     M.tell(s,'Checking entry routes','Waiting for clear ground near the docks.')
    end
   elseif M.preparePoints(s) then
    M.wave(s,t)
   else
    return M.deploymentFailed(s,'No clear entry points. Check [MW:GROUND] in F8.')
   end
  end
 elseif not s.deadline and t>=s.deployTimeout then
  return M.deploymentFailed(s,'No guard registered. Check OneSync and [MW:RECOVERY].')
 else M.advance(s,t) end
 if not s.live then return end
 t=GetGameTimer()
 if s.deadline then
  local left=M.combatLeft(s,t)
  if left<=0 then return M.finish(s,Text.time) end
  if not s.pausedAt and left<=Config.Timer.CriticalTime*1000 and not s.critical then
   s.critical=true s.warn=true M.tell(s,Text.critical,Text.last)
  elseif not s.pausedAt and left<=Config.Timer.WarningTime*1000 and not s.warn then
   s.warn=true M.tell(s,Text.warning,Text.hurry)
  end
 end
 M.snapshot(s,t,false)
end

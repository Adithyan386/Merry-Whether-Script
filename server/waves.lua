local M,W=MW,Config.Waves
function M.wave(s,t)
 for _,n in ipairs(s.slots) do M.delete(n) end
 s.changed=true
 s.wave=s.wave+1
 s.nextAt=nil
 s.remaining=W.NPCPerWave
 s.slots={}
 s.net={}
 s.deployLimit=GetGameTimer()+Config.Spawn.DeployTimeoutMs
 s.waveReady=false
 if not s.deadline then s.deployTimeout=t+Config.Spawn.FirstGuardTimeoutMs end
 M.snapshot(s,GetGameTimer(),true)
 local counts,registered,reserves={},0,0
 for i in ipairs(Config.Entries) do counts[i]=0 end
 for i=1,W.NPCPerWave do
  if not s.live or (s.deadline and M.combatLeft(s,GetGameTimer())<=0) then return end
  local ok,reason=M.spawn(s,i,t,false)
  if not s.live then return end
  if not ok then
   M.queueGuard(s,i,GetGameTimer(),reason)
   -- Do not hold up combat waiting for a whole batch of failed creations.
   for j=i+1,W.NPCPerWave do M.queueGuard(s,j,GetGameTimer(),'awaiting deployment') end
   break
  end
  registered=registered+1
  if s.slots[i].point.reserve then reserves=reserves+1 end
  local entry=s.slots[i].point.entry
  counts[entry]=counts[entry]+1
  if M.dead(s.list[1].id) then return M.tick(s) end
 end
 s.deployLimit=nil
 if Config.LocalTest or Config.Debug then
  print(('[MW:WAVE] wave=%d registered=%d byEntry=%s bucket=%d reserve=%d'):format(s.wave,registered,table.concat(counts,'/'),Config.Bucket,reserves))
 end
end
function M.advance(s,t)
 M.scan(s,t)
 t=GetGameTimer()
 if not s.live or (s.deadline and M.combatLeft(s,t)<=0) then return end
 if s.nextAt then
  if t>=s.nextAt then
   if s.refreshed then
    s.points=s.refreshed
    s.refreshed=nil
    M.preparePoints(s)
   end
   M.wave(s,t)
  end
 elseif s.remaining==0 then
  if s.wave==W.TotalWaves then
   s.check=s.check or t+500
   if t>=s.check and s.total==W.TotalWaves*W.NPCPerWave then
    M.survived(s)
    M.finish(s)
   end
  else
   M.survived(s)
   s.changed=true
   s.nextAt=t+W.ReinforcementDelay*1000
   M.send(s.list[1].id,'rescan',{sid=s.id,wave=s.wave,
    waitMs=math.max(0,W.ReinforcementDelay*1000-Config.Spawn.RecheckBeforeWaveMs)})
   M.tell(s,Text.clear,Text.wait:format(W.ReinforcementDelay))
  end
 end
end
function M.survived(s)
 s.cleared=s.wave
 for _,p in ipairs(s.list) do if p.status=='Alive' then p.waves=p.waves+1 end end
end

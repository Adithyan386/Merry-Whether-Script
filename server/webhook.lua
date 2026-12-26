local M=MW
local colors={RobberyStarted=16761095,RobberyCompleted=2278750,RobberyFailed=15680580,PlayerEliminated=16347926,RewardLogs=3900150,AdminLogs=10445047,SuspiciousActivity=15680580}
function M.identity(p)
 return ('%s [%d] %s %s %s'):format(p.name,p.id,p.cid,p.discord or '-',p.lead and 'Leader' or 'Member')
end
local queue,busy={},false
local function pump()
 if busy or not queue[1] then return end
 busy=true
 local entry=queue[1]
 PerformHttpRequest(entry.url,function(code,_,headers)
  local delay=Config.Logs.DelayMs
  entry.n=entry.n+1
  if code>=200 and code<300 then table.remove(queue,1)
  elseif entry.n>=Config.Logs.RetryLimit then print('MW webhook delivery failed',code) table.remove(queue,1)
  else delay=math.max(1000*2^entry.n,1000*(tonumber((headers or {})['retry-after']) or 0)) end
  SetTimeout(delay,function() busy=false pump() end)
 end,'POST',entry.data,{['Content-Type']='application/json'})
end
function M.log(kind,msg)
 local w=ServerConfig.Webhooks
 if Config.Debug then print(kind,msg) end
 if not w.Enabled or not w[kind] or w[kind]=='' or #queue>=Config.Logs.QueueLimit then return end
 queue[#queue+1]={url=w[kind],n=0,data=json.encode({allowed_mentions={parse={}},embeds={{title=Config.Name..' • '..kind,color=colors[kind],description=msg,timestamp=os.date('!%Y-%m-%dT%H:%M:%SZ')}}})}
 pump()
end
function M.report(s,kind)
 local lines={('%s | %s × %d | %s | %d waves × %d | %ds | pool %d %s'):format(s.id,s.mode,#s.list,s.diff,Config.Waves.TotalWaves,Config.Waves.NPCPerWave,s.duration,s.pool,Config.Rewards.MoneyType)}
 for _,p in ipairs(s.list) do
  lines[#lines+1]=('%s | %s | K %d H %d B %d Other %d D %d | $%d %s'):format(M.identity(p),p.status,p.kills,p.head,p.body,p.other,p.deaths,p.reward,p.payment)
 end
 if s.ended then
  lines[#lines+1]=('%s | %d dead, %d left | %d waves cleared | %ds elapsed / %ds left | MVP %s | $%d | cleanup %s | cooldown ends global %s personal %s'):format(s.reason,s.total,s.remaining,s.cleared,s.elapsed,s.left,s.mvp.name,s.paid,s.cleanup,s.globalEnd,s.personalEnd)
 end
 M.log(kind,table.concat(lines,'\n'))
end

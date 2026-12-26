local M=MW
function M.sql(q,query,...)
 q[#q+1]={query=query,values={...}}
end
function M.commit(q)
 for i=1,3 do
  local ok,v=pcall(MySQL.transaction.await,q)
  if ok and v then return true end
  M.fault('oxmysql attempt '..i,ok and 'Transaction rejected. See oxmysql error above.' or v)
  if i<3 then Wait(i*350) end
 end
 print('MW persistence failure. Review database before restarting.')
 return false
end
function M.insert(s)
 local l=s.list[1]
 local q={}
 M.sql(q,[[INSERT INTO rc_merryweather_sessions
 (session_id,leader_citizenid,leader_name,mode,difficulty,participant_count,status,started_at,deadline_at)
 VALUES (?,?,?,?,?,?,'active',NOW(),FROM_UNIXTIME(?))]],s.id,l.cid,l.name,s.mode,s.diff,#s.list,os.time()+Config.PreparationTime+s.duration)
 for _,p in ipairs(s.list) do
  M.sql(q,'INSERT INTO rc_merryweather_participants (session_id,citizenid,cooldown_key,character_name,is_leader) VALUES (?,?,?,?,?)',s.id,p.cid,p.key,p.name,p.lead and 1 or 0)
 end
 return M.commit(q)
end
function M.statsSQL(q,s)
 for _,p in ipairs(s.list) do
  M.sql(q,[[UPDATE rc_merryweather_participants SET kills=?,headshots=?,bodyshots=?,other_kills=?,deaths=?,
  highest_kill_streak=?,waves_survived=?,survival_status=?,reward=?,payment_status=? WHERE session_id=? AND citizenid=?]],
  p.kills,p.head,p.body,p.other,p.deaths,p.best,p.waves,p.status,p.reward,p.payment,s.id,p.cid)
 end
end
function M.boot()
 local rows=MySQL.query.await([[SELECT p.* FROM rc_merryweather_participants p JOIN rc_merryweather_sessions s USING(session_id) WHERE s.status='active']])
 local q={}
 local temporary=M.temporaryCooldowns()
 if #rows>0 and Config.CooldownOnInterrupt and not temporary then
  local tmp={list={}}
  for _,r in ipairs(rows) do table.insert(tmp.list,{key=r.cooldown_key,lead=r.is_leader==1 or r.is_leader==true}) end
  M.cool(tmp,false,q)
 end
 M.sql(q,"UPDATE rc_merryweather_sessions SET status='interrupted',ended_at=NOW(),failure_reason='Restart' WHERE status='active'")
 M.sql(q,"UPDATE rc_merryweather_payments SET payment_status='review' WHERE payment_status IN ('pending','sending')")
 M.sql(q,[[UPDATE rc_merryweather_participants p JOIN rc_merryweather_payments t USING(session_id,citizenid)
 SET p.payment_status=t.payment_status,p.reward=IF(t.payment_status='paid',t.amount,0) WHERE p.payment_status IN ('pending','sending','review')]])
 M.sql(q,[[UPDATE rc_merryweather_sessions s SET total_reward=(SELECT COALESCE(SUM(reward),0) FROM rc_merryweather_participants p WHERE p.session_id=s.session_id) WHERE status='settling']])
 M.sql(q,"UPDATE rc_merryweather_sessions SET status='review' WHERE status='settling'")
 assert(M.commit(q))
 if temporary then
  M.cd={}
  print('[MW] Local test ready. Cooldowns cleared in memory. Stored cooldowns untouched.')
 else
  -- Older builds persisted 24-hour personal timers. Count from the original start.
  for _,r in ipairs(MySQL.query.await([[SELECT identifier,cooldown_type,expires_at,
    UNIX_TIMESTAMP(created_at) AS started FROM rc_merryweather_cooldowns
    WHERE expires_at>UNIX_TIMESTAMP()]])) do
   local stop=tonumber(r.expires_at)
   if r.cooldown_type=='personal' and tonumber(r.started) then
    stop=math.min(stop,tonumber(r.started)+Config.Cooldowns.Personal.Duration)
   end
   M.cd[r.identifier]=stop
  end
 end
 if #rows>0 then M.log('AdminLogs','Interrupted session recovery • '..#rows..' participant records • no automatic payment') end
 M.online=true M.block=nil
end

-- Inspect the selected database before recovery. Never rewrite existing tables.
local columns={
 sessions='id,session_id,leader_citizenid,leader_name,mode,difficulty,participant_count,total_kills,waves_completed,total_reward,status,failure_reason,started_at,deadline_at,ended_at',
 participants='id,session_id,citizenid,cooldown_key,character_name,is_leader,kills,headshots,bodyshots,other_kills,deaths,highest_kill_streak,waves_survived,survival_status,reward,payment_status',
 cooldowns='identifier,cooldown_type,expires_at,created_at',
 payments='id,session_id,citizenid,amount,payment_type,payment_status,transaction_reference,created_at,completed_at'
}
function M.schema(create)
 local found={}
 local tables=assert(MySQL.query.await([[SELECT TABLE_NAME AS mwname FROM information_schema.TABLES
 WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME IN ('rc_merryweather_sessions','rc_merryweather_participants','rc_merryweather_cooldowns','rc_merryweather_payments')]]))
 for _,row in ipairs(tables) do found[row.mwname]=true end
 local sql
 for suffix,fields in pairs(columns) do
  local name='rc_merryweather_'..suffix
  if not found[name] then
   assert(create,'Missing '..name..'. Import sql/install.sql in the database selected by oxmysql.')
   sql=sql or assert(LoadResourceFile(GetCurrentResourceName(),'sql/install.sql'),'Missing sql/install.sql')
   local ddl=assert(sql:match('(CREATE TABLE IF NOT EXISTS '..name..'%s*%([^;]+);'),'Invalid SQL for '..name)
   print('[MW] Creating missing table '..name)
   MySQL.query.await(ddl)
  end
  assert(MySQL.query.await('SELECT '..fields..' FROM '..name..' LIMIT 0'),'Cannot read '..name)
 end
end

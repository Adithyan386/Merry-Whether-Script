local M=MW
function M.share(pool,size,i)
 return pool//size+(i<=pool%size and 1 or 0)
end
local function pay(s,p)
 local count=MySQL.update.await("UPDATE rc_merryweather_payments SET payment_status='sending' WHERE transaction_reference=? AND payment_status='pending'",{p.ref})
 if count~=1 then p.payment='review' return end
 local ok,v=pcall(M.pay,p,p.amount,p.ref)
 p.payment=ok and v==true and 'paid' or (ok and v==false and 'failed' or 'review')
 if p.payment=='paid' then p.reward=p.amount s.paid=s.paid+p.reward end
 M.log('RewardLogs',('%s | %s | %s $%d | %s | %s'):format(s.id,M.identity(p),Config.Rewards.MoneyType,p.amount,p.payment,p.ref))
 local q={}
 M.sql(q,"UPDATE rc_merryweather_payments SET payment_status=?,completed_at=NOW() WHERE transaction_reference=?",p.payment,p.ref)
 M.sql(q,"UPDATE rc_merryweather_participants SET payment_status=?,reward=? WHERE session_id=? AND citizenid=?",p.payment,p.reward,s.id,p.cid)
 if not M.commit(q) then p.payment='review' end
end
function M.settle(s)
 local q={}
 M.cool(s,s.win,q)
 for i,p in ipairs(s.list) do
  if s.win and (p.status=='Alive' or (p.status=='Eliminated' and Config.Rewards.RewardEliminatedPlayers)) and M.same(p) then
   p.ref=s.id..'-'..p.cid
   p.amount=M.share(s.pool,#s.list,i)
   p.payment='pending'
   M.sql(q,[[INSERT INTO rc_merryweather_payments(session_id,citizenid,amount,payment_type,payment_status,transaction_reference)
   VALUES(?,?,?,?,'pending',?)]],s.id,p.cid,p.amount,Config.Rewards.MoneyType,p.ref)
  elseif s.win then p.payment='forfeit' end
 end
 M.statsSQL(q,s)
 M.sql(q,[[UPDATE rc_merryweather_sessions SET status=?,total_kills=?,waves_completed=?,ended_at=NOW(),failure_reason=?,deadline_at=FROM_UNIXTIME(?) WHERE session_id=?]],s.win and 'settling' or 'failed',s.total,s.cleared,s.reason,s.deadlineUnix or os.time(),s.id)
 assert(M.commit(q))
 if not s.win then return end
 local status='completed'
 for _,p in ipairs(s.list) do
  if p.ref then
   pay(s,p)
   if p.payment~='paid' then status='review' end
  end
 end
 q={}
 M.statsSQL(q,s)
 M.sql(q,'UPDATE rc_merryweather_sessions SET status=?,total_reward=? WHERE session_id=?',status,s.paid,s.id)
 assert(M.commit(q))
end
-- Accounting only. Verify the external balance ledger before marking a transfer.
RegisterCommand(Config.Commands.Resolve,function(id,args)
 local ref,status=args[1],args[2]
 if not ref or (status~='paid' and status~='failed') or M.active then
  return print('Use '..Config.Commands.Resolve..' <transaction_reference> paid|failed while idle')
 end
 local row=MySQL.single.await("SELECT * FROM rc_merryweather_payments WHERE transaction_reference=? AND payment_status='review'",{ref})
 if not row then return print('No payment awaiting review for that reference') end
 local q={}
 M.sql(q,"UPDATE rc_merryweather_payments SET payment_status=?,completed_at=NOW() WHERE transaction_reference=? AND payment_status='review'",status,ref)
 M.sql(q,[[UPDATE rc_merryweather_participants p JOIN rc_merryweather_payments t USING(session_id,citizenid)
 SET p.payment_status=t.payment_status,p.reward=IF(t.payment_status='paid',t.amount,0) WHERE t.transaction_reference=?]],ref)
 M.sql(q,[[UPDATE rc_merryweather_sessions SET total_reward=(SELECT COALESCE(SUM(reward),0) FROM rc_merryweather_participants WHERE session_id=?),
 status=IF(EXISTS(SELECT 1 FROM rc_merryweather_payments WHERE session_id=? AND payment_status<>'paid'),'review','completed') WHERE session_id=?]],row.session_id,row.session_id,row.session_id)
 if M.commit(q) then
  local actual=MySQL.scalar.await('SELECT payment_status FROM rc_merryweather_payments WHERE transaction_reference=?',{ref})
  M.log('AdminLogs',('Operator %s reviewed %s | recorded %s | no money moved'):format(id,ref,actual))
  print('MW ledger status',ref,actual)
 end
end,true)

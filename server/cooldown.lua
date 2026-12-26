local M=MW
function M.temporaryCooldowns()
 return Config.LocalTest==true and Config.ResetTestCooldownsOnRestart==true
end
function M.cool(s,win,q)
 if Config.LocalTest and s.deploymentError then
  s.globalEnd,s.personalEnd=0,0
  return
 end
 local now=os.time()
 local function expiry(c)
  if c.Enabled and ((win and c.ApplyOnSuccess) or (not win and c.ApplyOnFailure)) then return now+c.Duration end
  return 0
 end
 local function save(k,v)
  if v==0 then return end
  M.cd[k]=math.max(M.cd[k] or 0,v)
  if M.temporaryCooldowns() then return end
  M.sql(q,[[INSERT INTO rc_merryweather_cooldowns(identifier,cooldown_type,expires_at) VALUES(?,?,?)
  ON DUPLICATE KEY UPDATE expires_at=IF(VALUES(cooldown_type)='personal',VALUES(expires_at),GREATEST(expires_at,VALUES(expires_at))),created_at=NOW()]],k,k=='*' and 'global' or 'personal',v)
 end
 local c=Config.Cooldowns
 s.globalEnd=expiry(c.Global)
 s.personalEnd=expiry(c.Personal)
 save('*',s.globalEnd)
 for _,p in ipairs(s.list) do
  if (p.lead and c.Personal.ApplyToLeader) or (not p.lead and c.Personal.ApplyToMembers) then save(p.key,s.personalEnd) end
 end
end
function M.left(k) return math.max(0,(M.cd[k] or 0)-os.time()) end

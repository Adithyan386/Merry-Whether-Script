RC.on('hud',function(d)
 if RC.sid~=d.sid or RC.dead() then return end
 if RC.clockSid==d.sid and d.seq<=RC.clockSeq then return end
 RC.clockSid=d.sid RC.clockSeq=d.seq
 if d.wave>0 then RC.deployed=d.sid end
 RC.targets={}
 for _,p in ipairs(d.rows) do
  if p.status=='Alive' then table.insert(RC.targets,p.id) end
 end
 RC.ui('hud',d)
end)

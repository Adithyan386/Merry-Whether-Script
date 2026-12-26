local R=RC
RegisterNUICallback('init',function(_,cb)
 cb({ui=Config.UI,timer=Config.Timer,kill=Config.KillEffects,diff=Config.Difficulty,team=Config.Team,
 waves=Config.Waves,reward=Config.Rewards,busy=Text.busy})
end)
RegisterNUICallback('action',function(d,cb)
 cb(true)
 if d.a=='close' then R.focus(false) return end
 if R.sid then return end
 R.emit('action',d.a,d.arg)
end)
R.on('close',function() R.focus(false) R.ui('close') end)
R.on('result',function(d)
 R.reset()
 R.focus(true)
 R.ui('result',d)
end)

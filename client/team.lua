for _,k in ipairs({'menu','lobby','invite'}) do
 RC.on(k,function(d)
  if RC.sid then return end
  RC.focus(true)
  RC.ui(k,d)
 end)
end
RegisterCommand(Config.Commands.Leave,function() RC.emit('action',RC.sid and 'abandon' or 'leave') end,false)

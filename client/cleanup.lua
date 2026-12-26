function RC.reset()
 RC.sid=nil
 RC.targets={}
 RC.guards={}
 RC.tracked={}
 RC.nextScan=nil
 if RC.group then
  ClearRelationshipBetweenGroups(5,RC.group,joaat('PLAYER'))
  RemoveRelationshipGroup(RC.group) RC.group=nil
 end
 if RC.focused then RC.focus(false) end
 RC.ui('reset')
end
RC.on('reset',RC.reset)
AddEventHandler('onResourceStop',function(name)
 if name~=GetCurrentResourceName() then return end
 RC.reset()
 if RC.blip then RemoveBlip(RC.blip) end
 if RC.removeZone then pcall(RC.removeZone) end
end)

function RC.zone(fn)
 local at,r=Config.HeistLocation,Config.InteractionDistance
 local ox=GetResourceState('ox_target')=='started'
 if ox and (Config.Target~='qb' or GetResourceState('qb-target')~='started') then
  local zone=exports.ox_target:addSphereZone({coords=at,radius=r,debug=Config.Debug,
   options={{name='rc_mw',label=Config.Label,icon=Config.Interaction.OxIcon,distance=r,onSelect=fn}}})
  return function() exports.ox_target:removeZone(zone) end
 elseif GetResourceState('qb-target')=='started' then
  exports['qb-target']:AddCircleZone('rc_mw',at,r,{name='rc_mw',useZ=true,debugPoly=Config.Debug},
   {options={{label=Config.Label,icon=Config.Interaction.QBIcon,action=fn}},distance=r})
  return function() exports['qb-target']:RemoveZone('rc_mw') end
 end
 print('MW requires ox_target or qb-target')
end

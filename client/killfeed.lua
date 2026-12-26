AddEventHandler('gameEventTriggered',function(name,args)
 if not RC.sid or name~='CEventNetworkEntityDamage' or args[2]~=PlayerPedId() then return end
 local p=args[1]
 if not DoesEntityExist(p) or not IsEntityAPed(p) or not IsEntityDead(p) or not NetworkGetEntityIsNetworked(p) then return end
 local d=Entity(p).state.rcMWGuard
 if not d or d.sid~=RC.sid then return end
 local found,bone=GetPedLastDamageBone(p)
 RC.emit('bone',PedToNet(p),found and bone or 0)
end)
RC.on('kill',function(d) if RC.sid then RC.ui('kill',d) end end)

RC.on('heal',function(sid)
 if RC.lastSid~=sid or RC.healed==sid then return end
 RC.healed=sid
 local d=Config.DeathSystem
 local v=d.RespawnLocation
 local ped=PlayerPedId()
 RequestCollisionAtCoord(v.x,v.y,v.z)
 SetEntityHeading(ped,v.w)
 SetEntityHealth(ped,d.Health)
 SetPedArmour(ped,d.Armour)
end)

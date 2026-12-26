function RC.dead()
 if IsEntityDead(PlayerPedId()) or LocalPlayer.state.isDead==true or (tonumber(LocalPlayer.state.isDead) or 0)>0 then return true end
 if GetResourceState('wasabi_ambulance_v2')=='started' then
  local ok,v=pcall(function() return exports.wasabi_ambulance_v2:isPlayerDead() end)
  return ok and v
 end
 return LocalPlayer.state.dead=='dead' or LocalPlayer.state.dead=='laststand'
end

-- Only accept the server's delayed recovery for this character's last heist.
RC.on('testRevive',function(sid)
 if source~=65535 or Config.LocalTest~=true or not sid or RC.lastSid~=sid or RC.testRecovered==sid then return end
 RC.testRecovered=sid
 local v=Config.DeathSystem.RespawnLocation
 RequestCollisionAtCoord(v.x,v.y,v.z)
 local ped=PlayerPedId()
 if IsEntityDead(ped) or GetEntityHealth(ped)<=0 then
  NetworkResurrectLocalPlayer(v.x,v.y,v.z,v.w,true,false)
  ped=PlayerPedId()
  ClearPedTasksImmediately(ped)
  ClearPedBloodDamage(ped)
 end
 SetEntityHealth(ped,Config.DeathSystem.Health)
 SetPedArmour(ped,Config.DeathSystem.Armour)
end)

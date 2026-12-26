RC.removeZone=RC.zone(function()
 if RC.sid then return end
 if RC.blocked() then return lib.notify({title=Text.denied}) end
 RC.emit('action','open')
end)
local b=Config.Blip
if b.Enabled then
 RC.blip=AddBlipForCoord(Config.HeistLocation)
 SetBlipSprite(RC.blip,b.Sprite)
 SetBlipColour(RC.blip,b.Colour)
 SetBlipScale(RC.blip,b.Scale)
 SetBlipAsShortRange(RC.blip,true)
 BeginTextCommandSetBlipName('STRING')
 AddTextComponentString(Config.UI.Title)
 EndTextCommandSetBlipName(RC.blip)
end

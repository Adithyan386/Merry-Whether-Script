local M=MW
local messages={
 BOOT='Waiting for oxmysql and database startup.',
 DB='Database startup failed. Check the server console and sql/install.sql.',
 CORE='Start qbx_core or qb-core and check Config.Framework.',
 MED='Wasabi Ambulance is unavailable. Check its resource name and start order.',
 BUSY='Another robbery is already reserved.',
 CLEAN='Previous guards are still being removed. Retry shortly.',
 SIZE='Check the team size.',
 SAVE='The server could not save the robbery. Check oxmysql in the server console.',
 MONEY='Payment records need administrator review before new starts.',
 REQUEST='A server error blocked this request. Check the server console.',
 INSTANCE='Could not prepare the OneSync instance. Check the server console.',
 GUARDS='Guard deployment failed. Check the server console.',
 CHARACTER='Your character is not loaded. Finish spawning before trying again.'
}
function M.issue(id,code,detail)
 local msg=messages[code] or code
 if not M.throttle(id,'issue',2500) then
  print(('[MW:%s] player=%s %s %s'):format(code,id,msg,detail or ''))
 end
 M.note(id,Config.Name..' • '..code,msg)
end
function M.medRequired()
 return Config.DeathSystem.Enabled and Config.DeathSystem.AutoRevive
end
function M.doctor()
 print(('[MW] Cooldown storage=%s | global=%ds'):format(M.temporaryCooldowns() and 'test-memory' or 'database',M.left('*')))
 print(('[MW] v2.3.0 | online=%s | phase=%s | core=%s | medical=%s | autoRevive=%s | active=%s'):format(
  tostring(M.online==true),M.block or 'ready',M.core() or 'missing',M.med() or 'missing',tostring(M.medRequired()),M.active and M.active.id or 'none'))
 for _,name in ipairs({'oxmysql','ox_lib','qbx_core','qb-core','wasabi_ambulance_v2','wasabi_ambulance','ox_target','qb-target','ox_inventory'}) do
  print('[MW] '..name..' = '..GetResourceState(name))
 end
 if M.lastFault then print('[MW] Last fault: '..M.lastFault) end
end
function M.fault(where,e)
 M.lastFault=where..' | '..tostring(e)
 print('[MW] '..M.lastFault)
end
RegisterCommand(Config.Commands.Doctor,function(id)
 if id~=0 then return end
 M.doctor()
 if not M.dbReady then return print('[MW] Waiting for MySQL.ready') end
 local ok,err=pcall(M.schema,false)
 if not ok then M.fault('schema',err) else print('[MW] All four table layouts readable') end
end,true)

RegisterCommand(Config.Commands.ResetTest,function(id)
 if id~=0 then return end
 if not M.temporaryCooldowns() then return print('[MW] Reset is only available with temporary localhost cooldowns.') end
 if not M.online or M.active or next(M.recovering) then
  return print('[MW] Wait for startup, the current session and medical recovery to finish.')
 end
 M.cd={}
 print('[MW] Temporary cooldowns cleared. Close and reopen the heist menu.')
end,true)

RC={prefix='lx_scripts_merry_whether_v2:',guards={},targets={}}
function RC.on(k,fn) RegisterNetEvent(RC.prefix..k,fn) end
function RC.emit(k,...) TriggerServerEvent(RC.prefix..k,...) end
function RC.focus(on)
 SetNuiFocus(on,on)
 RC.focused=on
end
function RC.ui(k,d)
 SendNUIMessage({event=k,data=d})
end

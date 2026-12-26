function RC.blocked()
 local st=LocalPlayer.state
 return IsPedCuffed(PlayerPedId()) or st.cuffed or st.restrained or st.unconscious or RC.dead()
end
RC.on('note',function(msg) lib.notify(msg) end)

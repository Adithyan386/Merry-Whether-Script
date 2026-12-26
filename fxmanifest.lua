fx_version 'cerulean'
game 'gta5'
lua54 'yes'
author 'LX scripts Merry whether V2'
name 'LX scripts Merry whether V2'
description 'LX scripts Merry whether V2 - Solo and squad heist'
version '2.3.0'
dependencies { '/onesync', 'ox_lib', 'oxmysql' }
shared_scripts { '@ox_lib/init.lua', 'config.lua', 'locales/en.lua' }
client_scripts {
 'client/main.lua','bridge/client/framework.lua','bridge/client/ambulance.lua','bridge/client/target.lua',
 'client/nui.lua','client/team.lua','client/combat.lua','client/npc.lua','client/timer.lua',
 'client/killfeed.lua','client/death.lua','client/cleanup.lua','client/target.lua'
}
server_scripts {
 '@oxmysql/lib/MySQL.lua','server_config.lua','bridge/server/framework.lua',
 'bridge/server/inventory.lua','bridge/server/ambulance.lua','server/webhook.lua',
 'server/diagnostics.lua','server/database.lua','server/cooldown.lua','server/validation.lua','server/team.lua',
 'server/cleanup.lua','server/statistics.lua','server/npc.lua','server/waves.lua',
 'server/rewards.lua','server/timer.lua','server/sessions.lua','server/main.lua'
}
ui_page 'html/index.html'
files {'html/*.html','html/*.css','html/*.js','html/assets/icons/*','html/assets/sounds/*','html/assets/fonts/*'}

local handlers={}
local calls=0
RC={lastSid='session-1',on=function(name,cb) handlers[name]=cb end}
Config={LocalTest=true,DeathSystem={RespawnLocation={x=232.9252,y=-782.2129,z=30.3114,w=356.7282},Health=200,Armour=0}}
function RequestCollisionAtCoord()end
function PlayerPedId()return 22 end
function IsEntityDead()return true end
function NetworkResurrectLocalPlayer(x,y,z,h)
 assert(x==232.9252 and y==-782.2129 and z==30.3114 and h==356.7282)
 calls=calls+1
end
function ClearPedTasksImmediately()end
function ClearPedBloodDamage()end
function SetEntityHealth(p,h)assert(p==22 and h==200)end
function SetPedArmour(p,a)assert(p==22 and a==0)end
dofile('bridge/client/ambulance.lua')
source=0
handlers.testRevive('session-1')
source=65535
handlers.testRevive('old')
Config.LocalTest=false
handlers.testRevive('session-1')
assert(calls==0)
Config.LocalTest=true
handlers.testRevive('session-1')
handlers.testRevive('session-1')
assert(calls==1)
print('PASS native client recovery mock, server origin, session and duplicate guards')

"""From resource root with Python Playwright and Chromium installed."""
from pathlib import Path
from playwright.sync_api import sync_playwright
config=dict(ui=dict(Title='LX scripts Merry whether V2',Section='Operations',Currency='$',TickMs=150,StartSolo='Start Solo',CreateTeam='Create Team',Invite='Invite closest player',StartRobbery='Start robbery',Success='MISSION SUCCESSFUL',Failed='MISSION FAILED',Description='Hold the docks. Defeat every wave and keep your leader alive.',Gold='#FFC107',Vitals=True,Scale=1,ScoreSeconds=25),
 timer=dict(Enabled=True,SoloDuration=600,TeamDuration=900,Position='top-center',WarningTime=300,CriticalTime=60,ShowWave=True,ShowRemainingNPC=True,ShowTeamAlive=True,ShowProgressBar=True),
 kill=dict(HeadshotEnabled=True,BodyshotEnabled=True,Enabled=True,Position='bottom-center',Duration=1800,ShowKillCounter=True,ShowKillStreak=True),
 diff=[dict(Label=k) for k in ['Medium - Hard','Hard','Very Hard','Extreme']],team=dict(MinPlayers=2,MaxPlayers=4,RequireReady=True),
 waves=dict(TotalWaves=5,NPCPerWave=20),reward=dict(SoloReward=100000,TeamReward=400000,TeamRewardPerPlayer=False,MoneyType="black_money"))
rows=[dict(id=i,name='LX Operator '+str(i),status='Alive',lead=i==1,ready=True,kills=25,head=15,body=10,other=0,best=7,deaths=0,waves=5,streak=4,reward=100000,payment='paid',hp=200,armour=30) for i in range(1,5)]
with sync_playwright() as pw:
 b=pw.chromium.launch(args=['--no-sandbox'])
 p=b.new_page()
 errors=[]
 p.on('pageerror',lambda e:errors.append(str(e)))
 import json
 p.add_init_script('window.GetParentResourceName=()=>"test";window.fetch=async()=>({json:async()=>('+json.dumps(config)+')})')
 p.goto(Path('html/index.html').resolve().as_uri())
 def send(k,**kwargs):
  p.evaluate('m=>window.postMessage(m,"*")',dict(event=k,data=kwargs))
  p.wait_for_timeout(40)
 cd={'global':0,'personal':0}
 for w,h in [(1920,1080),(2560,1440),(3840,2160),(3440,1440),(1920,1200)]:
  p.set_viewport_size(dict(width=w,height=h))
  send('menu',**cd)
  assert p.get_by_text('Start Solo').is_visible()
  send('invite',name='Player',count=2,seconds=30)
  assert p.get_by_text('Accept').is_visible()
  send('lobby',rows=rows,me=1,seconds=170)
  assert p.get_by_text('Start robbery').is_enabled()
  send('hud',rows=rows,me=1,ms=900000,duration=900,wave=1,remaining=20)
  assert p.locator('main').is_hidden() and p.locator('article h2').inner_text()=='15:00'
  for kind in ['head','body']:send('kill',kind=kind)
  assert p.locator('.hit').count()==2
  send('hud',rows=rows,me=1,ms=55000,duration=900,wave=3,remaining=20)
  assert p.locator('.urgent').is_visible()
  for win in [True,False]:
   send('result',win=win,rows=rows,reason='',total=100,remaining=0,paid=400000,mvp=1,diff='Extreme',elapsed=700,left=200,waves=5,**cd)
   assert p.locator('#hud').is_hidden()
   assert p.locator('main').evaluate('el=>el.scrollWidth<=el.clientWidth+1')
  send('reset')
  assert p.locator('main').is_hidden()
  print('PASS',w,h)
 assert not errors,errors
 b.close()

'use strict'
const $=s=>document.querySelector(s), panel=$('main'),hud=$('#hud'),clock=$('#timer'),feed=$('#feed')
const post=(k,d={})=>fetch('https://'+GetParentResourceName()+'/'+k,{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify(d)}).then(r=>r.json())
const esc=s=>String(s).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;')
const money=n=>esc(C.ui.Currency)+n.toLocaleString('en-US'), pad=n=>String(n).padStart(2,'0')
const time=n=>(n>=3600?pad(Math.floor(n/3600))+':':'')+pad(Math.floor(n/60)%60)+':'+pad(n%60)
const btn=(a,text,cls='',arg='',disabled=false)=>'<button class="'+cls+'" data-a="'+a+'" data-id="'+arg+'" '+(disabled?'disabled':'')+'>'+text+'</button>'
const badge=p=>esc(p.name)+(p.lead?' <b>★ LEADER</b>':'')
let hudInterval
let C,view,closeTimer,interval,prev,world,anchor,delay,expiry
const sound=n=>{const a=new Audio('assets/sounds/'+n+'.wav');a.volume=Math.max(0,Math.min(1,C.ui.SoundVolume));a.play().catch(()=>{})}
function pos(el,s){
 const [y,x]=s.split('-')
 el.style.top=y==='top'?'3vh':'auto'
 el.style.bottom=y==='bottom'?'13vh':'auto'
 el.style.left=x==='center'?'50%':x==='left'?'2vw':'auto'
 el.style.right=x==='right'?'2vw':'auto'
 el.style.transform=x==='center'?'translateX(-50%)':''
}
function close(){
 clearTimeout(closeTimer);clearInterval(interval)
 panel.hidden=true;panel.innerHTML='';view=''
}
function reset(){
 clearInterval(hudInterval);hudInterval=null
 close();world=null;prev=null;feed.innerHTML='';hud.hidden=true
}
function action(a,arg){
 if(a==='close'||a==='decline'||a==='leave')close()
 post('action',{a,arg})
}
panel.onclick=e=>{const b=e.target.closest('button');if(b)action(b.dataset.a,b.dataset.id)}
document.onkeydown=e=>{if(e.key==='Escape'&&view)action(view==='invite'?'decline':view==='lobby'?'leave':'close')}
function open(k,body,accent='var(--gold)'){
 close();view=k;panel.className=k;panel.style.setProperty('--accent',accent)
 panel.innerHTML='<header>◈ &nbsp; '+esc(C.ui.Title)+' &nbsp; / &nbsp; '+esc(C.ui.Section)+' '+btn(k==='invite'?'decline':k==='lobby'?'leave':'close','×')+'</header>'+body
 panel.hidden=false
}
function countdown(n){
 expiry=Date.now()+n*1000
 const tick=()=>{if($('#expires'))$('#expires').textContent=time(Math.max(0,Math.ceil((expiry-Date.now())/1000)))}
 tick();interval=setInterval(tick,250)
}
const cooldown=d=>'<div class="band"><span>Global &nbsp; <b>'+time(d.global)+'</b></span><span>Personal &nbsp; <b>'+time(d.personal)+'</b></span></div>'
function squadShare(n){
 const r=C.reward
 if(r.TeamRewardPerPlayer)return money(r.TeamReward)
 const low=Math.floor(r.TeamReward/n)
 return money(low)+(r.TeamReward%n?'–'+money(low+1):'')
}
function menu(d){
 const disabled=d.busy||d.personal||d.global
 const card=(n,pool,label,a)=>'<div class="card"><small>'+label+' &nbsp; / &nbsp; '+(n===1?'01':n+'–'+C.team.MaxPlayers)+' OPERATORS · '+time(n===1?C.timer.SoloDuration:C.timer.TeamDuration)+'</small><h2>'+level(n)+(n>1?' → '+level(C.team.MaxPlayers):'')+'</h2><b>'+money(pool)+'</b><span>'+(n===1?'Solo payout':C.reward.TeamRewardPerPlayer?'Per player':squadShare(n)+' each for '+n+' players')+'</span>'+btn(a,n===1?esc(C.ui.StartSolo):esc(C.ui.CreateTeam),n===1?'primary':'','',disabled)+'</div>'
 open('menu','<h1>'+esc(C.ui.Title)+'</h1><p>'+esc(C.ui.Description)+'</p><div class="flex"><label>'+C.waves.TotalWaves+' waves</label><label>'+C.waves.NPCPerWave+' guards / wave</label><label>'+esc(C.reward.MoneyType)+'</label></div><div class="grid">'+card(1,C.reward.SoloReward,'Solo','solo')+card(C.team.MinPlayers,C.reward.TeamReward,'Team','create')+'</div>'+(disabled?'<div class="danger">'+esc(C.busy)+'</div>':'')+cooldown(d))
}
const level=n=>esc((Array.isArray(C.diff)?C.diff[n-1]:C.diff[n]).Label)
function invite(d){
 const n=d.count+1
 open('invite','<h1>'+esc(C.ui.Title)+'</h1><p>'+esc(d.name)+' invited you to join their team.</p><h2>'+level(n)+' · '+squadShare(n)+' each · '+time(C.timer.TeamDuration)+'</h2><div class="band">Team '+d.count+'/'+C.team.MaxPlayers+'<b id="expires"></b></div><nav>'+btn('decline','Decline')+btn('accept','Accept','primary')+'</nav>')
 countdown(d.seconds)
}
function lobby(d){
 const me=d.rows.find(p=>p.id===d.me),n=d.rows.length
 open('lobby','<h1>Team lobby &nbsp; '+n+'/'+C.team.MaxPlayers+'</h1><p>'+level(Math.max(C.team.MinPlayers,n))+' · Est. '+squadShare(Math.max(C.team.MinPlayers,n))+' each · '+time(C.timer.TeamDuration)+' · <b id="expires"></b></p>'+d.rows.map(p=>'<div class="row"><span>'+badge(p)+' <small>#'+p.id+(p.lead?'':' MEMBER')+' · ONLINE</small></span>'+(p.ready?'<strong>READY</strong>':'Waiting')+(me.lead&&!p.lead?btn('kick','Remove','danger',p.id):'')+'</div>').join('')+'<nav>'+btn('leave',me.lead?'Disband':'Leave team','danger')+btn('ready',me.ready?'Unready':'Ready')+(me.lead?btn('invite',esc(C.ui.Invite),'','',n>=C.team.MaxPlayers)+btn('start',esc(C.ui.StartRobbery),'primary','',n<C.team.MinPlayers||(C.team.RequireReady&&!d.rows.every(p=>p.ready))):'')+'</nav>')
 countdown(d.seconds)
}
function result(d){
 reset()
 open('result','<h1>'+(d.win?esc(C.ui.Success):esc(C.ui.Failed))+'</h1><p>'+esc(C.ui.Title)+' · '+esc(d.diff)+' · '+esc(d.reason)+(d.review?' Payment review required':'')+'</p><table><tr>'+['Operator','Kills','Head','Body','Other','Best','Deaths','Waves','Status','Reward'].map(t=>'<th>'+t+'</th>').join('')+'</tr>'+d.rows.map(p=>'<tr>'+[badge(p)+(d.mvp===p.id?' <b>MVP</b>':''),p.kills,p.head,p.body,p.other,p.best,p.deaths,p.waves,p.status,money(p.reward)+'<br><small>'+p.payment+'</small>'].map(x=>'<td>'+x+'</td>').join('')+'</tr>').join('')+'</table><div class="band">Eliminated '+d.total+' · '+d.remaining+' left &nbsp; Waves '+d.waves+'/'+C.waves.TotalWaves+' &nbsp; '+time(d.elapsed)+' elapsed · '+time(d.left)+' left <b>'+money(d.paid)+' paid</b></div>'+cooldown(d)+'<nav><small>Operations report · '+esc(C.reward.MoneyType)+'</small>'+btn('close','Close','primary')+'</nav>',d.win?'var(--green)':'var(--red)')
 closeTimer=setTimeout(()=>action('close'),C.ui.ScoreSeconds*1000)
}
function update(d){
 if(view)close()
 if(world && d.sid===world.sid && d.seq!=null && d.seq<=world.seq)return
 const now=performance.now()
 const same=world && d.sid===world.sid && world.wave>0 && d.wave>0
 const until=now+d.ms
 // New samples may arrive late. Do not rewind a running clock between samples.
 anchor=same && world.running && d.running?Math.min(anchor,until):until
 delay=d.delay!=null?(same && delay?Math.min(delay,now+d.delay):now+d.delay):0
 world=d
 if(hudInterval==null)hudInterval=setInterval(tick,Math.max(50,C.ui.TickMs))
 const me=d.rows.find(p=>p.id===d.me),crew=$('#crew'),k=C.kill,t=C.timer
 hud.hidden=false;clock.hidden=!t.Enabled&&d.wave>0
 crew.hidden=d.rows.length===1
 if(!crew.hidden)crew.innerHTML='<label>Team status</label>'+d.rows.map(p=>'<div>'+badge(p)+' <b>'+p.kills+' K</b><br><small>'+p.status+(C.ui.Vitals&&p.status==='Alive'?' · HP '+p.hp+' / ARM '+p.armour:'')+'</small></div>').join('')
 $('footer').innerHTML=(k.ShowKillCounter?'<span>KILLS <b>'+me.kills+'</b></span><span>HEAD <b>'+me.head+'</b></span><span>BODY <b>'+me.body+'</b></span>':'')+(k.ShowKillStreak?'<span>STREAK <b>'+me.streak+'</b></span>':'')
 $('footer').hidden=!d.wave||(!k.ShowKillCounter&&!k.ShowKillStreak)
 const labels=[t.ShowWave&&'WAVE '+pad(d.wave)+'/'+pad(d.waves||C.waves.TotalWaves),t.ShowRemainingNPC&&'ENEMIES '+d.remaining+(d.pending?' (+'+d.pending+' PENDING)':''),t.ShowTeamAlive&&'TEAM '+d.rows.filter(p=>p.status==='Alive').length+'/'+d.rows.length]
 clock.innerHTML='<label>'+esc(C.ui.Title)+'</label><h2></h2><small>'+(d.wave?labels.filter(Boolean).join(' &nbsp; | &nbsp; '):'PREPARE FOR DEPLOYMENT')+'</small><div id="next"></div>'+(d.wave&&t.ShowProgressBar?'<progress max="'+d.duration+'"></progress>':'')
 tick()
}
function tick(){
 if(!world)return
 const now=performance.now()
 const t=C.timer,left=Math.max(0,(world.running===false?world.ms:anchor-now)/1000),n=Math.ceil(left)
 const final=world.wave&&n<=t.CriticalTime,warn=world.wave&&n<=t.WarningTime
 clock.className=final?'urgent':''
 clock.style.setProperty('--tone',final?(n<=C.timer.FinalSeconds?C.ui.FinalColor:C.ui.CriticalColor):warn?C.ui.WarningColor:C.ui.Gold)
 const digits=$('article h2'),display=time(n)
 if(digits.textContent!==display)digits.textContent=display
 if($('progress'))$('progress').value=left
 const phase=world.phase
 if(phase==='break'){
  const seconds=Math.max(0,Math.ceil((delay-now)/1000))
  $('#next').innerHTML='<b>PAUSED · WAVE '+pad(world.wave+1)+(seconds?' IN '+time(seconds):' DEPLOYING')+'</b>'
 }else if(phase==='deploy'||phase==='confirm'||phase==='ground'){
  $('#next').textContent=phase==='deploy'?'PAUSED · DEPLOYING GUARDS':phase==='confirm'?'CONFIRMING FINAL WAVE':'CHECKING ENTRY ROUTES'
 }
 if(world.wave&&world.running!==false&&prev!==n&&t.PlayWarningSound&&n>0){
  if(n<=C.timer.FinalSeconds)sound('tick')
  else if(n===t.WarningTime||n===t.CriticalTime)sound('warn')
 }
 prev=n
}
function kill(d){
 const k=C.kill,head=d.kind==='head'
 if(!world||!k.Enabled||(head&&!k.HeadshotEnabled)||(d.kind==='body'&&!k.BodyshotEnabled))return
 const el=document.createElement('div')
 el.className='hit '+d.kind
 el.style.setProperty('--tone',head?C.ui.HeadshotColor:C.ui.Gold)
 el.style.setProperty('--life',k.Duration+'ms')
 el.innerHTML='<i></i> '+(head?'HEADSHOT':d.kind==='body'?'BODY SHOT':'ELIMINATION')+'<small>ENEMY ELIMINATED &nbsp; +1 KILL</small>'
 feed.append(el);if(feed.children.length>4)feed.firstChild.remove()
 if(k.SoundEnabled)sound(d.kind)
 setTimeout(()=>el.remove(),k.Duration)
}
const ready=post('init').then(c=>{
 C=c;document.title=C.ui.Title;document.documentElement.style.setProperty('--gold',C.ui.Gold)
 window.onresize=()=>document.documentElement.style.fontSize=Math.min(innerHeight/61,innerWidth/90)*C.ui.Scale+'px'
 window.onresize();pos(clock,C.timer.Position);pos(feed,C.kill.Position)
})
window.addEventListener('message',async({data:m})=>{
 await ready
 const fn={menu,invite,lobby,result,hud:update,kill,close,reset}[m.event]
 if(typeof fn==='function')fn(m.data)
})

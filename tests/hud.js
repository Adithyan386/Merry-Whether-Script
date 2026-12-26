// Run with node tests/hud.js from the resource folder.
const vm=require('node:vm'),assert=require('node:assert/strict')
let intervals=new Set(),message
const elements=new Map()
function element(key){
 if(!elements.has(key))elements.set(key,{style:{setProperty(){}}})
 return elements.get(key)
}
const config={ui:{Scale:1,Title:'Custom & Heist',Section:'Operations',Currency:'$',TickMs:150,StartSolo:'Start alone',CreateTeam:'New team'},kill:{Position:'bottom-center'},timer:{Enabled:true,Position:'top-center'},waves:{TotalWaves:5}}
const context={document:{documentElement:element('root'),querySelector:element},
 window:{addEventListener(k,cb){message=cb}},innerHeight:1080,innerWidth:1920,
 GetParentResourceName:()=>'lx_scripts_merry_whether_v2',fetch:async()=>({json:()=>config}),
 performance:{now:()=>0},setInterval(fn){let id={fn};intervals.add(id);return id},
 clearInterval:id=>intervals.delete(id),clearTimeout}
vm.runInNewContext(require('node:fs').readFileSync('html/app.js','utf8'),context)
async function test(){
 assert.equal(intervals.size,0)
 Object.assign(config,{diff:[{Label:'A'},{Label:'B'}],team:{MinPlayers:2,MaxPlayers:2},reward:{SoloReward:1,TeamReward:2},waves:{TotalWaves:5,NPCPerWave:20}})
 config.timer.SoloDuration=600;config.timer.TeamDuration=900
 await message({data:{event:'menu',data:{global:0,personal:0}}})
 assert.equal(context.document.title,'Custom & Heist')
 assert.ok(element('main').innerHTML.includes('Custom &amp; Heist'))
 assert.ok(element('main').innerHTML.includes('Start alone'))
 assert.ok(element('main').innerHTML.includes('New team'))
 console.log('PASS custom brand, escaped title and configurable controls')
 for(let seq=1;seq<=3;seq++){
  await message({data:{event:'hud',data:{sid:'a',seq,wave:1,me:1,ms:600000,rows:[{id:1,status:'Alive'}]}}})
  assert.equal(intervals.size,1)
  assert.ok(element('#timer').innerHTML.includes('Custom &amp; Heist'))
  assert.equal(element('article h2').textContent,'10:00')
 }
 await message({data:{event:'reset'}})
 assert.equal(intervals.size,0)
 console.log('PASS one HUD timer while active, zero after reset')
}
test().catch(e=>{console.error(e);process.exitCode=1})

// Validate all lines, return visits, branch receipts and pairs of routes.
import {readFileSync} from 'node:fs'
import {resolve} from 'node:path'
import {review,root} from './local_review.mjs'

const version = readFileSync(resolve(root,'project.godot'),'utf8').match(/^config\/version="([\d.]+)"/m)[1]
const desk = readFileSync(resolve(root,'build','AfterClass-v'+version+'-Readthrough.html'),'utf8')

function exercise(){
 const result=document.createElement('pre')
 result.id='check-done'
 const ok=(valid,label)=>{if(!valid)throw Error(label)}
 const click=id=>document.getElementById(id).click()
 const type=(id,value)=>{
   const node=document.getElementById(id)
   node.value=value
   node.dispatchEvent(new Event(node.tagName==='INPUT'?'input':'change'))
 }
 try{
  ok(seq.length>0&&runs.length===8,'no content')
  ok(data.count===data.exact+data.forms.template&&Object.values(data.forms).reduce((a,b)=>a+b,0)===data.count,'index counters')
  for(const r of runs)for(const rows of Object.values(r.content))for(const row of rows){
   const key=sourceKey(row),kind=data.kind[key];
   ok(kind&&data.source[key]?.every(path=>/^scripts\/.+\.gd:\d+$/.test(path))&&data.source[key]?.length>0,'source '+row[1])
   if(kind.kind==='template')ok(kind.pattern.replace('%s',kind.value)===key,'format '+row[1])
   if(row[4])ok(kind.kind==='choice'&&kind.decisions.every(x=>x.to.length===2&&x.at.length),'choice '+row[1])
  }
  const desktop=document.documentElement
  const fits=()=>desktop.scrollWidth<=innerWidth+1&&$('scroll').scrollWidth<=$('scroll').clientWidth+1
  ok(fits(),'first layout')
  ok(document.querySelectorAll('button.ch').length===chapters.length,'chapters')
  const group=runs.map(r=>r.title)
  ok(group.every((x,n)=>group.indexOf(x)===n),'ends')
  for(let i=0;i<runs.length;i++){
   const unused=seq.flatMap(s=>get(i,s.id)).map(v=>v[2]).sort((x,y)=>x-y)
   ok(unused.length===runs[i].length&&unused.every((n,j)=>j+1===n),'lost utterance')
   for(let j=i+1;j<runs.length;j++){
    for(const s of seq){
     const l=get(i,s.id),r=get(j,s.id), pairs=compare(l,r)
     ok(pairs.filter(t=>t[0]).every((p,k)=>p[0]===l[k])&&pairs.filter(t=>t[0]).length===l.length,'left diff order')
     ok(pairs.filter(t=>t[1]).every((p,k)=>p[1]===r[k])&&pairs.filter(t=>t[1]).length===r.length,'right diff order')
     ok(pairs.every(([x,y,d])=>d||same(x,y)),'false match')
    }
   }
  }
  const blanks=seq.find(s=>runs.filter((_,i)=>get(i,s.id).length).length>=2&&runs.filter((_,i)=>!get(i,s.id).length).length>=2)
  const eligible=runs.map((_,i)=>i)
  const dry=eligible.filter(i=>!get(i,blanks.id).length)
  const heard=eligible.filter(i=>get(i,blanks.id).length)
  type('a',dry[0]);type('b',dry[1]);openPage(locate(blanks.id))
  ok(document.querySelectorAll('#grid .missing:not(.pickups) button').length===heard.length,'alternative readers')
  document.querySelector('.missing:not(.pickups) button').click()
  ok(a===heard[0]&&b===dry[1]&&!!get(a,blanks.id).length&&document.activeElement.id==='a','fill left')
  document.querySelector('.missing:not(.pickups) button').click()
  ok(a===heard[0]&&b===heard[1]&&!document.querySelector('.missing:not(.pickups)')&&document.activeElement.id==='b','fill right')
  if(Object.keys(data.notes||{}).length){
    openPage(locate('apricot'))
    const tiny=document.querySelectorAll('.pickups button')
    ok(tiny.length===2,'two neighbours')
    tiny[0].click()
    ok($('detail').open&&$('text').querySelector('.twice').open,'read one small scene')
    const previous=$('text').querySelector('.twice summary').textContent
    $('text').querySelector('.stops button').click()
    ok($('text').querySelector('.twice summary').textContent!==previous,'change a small scene')
    click('close')
    ok(seq[idx].id==='apricot','side reading did not skip')
  }
  {
   const route=runs.findIndex(r=>r.flags.photo_spoken),words='那给我洗两张。'
   type('a',String(route));type('b','0')
   const first=get(route,'studio').find(row=>row[1]===words)
   jumpToRow(route,first[2])
   const share=new URLSearchParams(location.hash.slice(1))
   ok(share.get('at')==='a-'+first[2]&&restoreLine(share)===route+'-'+first[2],'link to a line')
   share.set('at','a-999999')
   ok(restoreLine(share)===-1,'stale line')
   for(const next of ['goodbye','studio']){
    document.querySelector('.cell.focus').click()
    const again=document.querySelectorAll('#text .reprise')
    ok(again.length===1&&again[0].textContent.includes(seq[locate(next)].name),'same speaker and line')
    again[0].click()
    ok(!$('detail').open&&seq[idx].id===next&&document.querySelector('.cell.focus .words').textContent===words&&a===route,'return within one story')
   }
   type('a','0');type('b',String(route))
   jumpToRow(route,first[2])
   const reverse=new URLSearchParams(location.hash.slice(1))
   ok(reverse.get('at')==='b-'+first[2]&&restoreLine(reverse)===route+'-'+first[2],'link to right column')
   reverse.set('scene','goodbye')
   ok(restoreLine(reverse)===-1,'cross-scene anchor')
  }
  type('a','1')
  type('b','3')
  openPage(locate('eaves'))
  click('compare')
  ok(!document.querySelector('#grid .pair:not(.diff)')&&$('grid').textContent.includes('车站'),'diff filter')
  click('reply')
  ok(document.querySelectorAll('#grid .pick').length===2&&$('grid').textContent.includes('寄给你'),'choices')
  document.querySelector('button.cell').click()
  ok($('detail').open&&$('text').textContent.includes('车站'),'receipt')
  ok(document.querySelectorAll('.reply').length===2&&document.querySelectorAll('.reply .via').length===2&&$('text').textContent.includes('rain_mail')&&$('text').textContent.includes('!coach_morning'),'two destinations')
  document.querySelector('.reply:not(.used) .via').click()
  ok(!$('detail').open&&document.querySelector('.cell.focus')&&mode==='full','live continuation')
  click('switch')
  ok(a===3&&b===1,'switch')
  click('full')
  type('actor','陈小满')
  ok(current.length>0&&Array.from(document.querySelectorAll('#grid .pair')).every(p=>p.textContent.includes('陈小满')),'character')
  type('q','空相框')
  ok($('grid').textContent.includes('空相框')&&document.querySelector('.hit'),'cross-route search')
  document.querySelector('.hit').click()
  ok(document.querySelector('.cell.focus')?.textContent.includes('空相框'),'context')
  document.querySelector('.focus').click()
  ok($('text').textContent.includes('rain_walk.gd:'),'source match')
  click('close')
  type('q','cat_essay.gd')
  ok($('grid').textContent.includes('星期天'),'file lookup')
  type('q','我把灯停在门房')
  document.querySelector('.hit').click()
  document.querySelector('.cell.focus').click()
  ok($('detail').open&&$('text').textContent.includes('wait_light.gd:')&&$('text').textContent.includes('填入「门房」'),'variable text')
  click('close')
  const twice=decisionList.find(d=>d.origins.some(o=>o.from==='porter_box'))
  ok(twice.origins.length===2,'same wording has two prompts')
  for(const id of ['gatehouse','receipt']){
   const hit=twice.both[0].find(r=>r.id===id)
   jumpToRow(hit.route,hit.n)
   document.querySelector('.cell.focus').click()
   const lines=$('text').textContent
   ok(lines.includes(id==='gatehouse'?'porter_sentence':'!wake')&&!lines.includes(id==='gatehouse'?'!wake':'porter_sentence'),'wrong reply source '+id)
   ok(document.querySelectorAll('.reply .via').length===twice.both.flat().filter(r=>r.id===id).length,'sibling destinations '+id)
   click('close')
  }
  type('q','<script language=demo>')
  ok(!document.querySelector('#subject script')&&!document.querySelector('.hit'),'untrusted query')
  type('q','')
  click('routes')
  ok($('detail').open&&document.querySelectorAll('details').length===runs.length,'route data')
  for(const [i,d] of document.querySelectorAll('details').entries()){
   const links=[...d.querySelectorAll('.stops button')],order=runs[i].order;
   ok(links.length===order.length&&links.every((el,j)=>byNumber[i][el.dataset.at].id===order[j]),'reading order '+i)
  }
  const farm=runs.findIndex(r=>r.family),firstStreet=visits[farm].findIndex(v=>v.id==='longstreet');
  const back=visits[farm].findIndex(v=>v.id==='longstreet'&&v.again);
  ok(firstStreet>0&&back>firstStreet,'visiting street twice')
  const reprise=document.querySelectorAll('details')[farm].querySelectorAll('.stops button')[back]
  ok(reprise.classList.contains('again'),'mark return')
  reprise.click()
  ok(seq[idx].id==='longstreet'&&document.querySelector('.cell.focus'),'return to second visit')
  document.querySelector('.cell.focus').click()
  document.querySelector('.previous-visit').click()
  ok(seq[idx].id===visits[farm][back-1].id&&document.querySelector('.cell.focus'),'preceding memory')
  document.querySelector('.cell.focus').click()
  document.querySelector('.next-visit').click()
  ok(seq[idx].id==='longstreet'&&document.querySelector('.cell.focus'),'continue after visit')
  click('routes')
  click('join-porter')
  ok(runs[a].flags.porter_asked==='hear'&&runs[b].flags.porter_asked==='hush'&&seq[idx].id==='gatehouse'&&$('grid').textContent.includes('吴秋兰'),'day meeting')
  ok(runs[a].pages.includes('gatehouse')&&!runs[a].pages.includes('player'),'separate meeting')
  click('routes')
  click('join-dawn')
  ok(runs[a].flags.bean_call==='mum'&&runs[b].flags.bean_call==='name'&&seq[idx].id==='beanmorning'&&$('grid').textContent.includes('秋兰'),'Xiaoman')
  ok(runs[a].flags.bean_song.length===4 && runs[b].flags.bean_song.length===3,'morning call')
  click('routes')
  click('join-creek')
  ok(runs[a].flags.creek_leaf==='send'&&runs[b].flags.creek_leaf==='keep'&&seq[idx].id==='waterlane'&&$('grid').textContent.includes('芦苇'),'willow')
  ok(runs[a].flags.creek_first==='borrow'&&runs[b].flags.creek_first==='sold','questions')
  click('routes')
  click('join-photo')
  ok(runs[a].flags.photo_for==='door'&&runs[b].flags.photo_for==='glass'&&seq[idx].id==='studio','two walks home')
  click('routes')
  click('join-spoons')
  ok(seq[idx].id==='peachyard'&&[a,b].every(i=>runs[i].flags.peach_out&&runs[i].flags.peach_served),'supper in the yard')
  click('routes')
  click('join-ceiling')
  ok(runs[a].flags.jar_seen==='bus'&&runs[b].flags.jar_seen==='whale'&&seq[idx].id==='dorm','two ceilings')
  click('routes')
  click('join-parcel')
  ok(runs[a].flags.batch_for==='me'&&runs[b].flags.batch_for==='them'&&seq[idx].id==='moonoven','two addresses')
  click('routes')
  click('join-pear')
  ok(seq[idx].id==='halfstorey'&&$('grid').textContent.includes('这回可得等我')&&$('grid').textContent.includes('远然——收！'),'kept promise')
  click('routes')
  click('join-river')
  ok(runs[a].family&&runs[b].family&&seq[idx].id==='nightline'&&$('grid').textContent.includes('姑姑'),'family compare')
  type('q','lane_knock')
  document.querySelector('.hit').click()
  ok(runs[a].family||runs[b].family,'find family answers')
  click('branches')
  const count=decisionList.length
  ok(count>0&&count===Object.keys(data.replies).length&&count===document.querySelectorAll('.fork').length,'decision count')
  ok(document.querySelectorAll('.fork .via').length===data.forms.choice,'all choice receipts')
  for(let n=0;n<=2;n++){
    type('degree',n)
    const entries=[...document.querySelectorAll('.fork')]
    ok(entries.length===decisionList.filter(d=>d.seen===n).length&&entries.every(row=>Number(row.dataset.seen)===n),'degree filter')
  }
  if(Object.keys(data.notes||{}).length){
    type('degree',3)
    const cases=Object.values(data.notes)
    ok(cases.length===5&&decisionList.every(d=>d.seen===2||d.note),'side answers missing')
    ok(document.querySelectorAll('.fork .twice').length===cases.length,'side views')
    for(const [key,note] of Object.entries(data.notes)){
      type('origin-find',note.title)
      const box=document.querySelector('.fork .twice')
      ok(box&&document.querySelectorAll('.fork').length===1,'short scene '+note.title)
      box.querySelector('summary').click()
      ok(box.open&&box.querySelectorAll('.take').length===2,'two sides')
      for(const [n,take] of note.sides.entries()){
        ok(take.lines[take.chosen][1]===key.split('|')[n]&&take.chosen+1<take.lines.length,'answer and consequence')
        const rows=box.querySelectorAll('.take')[n].querySelectorAll('p')
        ok(rows.length===take.lines.length&&rows[take.chosen].classList.contains('written'),'transcript length')
        ok([...rows].every((p,i)=>p.textContent===take.lines[i].join('')&&p.title.startsWith('scripts/')),'source labels')
      }
      ok($('detail').scrollWidth<=$('detail').clientWidth+1,'short scene width')
    }
    type('origin-find','')
  }
  type('degree',-1)
  type('origin-find','lane_knock')
  ok(document.querySelectorAll('.fork').length===1&&document.querySelectorAll('.fork .reply').length===2,'route pair')
  ok(document.querySelectorAll('.fork .via').length===2&&$('text').textContent.includes('lane_ladle'),'two family receipts')
  document.querySelector('.fork .via').click()
  ok(!$('detail').open&&seq[idx].id==='nightline'&&document.querySelector('.cell.focus .pick'),'return to answer')
  click('branches')
  type('origin-find','<script>')
  ok(!$('text').querySelector('script')&&document.querySelectorAll('.fork').length===0,'search injection')
  type('origin-find','fair_keep')
  type('origin-find','fair_gift')
  ok(document.querySelectorAll('.fork').length===1&&document.querySelectorAll('.fork .via').length===6,'fair sources')
  click('close')
  for(let i=0;i<seq.length;i++){
    openPage(i)
    ok(fits(),'layout '+innerWidth+' '+seq[i].id)
    ok($('stage').textContent===seq[i].id&&$('subject').textContent===seq[i].name,'page title')
    ok(document.querySelector('.jump.on'),'no active entry')
  }
  ok($('next').disabled,'end')
  click('before')
  ok(idx===seq.length-2,'prev')
  click('next')
  click('forward')
  ok(differences[idx],'jump')
  result.textContent='DESK_PASS '+seq.length+' scenes, '+runs.length*(runs.length-1)/2+' comparisons, '+decisionList.length+' decisions, '+data.count+' lines, viewport '+innerWidth
 }catch(e){result.textContent='DESK_FAIL '+String(e)}
 document.body.replaceChildren(result)
}

review('desk',desk,exercise,/^DESK_PASS /,['1440,900','1024,740','620,810'])

// The browser's test copy in .test sits beside the original captures.
// Verify the corresponding copies in the output by digest, independently.
import {readFileSync,statSync} from 'node:fs'
import {resolve} from 'node:path'
import {createHash} from 'node:crypto'
import assert from 'node:assert/strict'
import {review,root} from './local_review.mjs'

const version=readFileSync(resolve(root,'project.godot'),'utf8').match(/^config\/version="([\d.]+)"/m)[1]
const base=resolve(root,'build','AfterClass-v'+version+'-Stills')
const album=readFileSync(resolve(base,'index.html'),'utf8')
const manifest=JSON.parse(album.match(/<script type="application\/json" id="frames">(.*?)<\/script>/s)[1])
const file=resolve(root,'build','AfterClass-v'+version+'-Readthrough.html')
const data=JSON.parse(readFileSync(file,'utf8').match(/<script id="trace" type="application\/json">(.*?)<\/script>/s)[1])
assert.equal(version,manifest.version)
for(const [name,suffix] of [['movie','FirstDay'],['borrowed','Borrowed'],['returnTrip','ReturnTrip'],['fourth','Fourth'],['gate','Gate'],['seat','Seat']]){
 if(!manifest[name])continue
 assert.equal(manifest[name],'../AfterClass-v'+version+'-'+suffix+'.mp4')
 assert.ok(statSync(resolve(base,manifest[name])).isFile())
}
assert.ok(!manifest.take||/^[a-f0-9]{7,40}(-[a-z0-9]+)?$/.test(manifest.take))
const src=manifest.take?resolve(root,'.test','verified-'+manifest.take,'.test'):resolve(root,'.test')
for(const area of ['bus','newmate','lastdesk','studio','dorm','peachyard','apricot','homebus','moonoven','halfstorey'])assert.ok(manifest.photos.some(p=>p.scene===area),area)
for(const p of manifest.photos){
 assert.match(p.shot,/^[a-z0-9_]+$/)
 const leaves={byway_stable_page_1280:['apricot','J　F'],byway_pipe_kept:['apricot','J　F　Z'],byway_ember_page0:['yardmeal','J　F　Z'],byway_word_letter:['beanmorning','J　F　End'],
  byway_lamp_note2:['dorm','J　F　Z'],byway_jan_roll:['apricot','J　F　Tab'],byway_jan_roll_done:['halfstorey','J　F']}
 if(Object.hasOwn(leaves,p.shot)){
  assert.deepEqual([p.scene,p.keys],leaves[p.shot])
 }else if(p.keys.startsWith('J　'))assert.match(p.keys,/^J　[0-9LYKTG]　E$/)
 if(p.compare){
  assert.match(p.compare.key,/^[a-z0-9_]+$/)
  const z=readFileSync(resolve(base,p.compare.key+'.png'))
  assert.equal(createHash('sha256').update(z).digest('hex'),p.compare.sha,p.compare.key)
  assert.ok(p.compare.width>950&&p.compare.height>530)
 }
 for(const dir of [base,src]){
  const photo=readFileSync(resolve(dir,p.shot+'.png'))
  assert.equal(createHash('sha256').update(photo).digest('hex'),p.sha,p.shot)
 }
 const [to,hash]=p.href.split('#')
 assert.equal(resolve(base,to),file)
 const q=new URLSearchParams(hash)
 assert.equal(q.get('scene'),p.scene)
 if(['byway_shop_fourth','byway_gate_copies'].includes(p.shot)){
  const [played,other]=['a','b'].map(side=>data.scans.find(r=>r.title===q.get(side)))
  assert.ok(played.flags.photo_spoken&&!played.family&&!other.family&&!other.flags.photo_spoken&&played.flags.photo_for===other.flags.photo_for)
  const row=played.content[p.scene].find(line=>'a-'+line[2]===q.get('at'))
  assert.deepEqual(row.slice(0,2),['陈小满','那给我洗两张。'])
  assert.ok(played.content.goodbye.some(line=>line[1]===row[1]&&line[0]===row[0]))
  assert.ok(!other.content.goodbye.some(line=>line[1]===row[1]))
 }
 if(p.shot.startsWith('byway_gate_')||p.shot==='dorm_reserve'){
  const reel=data.scans.find(r=>r.title===q.get('a'))
  const match=reel.content[p.scene].find(line=>'a-'+line[2]===q.get('at'))
  assert.ok(reel.flags.photo_spoken&&match,p.shot)
  if(/_(boat|jar|passes)$/.test(p.shot))assert.equal(match[3],p.shot.slice(6))
  if(p.scene==='dorm')assert.equal(match[3],'dorm_ticket')
  if(p.shot==='byway_gate_two')assert.ok(reel.flags.dorm_ticket&&match[1].includes('操场上有两个你'))
  if(p.scene==='lastglass')assert.ok(reel.flags.gate_boat&&match[1].includes('两只篮筐'))
 }
 if(q.has('note'))assert.ok(Object.values(data.notes||{}).some(c=>c.id===q.get('note')&&c.sides.some(s=>s.scene===p.scene)),p.shot+' excerpt')
 for(const side of ['a','b'])if(q.has(side)){
  assert.ok(data.scans.some(r=>r.title===q.get(side)&&r.content[p.scene]?.length),p.shot+' '+side)
 }
}
function exercise(){
 const result=document.createElement('pre')
 result.id='check-done'
 const check=(ok,id)=>{if(!ok)throw Error(id)}
 const key=k=>document.dispatchEvent(new KeyboardEvent('keydown',{key:k,bubbles:true}))
 try{
  const fits=()=>document.documentElement.scrollWidth<=document.documentElement.clientWidth+1
  const initial=document.getElementById('view')
  check(!initial.complete||initial.naturalWidth>0,'cover failed')
  for(let i=0;i<photos.length;i++){
   const p=photos[i]
   check(current===i&&initial.getAttribute('src')===p.shot+'.png','wrong image')
   check($('read').getAttribute('href')===p.href,'wrong page '+i)
   check($('subject').textContent===p.title&&fits()&&$('access').textContent.endsWith(p.keys),'caption '+i)
   check(document.querySelectorAll('nav [aria-current]').length===1,'current chapter')
   const studio=['county_pause','first_map1280','personal_town','byway_studio_front','byway_studio_models','byway_shop_pair','byway_shop_develop'].includes(p.shot)
   const extra=['byway_shop_one','byway_shop_fourth'].includes(p.shot)
   const film=['byway_gate_write','dorm_reserve','byway_gate_two','byway_gate_one'].includes(p.shot)?seat:p.shot.startsWith('byway_gate_')?gate:extra?fourth:p.shot.startsWith('stamp_')||['rows_still','rows_back','rows_pause'].includes(p.shot)?borrowed:studio?returnTrip:p.section==='末班车'?movie:''
   check($('film').hidden===!film&&(!film||$('film').getAttribute('href')===film),'film '+i)
   check($('compare').hidden===!p.compare,'alternate state '+i)
   if(p.compare){
    $('compare').click()
    check(initial.getAttribute('src')===p.compare.key+'.png'&&fits()&&$('size').getAttribute('href')===p.compare.key+'.png','compare '+i)
    key('c')
    check(initial.getAttribute('src')===p.shot+'.png'&&$('compare').getAttribute('aria-pressed')==='false','return '+i)
   }
   key('ArrowRight')
  }
  check(current===0,'wrap')
  key('ArrowLeft')
  check(current===photos.length-1,'back')
  key('Home')
  $('negative').click()
  check(document.body.classList.contains('large')&&$('reels').parentElement.inert,'zoom')
  key('ArrowLeft')
  key('Escape')
  check(!document.body.classList.contains('large')&&!$('reels').parentElement.inert,'return')
  $('browse').click()
  check(tiles.length===photos.length&&!$('sheets').hidden&&fits(),'sheets')
  tiles[6].click()
  check(current===6&&$('sheets').hidden,'choose a frame')
  for(const b of document.querySelectorAll('nav button')){
   b.click()
   check($('key').textContent===b.textContent&&fits(),'section '+b.textContent)
  }
  result.textContent='STILLS_PASS '+photos.length+' frames at '+innerWidth
 }catch(error){result.textContent='STILLS_FAIL '+String(error)}
 document.body.replaceChildren(result)
}
review('stills',album,exercise,/^STILLS_PASS /,['1440,900','1024,768','640,780','390,740'])

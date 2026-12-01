// CW-NC-01 pilot. Case state is stored in the existing revisioned campaign record.
export const FLAG='bridgeClosurePilot';
export const TITLE='The Bridge That Was Closed';
export const STOPS=Object.freeze({
  watch:Object.freeze([121,134,'RC1']),
  bridge:Object.freeze([133,163,'E011']),
  clerk:Object.freeze([125,164,'APRON:outpost']),
  copy:Object.freeze([107,162,'E030']),
  // Opening chase (Mark, 28 Nov 2026): the lookout runs from the bridge into the yards west of it.
  alley:Object.freeze([121,158,'E029'])
});
const roster=Object.freeze({'WATCH-04':'Nobby','WATCH-03':'Colon'});
export const TRADER='Mr Hobb';
const find=(record)=>record.state.flags[FLAG];
export function closedOpening(record){
  const rounds=record.state.flags.p21PatrolRounds;
  return record.state.chapter>0||rounds?.creditedRoutes?.includes('watch-square-purse')||
    (rounds?.reports||[]).some(r=>r.routeId==='watch-square-purse');
}
export function canOffer(record,mentor){
  return !!find(record)||closedOpening(record)&&Object.hasOwn(roster,mentor)&&!record.pending&&!record.state.flags.p21PatrolRounds?.active;
}
export function standsAt(position,target){
  return Array.isArray(position)&&position[2]===target[2]&&Math.hypot(position[0]-target[0],position[1]-target[1])<1.6;
}
export function validStop(world,target){
  const key=target.slice(0,2).join(',');
  return world.members.get(key)?.has(target[2])&&!world.solid.has(key)&&!world.wet(target);
}
// Runs only when the player asks for this case, never during city startup.
export function resolveStops(world,path){
  const points=Object.values(STOPS);
  return points.every(p=>validStop(world,p))&&points.every((a,i)=>points.every((b,j)=>i===j||path(a,b)?.length>0))?STOPS:null;
}
const LEADS=Object.freeze({
  notice:'The notice carries an upside-down Watch stamp. It diverts carts but names no officer or end time.',
  tally:'The dispatch clerk’s tally shows one trader’s carts arriving early on both mornings when others were diverted. The clerk marked them by the sign on their tailboards: a crooked H.',
  collector:'You saw the collector take money for directions. The payer’s identity was not visible.',
  order:'When the collector returned, they handed back a signed route order. Its trader’s mark, a crooked H, matches the tally.',
  public:'The waiting drivers confirm that the passage is open and that the notice was removed.',
  declaration:'A driver who saw Colon reopen the passage returned with a written order carrying the trader’s mark, a crooked H. The clerk matched it to the tally.',
  lookout:'The lookout was paid a shilling by a man in a carrier’s coat to watch which carts crossed Brass Bridge and tell them the Watch had shut it.',
  copy:'The crease across the stamp is printed in ink. This notice is a copy of another sheet, not evidence that the same person hung it.'
});
export const evidenceText=id=>LEADS[id];
// Jam theme “The Point” (Mark, 1 Dec 2026): you line up the carriers, point the finger at one,
// then point to the evidence that proves it. Wrong points cost the clean-point merit, nothing else.
export const SUSPECTS=Object.freeze([
  Object.freeze({id:'trubb',name:'Mrs Agnes Trubb, greengrocer',key:'townswoman',
    look:'Turned away from the bridge twice this week and furious about it. Her cart says TRUBB & DAUGHTERS in letters a foot high.',
    rebuttal:'“Me? I lost two days of cabbages to that notice! Point that finger somewhere useful, constable.”'}),
  Object.freeze({id:'hobb',name:'Mr Ernest Hobb, carrier',key:'opening-hobb',guilty:true,
    look:'Carrier’s coat, clean boots, and a crooked H painted on his tailboard. He keeps checking his pocket watch.'}),
  Object.freeze({id:'bluntrock',name:'Bluntrock, troll haulier',key:'troll',
    look:'Hauls stone from the quarries. No carrier’s coat ever sewn would go round him. His cart has no mark, just dents.',
    rebuttal:'Bluntrock looks at your finger for a long, slow time. “Dat a finger?” he asks. You lower it.'})
]);
const SHORT=Object.freeze({notice:'the closure notice',tally:'the clerk’s tally',collector:'what you saw the collector do',
  order:'the signed route order',public:'the drivers’ word',declaration:'the driver’s written order',lookout:'what the lookout told you'});
const PROOF=Object.freeze({
  tally:'You hold up the clerk’s tally. Every early cart is marked with a crooked H. You point at the crooked H on Hobb’s tailboard.',
  order:'You hold up the signed route order and point at the mark at the bottom: a crooked H, the same one painted on Hobb’s tailboard.',
  declaration:'You hold up the driver’s written order and point at the mark: a crooked H, the same one painted on Hobb’s tailboard.'});
const DODGE=Object.freeze({
  notice:'“Anyone can nail up a notice, constable. Where’s my name on it?”',
  collector:'“You saw some fellow take a few coins. Did you see my face? No.”',
  public:'“So the bridge is open. Lovely. Nothing to do with me.”',
  lookout:'“A man in a carrier’s coat? Look around you. Half the bridge is wearing one.”'});
// The first point (jam): the carter describes the thief and you point him out at the rail.
export const ONLOOKERS=Object.freeze([
  Object.freeze({id:'eels',name:'Woman with a basket of eels',key:'townswoman',
    look:'Shouting prices at every cart that passes. Both hands full of eels.',
    rebuttal:'She looks at your finger, then offers you an eel. Nobby takes it.'}),
  Object.freeze({id:'lad',name:'Lad by the rail',key:'opening-lookout',thief:true,
    look:'Flat cap pulled low, hands in his pockets. He isn’t looking at the river.'}),
  Object.freeze({id:'student',name:'Student wizard',key:'scholar',
    look:'Reading a book as he walks. He has walked into the rail twice.',
    rebuttal:'“I beg your pardon? I am a student of the Unseen University. I have never stolen anything. I have never even noticed anything.”'}),
  Object.freeze({id:'matches',name:'Match-seller',key:'urchin',
    look:'Bare-headed, freckled, with a tray of matches. Has sold none.',
    rebuttal:'“Weren’t me, mister! I been here all morning. Want some matches? Ha’penny a box.”'})
]);
const sigh=mentor=>mentor==='WATCH-03'?' Sergeant Colon coughs politely into his hand.':' Nobby sucks his teeth.';
const there=(p,s)=>standsAt(p,STOPS[s]);
const action=(id,label,stop)=>({id,label,stop});
export function options(record,mentor,position){
  const c=find(record);
  if(!c)return canOffer(record,mentor)?[action('accept','Take the bridge enquiry','watch')]:[];
  if(record.pending||record.state.flags.p21PatrolRounds?.active)return [];
  if(c.status==='prologue'){
    // The opening: alarm, robbery, chase, first fight, then the lookout talks and the enquiry proper begins.
    const p=c.stage;
    const out=p==='alarm'?[action('alarm','Run for Brass Bridge','watch')]:
      p==='robbery'?[action('carter','Talk to the robbed carter','bridge')]:
      p==='spot'?ONLOOKERS.map(o=>action('spot-'+o.id,'Point at the '+o.name.replace(/^[A-Z]/,x=>x.toLowerCase()),'bridge')):
      p==='cornered'||p==='collar'?[action('collar','Collar the lookout','alley')]:
      p==='fought'?[action('paid','Ask him what he was doing on the bridge','alley')]:[];
    // The alarm is answered wherever you stand; everything else at its stop.
    return out.map(a=>({...a,here:a.id==='alarm'?true:a.id==='paid'?true:there(position,a.stop)||a.stop==='alley'&&!!c.cornerAt&&standsAt(position,[...c.cornerAt])}));
  }
  if(c.status==='filed')return !c.followup&&record.state.night>c.publicReport?.night?[action('copy','Inspect the second notice','copy')]:[];
  if(c.partner!==mentor)return [action('stand-down','Stand down the enquiry','watch')];
  const result=[];
  if(!c.evidence.includes('notice'))result.push(action('notice','Inspect the alleged closure notice','bridge'));
  if(!c.evidence.includes('tally'))result.push(action('tally','Ask the dispatch clerk about the diverted carts','clerk'));
  if(c.evidence.includes('notice')&&!c.choice){
    result.push(action('clear',mentor==='WATCH-03'?'Ask Colon to keep the lane clear; remove the notice':'Remove the notice and let the drivers through','bridge'));
    result.push(action('observe',mentor==='WATCH-04'?'Ask Nobby to blend into the queue; keep watching':'Watch from the side while Colon stays with you','bridge'));
  }
  if(c.choice==='observe'&&!c.evidence.includes('collector'))
    result.push(action('collector','Watch the collector return','bridge'));
  if(c.choice==='observe'&&mentor==='WATCH-04'&&c.evidence.includes('collector')&&!c.evidence.includes('order'))
    result.push(action('order','Watch for the signed route order','bridge'));
  if(c.choice==='observe'&&!c.reopened)
    result.push(action('reopen','End the watch and reopen the passage','bridge'));
  if(mentor==='WATCH-03'&&c.reopened&&c.evidence.includes('public')&&c.evidence.includes('tally')&&!c.evidence.includes('declaration'))
    result.push(action('declaration','Take the driver’s declaration with Colon','clerk'));
  const proof=c.evidence.includes('tally')&&['order','declaration'].some(key=>c.evidence.includes(key));
  // Testers 26 Nov wanted a payoff: with proof in hand you face the trader himself.
  if(c.reopened&&proof&&!c.confront){
    if(!c.lineup)result.push(action('lineup','Line up the carriers and point out who did it','bridge'));
    else if(!c.lineup.pick)for(const s of SUSPECTS)result.push(action('point-'+s.id,'Point at '+s.name,'bridge'));
    else for(const key of c.evidence)if(SHORT[key])result.push(action('prove-'+key,'Point to '+SHORT[key],'bridge'));
  }
  if(c.confront==='fighting')result.push(action('arrest','Go after '+TRADER,'bridge'));
  if(c.confront==='faced'){
    result.push(action('arrest','Arrest him for posing as the Watch','bridge'));
    result.push(action('repay','Make him pay back every carter he turned away','bridge'));
  }
  if(c.reopened&&c.confront!=='faced'&&c.confront!=='fighting'){
    if(!c.confront)result.push(action('file-relief',c.evidence.includes('collector')?'File the reopening and witnessed collection':'File the reopening; organiser unproved','watch'));
    if(proof&&c.confront)result.push(action('file-proved',c.confront==='arrested'?'File the arrest, the signed order and the tally':c.confront==='escaped'?'File the signed order and the tally; Hobb fled':'File the repayment, the signed order and the tally','watch'));
  }
  result.push(action('stand-down','Stand down the enquiry','watch'));
  // Testers 26 Nov: the walk back to Watch Square to file lost people. Reports can be filed at
  // any stop of the enquiry.
  return result.map(a=>({...a,here:/^file-/.test(a.id)?['watch','bridge','clerk'].some(s=>there(position,s)):there(position,a.stop)}));
}
// The opening for a new recruit (and the playtest): starts the case at the alarm.
export function startPrologue(record,mentor){
  if(find(record)||record.pending)return null;
  const next=JSON.parse(JSON.stringify(record));
  next.state.flags[FLAG]={status:'prologue',stage:'alarm',prologue:true,partner:mentor||'WATCH-04',choice:null,evidence:[],reopened:false};
  return next;
}
// The game calls this when the officer catches up with the lookout at the end of his run.
export function corner(record,at){
  const c=find(record);if(c?.status!=='prologue'||c.stage!=='chase')return null;
  const next=JSON.parse(JSON.stringify(record)),d=next.state.flags[FLAG];d.stage='cornered';if(Array.isArray(at))d.cornerAt=at.slice(0,3);return next;
}
// Read a finished fight back into the case (lookout in the opening, Hobb at the end).
export function observe(record){
  const c=find(record);if(!c||record.pending)return null;
  const binding=c.status==='prologue'&&c.stage==='collar'?'opening-lookout':c.confront==='fighting'?'bridge-hobb':null;
  if(!binding)return null;
  const e=(record.encounters||[]).slice(c.encounterStart||0).find(x=>x.binding===binding);if(!e)return null;
  const next=JSON.parse(JSON.stringify(record)),d=next.state.flags[FLAG],won=['arrested','incapacitated','surrendered'].includes(e.subjectStatus)||/arrest|subdued/.test(e.result?.outcome||e.outcome||'');
  if(binding==='opening-lookout'){d.stage='fought';d.lookoutResult=won?(e.subjectStatus||'subdued'):'escaped';}
  else d.confront=won?'arrested':'escaped';
  return next;
}
// Pure transition: the adapter commits the returned record with compare-and-swap.
export function apply(record,{id,mentor,position}){
  const offer=options(record,mentor,position).find(a=>a.id===id);
  if(!offer||!(offer.here??there(position,offer.stop)))return null;
  const next=JSON.parse(JSON.stringify(record)), flags=next.state.flags;
  if(id==='accept'){
    flags[FLAG]={status:'active',partner:mentor,choice:null,evidence:[],reopened:false};
    return {next,message:'Two leads to start: the closure notice at Brass Bridge, or the dispatch clerk on Lower Broad Way. Tap a Walk to … button below. When you arrive, tap the button that appears on the street.'};
  }
  const c=flags[FLAG];
  if(id==='alarm'){c.stage='robbery';return {next,message:'Nobby falls in beside you, grumbling about his tea. Follow the arrow to Brass Bridge.'};}
  if(id==='carter'){c.stage='spot';c.spotWrong=0;return {next,message:'“Young lad, flat cap, been watching every cart that came over. Then he had my purse! He’s still here somewhere, bold as brass.” Point him out.'};}
  if(id.startsWith('spot-')){
    const o=ONLOOKERS.find(x=>'spot-'+x.id===id);
    if(!o.thief){c.spotWrong=(c.spotWrong||0)+1;return {next,message:o.rebuttal+' The carter shakes his head. “Flat cap, I said!”'};}
    c.stage='chase';
    return {next,chase:true,message:'You point. “Oi! You!” The lad in the flat cap bolts west into the yards. After him!'};
  }
  if(id==='collar'){c.stage='collar';c.encounterStart=next.encounters?.length||0;return {next,fight:'opening-lookout',message:'The lad turns, fists up. “Come on then, copper!”'};}
  if(id==='paid'){
    const won=c.lookoutResult!=='escaped';
    c.status='active';delete c.stage;c.evidence=['lookout'];c.choice=null;c.reopened=false;
    return {next,message:(won?'Sat on a crate, nursing his ear, the lad talks. ':'He got away, but he dropped a scrap of paper in the scuffle. ')+'A man in a carrier’s coat paid him a shilling to watch which carts crossed Brass Bridge, and to tell them the Watch had shut it. The Watch never shut it. Now it’s your case: the notice on the bridge, or the dispatch clerk who counts the carts.'};
  }
  if(id==='copy'){c.followup={observed:true,night:next.state.night};return {next,message:LEADS.copy};}
  if(id==='stand-down'){
    delete flags[FLAG];return {next,message:'Enquiry stood down. You can take it again from Watch Square.'};
  }
  if(id==='notice'||id==='tally'||id==='collector'||id==='order'||id==='declaration'){
    c.evidence.push(id);return {next,message:LEADS[id]};
  }
  if(id==='clear'||id==='reopen'){
    if(id==='clear')c.choice='clear';
    c.reopened=true;
    if(id==='clear'&&mentor==='WATCH-03')c.evidence.push('public');
    return {next,message:'The notice is down and the waiting drivers can pass. Report to the Watch when ready.'};
  }
  if(id==='lineup'){
    c.lineup={pick:null,wrong:0};
    return {next,message:'Three carriers are waiting by the rail to collect the morning’s takings. One of them shut this bridge. Point him out.'};
  }
  if(id.startsWith('point-')){
    const s=SUSPECTS.find(x=>'point-'+x.id===id);
    if(!s.guilty){c.lineup.wrong++;return {next,message:s.rebuttal+sigh(mentor)};}
    c.lineup.pick=s.id;
    return {next,message:'“Me?” Mr Hobb laughs, a little too loudly. “On what grounds? Go on, constable. Prove it.” Point to the evidence.'};
  }
  if(id.startsWith('prove-')){
    const key=id.slice(6);
    if(!PROOF[key]){c.lineup.wrong++;return {next,message:(DODGE[key]||'“That proves nothing.”')+sigh(mentor)+' Try another piece of evidence.'};}
    c.confront='faced';c.pointedWith=key;if(c.prologue)c.fightHobb=true;
    return {next,message:PROOF[key]+' The queue goes quiet. “A misunderstanding,” Hobb says, and looks for the nearest alley.'};
  }
  if(id==='arrest'&&c.confront==='fighting'){c.encounterStart=next.encounters?.length||0;return {next,fight:'bridge-hobb',message:TRADER+' is still squaring up by the rail.'};}
  if(id==='arrest'&&c.fightHobb){
    // Hobb puts up a proper fight; the result is read back from the encounter record.
    c.confront='fighting';c.encounterStart=next.encounters?.length||0;
    return {next,fight:'bridge-hobb',message:TRADER+' drops his ledger and swings a cudgel. “No copper’s taking me in!”'};
  }
  if(id==='arrest'){
    c.confront='arrested';
    return {next,message:mentor==='WATCH-04'?TRADER+' bolts for the alley. Nobby, who knows every alley, is already in it. One outstretched foot later, he is under arrest for posing as the Watch.':TRADER+' measures the gap past Sergeant Colon, then measures Sergeant Colon, and comes quietly. He is under arrest for posing as the Watch.'};
  }
  if(id==='repay'){
    c.confront='repaid';
    return {next,message:TRADER+' pays back every carter he turned away, coin by coin, in front of the whole queue. The carters cheer the Watch, which makes a change.'};
  }
  if(id==='observe'){
    c.choice='observe';
    return {next,message:mentor==='WATCH-04'?'Nobby joins the waiting drivers. You can watch the collector or reopen the crossing.':'Colon stays beside you while the queue waits. Watch the collector, or call it off and reopen.'};
  }
  const proved=id==='file-proved';
  c.status='filed';c.filedAt=Date.now();c.outcome=proved?'organiser-proved':c.evidence.includes('collector')?'collector-observed':'passage-reopened';
  c.merit=proved?5:2;
  if(c.prologue&&c.lookoutResult&&c.lookoutResult!=='escaped')c.merit+=1;
  // Pointed at the right man with the right evidence first time.
  if(proved&&c.lineup&&!c.lineup.wrong)c.merit+=1;
  next.state.merit+=c.merit;
  // A future Inquirer edition can rely on these facts alone; no private evidence or name.
  c.publicReport={caseId:'CW-NC-01',passageReopened:true,watchObserved:c.choice==='observe',night:next.state.night};
  const clean=proved&&c.lineup&&!c.lineup.wrong?' Clean point: the right man and the right evidence, first time (+1 merit).':'';
  return {next,message:(proved?(c.confront==='arrested'?'Report filed: '+TRADER+' is charged with posing as the Watch; the signed order and tally prove it. '+c.merit+' merit.':c.confront==='escaped'?'Report filed: '+TRADER+' fled, but the signed order and tally prove he ran the diversion. A warrant is out. '+c.merit+' merit.':'Report filed: '+TRADER+' has repaid the carters; the signed order and tally prove who ran the diversion. '+c.merit+' merit.'):(c.outcome==='collector-observed'?'Report filed: the passage is open and the collection was witnessed. The organiser remains unproved. 2 merit.':'Report filed: the passage is open. The organiser remains unproved. 2 merit.'))+clean};
}

export function createBridgeClosure({city,dialog,box,makeStore,partner,findPath,onChange,showDuty,onFight=()=>{},onChase=()=>{},doc=document}){
  let routes;
  function open(){
    routes=routes||resolveStops(city.world,findPath);
    if(!routes){city.tell('The bridge enquiry is unavailable: a public route could not be verified.');return false;}
    render();return true;
  }
  function render(){
    const store=makeStore(), record=store.read(), mentor=partner(record), c=find(record), pos=city.footPosition?.()||city.position();
    box.replaceChildren();
    const line=(tag,value)=>{const el=doc.createElement(tag);el.textContent=value;box.append(el);};
    const button=(label,handler)=>{const el=doc.createElement('button');el.type='button';el.textContent=label;el.onclick=handler;box.append(el);};
    const pointing=c?.status==='active'&&c.lineup&&!c.confront;
    line('h3',c?.status==='prologue'&&c.stage!=='fought'?'Thief on Brass Bridge!':pointing?'Point the finger':TITLE);
    if(c?.status==='prologue'){
      const say={alarm:'A runner bursts through the Watch House door, out of breath. “Thief! On Brass Bridge! A carter’s just been robbed!” Sergeant Colon jerks a thumb at you. “Well, don’t stand there, recruit. Take Nobby.”',
        robbery:'Follow the arrow to Brass Bridge and find the carter who was robbed.',
        spot:'The carter says: young lad, flat cap, watching every cart. Point him out.',
        chase:'The lookout is running. Keep him in sight and follow him into the yards.',
        cornered:'You’ve run him into a yard with no way out.',collar:'The lad is squaring up. Collar him.',
        fought:c.lookoutResult==='escaped'?'He slipped away, but something fell from his pocket.':'The lad is caught. Ask him what he was really doing on the bridge.'}[c.stage];
      line('p',say||'');
      if(c.stage==='spot'){const list=doc.createElement('ul');for(const o of ONLOOKERS){const item=doc.createElement('li'),b=doc.createElement('b');b.textContent=o.name+'. ';item.append(b,o.look);list.append(item);}box.append(list);}
    }
    else if(!c)line('p','Drivers say the Watch has diverted them away from Brass Bridge. The Watch has no closure on record. Try the bridge notice or the dispatch clerk on Lower Broad Way first.');
    else if(c.status==='filed'){
      line('p',c.outcome==='organiser-proved'?(c.confront==='arrested'?'Filed: '+TRADER+' arrested for posing as the Watch, proved by the written order and the tally.':c.confront==='repaid'?'Filed: '+TRADER+' repaid the carters he turned away, proved by the written order and the tally.':'Filed: the organiser was identified from the written order and the tally.'):(c.outcome==='collector-observed'?'Filed: the passage reopened and the collection was witnessed. The organiser was not proved.':'Filed: the passage reopened. The organiser was not proved.'));
      if(c.followup)line('p',LEADS.copy);
      else if(record.state.night>c.publicReport?.night)line('p','A driver heard that a second notice appeared by Contract Bridge. The Inquirer is asking questions too. You can check it without buying a paper.');
    }
    else {
      line('p',roster[c.partner]+' · '+(c.choice==='observe'&&!c.reopened?'Drivers are still waiting while you observe. End the watch at the bridge before you file.':c.confront==='faced'?TRADER+' is at the bridge with your partner between him and the alley. Decide what happens to him.':c.reopened?'The passage is open. You can file your report.':'Check either lead before deciding what to do about the notice.'));
      if(pointing){
        line('p',c.lineup.pick?'Mr Hobb is waiting, arms folded. Point to the evidence that proves it was him.':'Three carriers wait by the rail. Which one shut the bridge?');
        if(!c.lineup.pick){const list=doc.createElement('ul');for(const s of SUSPECTS){const item=doc.createElement('li'),b=doc.createElement('b');b.textContent=s.name+'. ';item.append(b,s.look);list.append(item);}box.append(list);}
      }
      if(c.evidence.length){const list=doc.createElement('ul');for(const id of c.evidence){const item=doc.createElement('li');item.textContent=evidenceText(id);list.append(item);}box.append(list);}
      if(record.pending||record.state.flags.p21PatrolRounds?.active)line('p','Finish or stand down the current patrol before returning to this enquiry.');
      else if(c.partner!==mentor)line('p','Return with '+roster[c.partner]+', or stand down the enquiry at Watch Square.');
    }
    for(const a of options(record,mentor,pos)){
      if(!(a.here??standsAt(pos,STOPS[a.stop]))){
        const place=a.stop==='watch'?'Watch Square':a.stop==='bridge'?'Brass Bridge approach':a.stop==='copy'?'Contract Bridge approach':'Lower Broad Way dispatch contact';
        if(box.querySelector('[data-case-stop="'+a.stop+'"]'))continue;
        button('Walk to '+place,()=>{
          dialog.close();if(!city.nav(STOPS[a.stop].slice(0,2),STOPS[a.stop][2]))city.tell('The route is blocked. Try from nearby public ground.');else city.tell('On arrival, tap the ✦ button, or open Duty → '+TITLE+'.');
        });box.lastElementChild.dataset.caseStop=a.stop;continue;
      }
      button(a.label,()=>{
        const current=makeStore(), latest=current.read();
        const result=apply(latest,{id:a.id,mentor:partner(latest),position:city.footPosition?.()||city.position()});
        if(!result||!current.replaceRecord(result.next,latest.revision)){city.tell('Your patrol changed. Reopen Duty and try again.');render();return;}
        onChange(result.message);
        if(result.fight){dialog.close();onFight(result.fight);return;}
        if(result.chase){dialog.close();onChase();return;}
        if(a.id==='alarm'){dialog.close();if(!city.nav(STOPS.bridge.slice(0,2),STOPS.bridge[2]))city.tell('Follow the arrow to Brass Bridge.');return;}
        render();line('p',result.message);
      });
    }
    button('Back to Duty',showDuty);
    if(!dialog.open)dialog.showModal();
  }
  return {open};
}

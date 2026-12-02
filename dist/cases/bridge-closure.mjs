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
  declaration:'A driver who came through the reopened passage handed over a written order he bought from a man in a carrier’s coat. It carries the trader’s mark, a crooked H. The clerk matched it to the tally.',
  lookout:'The lookout was paid a shilling by a man in a carrier’s coat to watch which carts crossed Brass Bridge and tell them the Watch had shut it.',
  copy:'The crease across the stamp is printed in ink. This notice is a copy of another sheet, not evidence that the same person hung it.'
});
export const evidenceText=id=>LEADS[id];
// Jam theme “The Point” (Mark, 1 Dec 2026): you line up the carriers, point the finger at one,
// then point to the evidence that proves it. Wrong points cost the clean-point merit, nothing else.
export const SUSPECTS=Object.freeze([
  Object.freeze({id:'trubb',name:'Mrs Agnes Trubb, greengrocer',key:'produce-vendor',
    look:'Turned away from the bridge twice this week and furious about it. Her cart says TRUBB & DAUGHTERS in letters a foot high.',
    rebuttal:'“Me? I lost two days of cabbages to that notice! Point that finger somewhere useful, constable.”'}),
  Object.freeze({id:'hobb',name:'Mr Ernest Hobb, carrier',key:'opening-hobb',guilty:true,
    look:'Carrier’s coat, a ledger under his arm, and a crooked H painted on his tailboard. He keeps checking his pocket watch.'}),
  Object.freeze({id:'bluntrock',name:'Bluntrock, troll haulier',key:'troll',
    look:'Hauls stone from the quarries. His cart has no mark painted on it anywhere, just dents.',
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
  Object.freeze({id:'eels',name:'Woman with a basket of eels',key:'fish-vendor',
    look:'Red headscarf, sharp eyes. Shouting prices at every cart that passes, both hands full of eels.',
    rebuttal:'She looks at your finger, then offers you an eel. Nobby takes it.'}),
  Object.freeze({id:'lad',name:'Lad by the rail',key:'opening-lookout',thief:true,
    look:'Checked flat cap, green jacket, hands in his pockets. He isn’t looking at the river.'}),
  Object.freeze({id:'student',name:'Student wizard',key:'scholar',
    look:'Spectacles, a book open in one hand. He has walked into the rail twice.',
    rebuttal:'“I beg your pardon? I am a student of the Unseen University. I have never stolen anything. I have never even noticed anything.”'}),
  Object.freeze({id:'matches',name:'Match-seller',key:'urchin',
    look:'Patched cap, red scarf, a tray of matches. Has sold none.',
    rebuttal:'“Weren’t me, mister! I been here all morning. Want some matches? Ha’penny a box.”'})
]);
// Jam (2 Dec): each game draws its own lineups from a larger cast, so a replay is a fresh look.
// The thief and Mr Hobb are always in; none of the others match the carter's description or carry
// a crooked H. The draw is stored in the case, so a reload shows the same faces in the same order.
const EXTRA_ONLOOKERS=Object.freeze([
  Object.freeze({id:'apples',name:'Girl with a basket of apples',key:'townswoman',
    look:'Red hood up against the drizzle, a basket of apples on her arm. She is counting them, twice.',
    rebuttal:'“I’m twelve and I sell apples,” she says, with enormous dignity. “Do I look like I nick purses?”'}),
  Object.freeze({id:'barmaid',name:'Barmaid on an errand',key:'tavern-worker',
    look:'Sleeves rolled, hair pinned up, carrying a crate of empties back to the tavern.',
    rebuttal:'“I’ve had four hands on me this morning and none of them were mine. Wrong girl, constable.”'}),
  Object.freeze({id:'apprentice',name:'Apprentice in a velvet cap',key:'p3_human_02',
    look:'Purple velvet cap, purple cloak, very pleased with both. Not a check in sight.',
    rebuttal:'“This cap,” the apprentice says, wounded, “is velvet. Velvet. The carter said checked.”'}),
  Object.freeze({id:'pins',name:'Gnome selling pins',key:'p3_gnome_01',
    look:'About knee high, with a tray of pins and a nose you could hang a coat on.',
    rebuttal:'The gnome looks up at you from roughly the level of your knee. “Do I look young? Do I look like a lad? Do I look tall enough to reach a purse?”'})
]);
const EXTRA_CARRIERS=Object.freeze([
  Object.freeze({id:'barrow',name:'Mr Ned Barrow, coal carter',key:'dockworker',
    look:'Blue knitted hat, coal dust in every line of his face. His tailboard is painted with a black diamond.',
    rebuttal:'“My mark’s a diamond, constable. Black, like the coal. Like your future if you keep pointing at me.”'}),
  Object.freeze({id:'grumbold',name:'Grumbold, dwarf drayman',key:'dwarf',
    look:'Red beard, braided, and a cart of barrels. His tailboard carries a pair of crossed axes.',
    rebuttal:'Grumbold strokes his beard for a long, offended moment. “Crossed axes. Been my mark for forty years. Look again.”'}),
  Object.freeze({id:'silverbeard',name:'Old Silverbeard, carrier',key:'p3_dwarf_01',
    look:'A white beard down to his belt and a helmet older than you. His cart has a horseshoe painted on the back.',
    rebuttal:'“A horseshoe,” Silverbeard says. “For luck. Which you are not having today, lad.”'})
]);
const shuffle=(list,rand)=>{const a=list.slice();for(let i=a.length-1;i>0;i--){const j=Math.floor(rand()*(i+1));[a[i],a[j]]=[a[j],a[i]];}return a;};
function drawCast(fixed,extra,keep,rand=Math.random){
  const decoys=shuffle([...fixed.filter(x=>!x.thief&&!x.guilty),...extra],rand).slice(0,keep);
  return shuffle([...fixed.filter(x=>x.thief||x.guilty),...decoys],rand).map(x=>x.id);
}
const byId=list=>Object.fromEntries(list.map(x=>[x.id,x]));
const ALL_ONLOOKERS=()=>byId([...ONLOOKERS,...EXTRA_ONLOOKERS]),ALL_CARRIERS=()=>byId([...SUSPECTS,...EXTRA_CARRIERS]);
// The faces in this game's lineups (older saves without a draw keep the original four and three).
export function spotCast(c){const all=ALL_ONLOOKERS();return (c?.spotCast||ONLOOKERS.map(o=>o.id)).map(id=>all[id]).filter(Boolean);}
export function carrierCast(c){const all=ALL_CARRIERS();return (c?.lineupCast||SUSPECTS.map(x=>x.id)).map(id=>all[id]).filter(Boolean);}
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
      p==='spot'?spotCast(c).map(o=>action('spot-'+o.id,'Point at the '+o.name.replace(/^[A-Z]/,x=>x.toLowerCase()),'bridge')):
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
  // Jam (2 Dec): with Nobby, watching the collector also catches the signed order, and either
  // choice (clear or observe) can reach the lineup, so no judge misses the finale.
  if(c.choice==='observe'&&mentor==='WATCH-04'&&c.evidence.includes('collector')&&!c.evidence.includes('order'))
    result.push(action('order','Watch for the signed route order','bridge'));
  const proof=c.evidence.includes('tally')&&['order','declaration'].some(key=>c.evidence.includes(key));
  if(c.choice==='observe'&&!c.reopened&&!proof)
    result.push(action('reopen','End the watch and reopen the passage','bridge'));
  if(c.reopened&&c.evidence.includes('public')&&c.evidence.includes('tally')&&!c.evidence.includes('declaration'))
    result.push(action('declaration',mentor==='WATCH-03'?'Take the driver’s declaration with Colon':'Take the driver’s written order to the clerk','clerk'));
  // Testers 26 Nov wanted a payoff: with proof in hand you face the trader himself.
  if((c.reopened||c.choice==='observe')&&proof&&!c.confront){
    if(!c.lineup)result.push(action('lineup','Line up the carriers and point out who did it','bridge'));
    else if(!c.lineup.pick)for(const s of carrierCast(c))result.push(action('point-'+s.id,'Point at '+s.name,'bridge'));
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
  if(id==='carter'){c.stage='spot';c.spotWrong=0;c.spotCast=drawCast(ONLOOKERS,EXTRA_ONLOOKERS,3);return {next,message:'“Young lad, checked flat cap, green jacket. Been watching every cart that came over, then he had my purse! He’s still here, bold as brass.” Point him out.'};}
  if(id.startsWith('spot-')){
    const o=spotCast(c).find(x=>'spot-'+x.id===id);
    if(!o.thief){c.spotWrong=(c.spotWrong||0)+1;c.spotTried=[...(c.spotTried||[]),o.id];return {next,message:o.rebuttal+' The carter shakes his head. “Checked cap, I said! Green jacket!”'};}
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
  if(id==='collector'&&mentor==='WATCH-04'){
    c.evidence.push('collector','order');
    return {next,message:'The collector works back up the queue, taking a coin from each driver “for directions”. Wedged between two carters, Nobby watches him hand one of them a signed route order, and lifts it from the man’s pocket on the way past. “Got something for you,” he says. '+LEADS.order};
  }
  if(id==='notice'||id==='tally'||id==='collector'||id==='order'||id==='declaration'){
    c.evidence.push(id);return {next,message:LEADS[id]};
  }
  if(id==='clear'||id==='reopen'){
    if(id==='clear')c.choice='clear';
    c.reopened=true;
    if(id==='clear')c.evidence.push('public');
    return {next,message:id==='clear'?'The notice is down and the waiting drivers roll through. One of them presses a crumpled order into your hand: “Bloke in a carrier’s coat sold me this. Said it was the only way across.” The dispatch clerk could match its mark to the tally.':'The notice is down and the waiting drivers can pass. Report to the Watch when ready.'};
  }
  if(id==='lineup'){
    c.lineup={pick:null,wrong:0};c.reopened=true;c.lineupCast=drawCast(SUSPECTS,EXTRA_CARRIERS,2);
    return {next,message:mentor==='WATCH-03'?'Sergeant Colon herds the carriers waiting for the morning’s takings into a line by the rail. “Right, recruit. Your collar. Which one?”':'Nobby rounds up the carriers waiting for the morning’s takings and lines them up by the rail. “Go on then. Which one?”'};
  }
  if(id.startsWith('point-')){
    const s=carrierCast(c).find(x=>'point-'+x.id===id);
    if(!s.guilty){c.lineup.wrong++;c.lineup.tried=[...(c.lineup.tried||[]),s.id];return {next,message:s.rebuttal+sigh(mentor)};}
    c.lineup.pick=s.id;
    return {next,message:'“Me?” Mr Hobb laughs, a little too loudly. “On what grounds? Go on, constable. Prove it.” Point to the evidence.'};
  }
  if(id.startsWith('prove-')){
    const key=id.slice(6);
    if(!PROOF[key]){c.lineup.wrong++;c.lineup.triedEvidence=[...(c.lineup.triedEvidence||[]),key];return {next,message:(DODGE[key]||'“That proves nothing.”')+sigh(mentor)+' Try another piece of evidence.'};}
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
  // Jam “The Point”: the lineup screen. Portraits side by side; tap one to see them, then point.
  function lineupStyle(){
    if(doc.getElementById('cw-point-style'))return;
    const st=doc.createElement('style');st.id='cw-point-style';
    st.textContent=`
.cw-said{margin:6px 0 12px;padding:10px 14px;background:#2b2016;color:#f6e9c8!important;opacity:1!important;border-left:4px solid #c79a3e;border-radius:4px;font-style:italic;line-height:1.4;animation:cwSaid .35s ease-out}
@keyframes cwSaid{from{opacity:0;transform:translateY(-6px)}to{opacity:1;transform:none}}
.cw-lineup{display:flex;gap:7px;justify-content:center;flex-wrap:wrap;margin:10px 0 6px}
.cw-pick{position:relative;flex:1 1 0;max-width:92px;min-width:64px;min-height:120px;padding:6px 4px 6px;box-sizing:border-box;border:2px solid #8a6a35;border-radius:8px;
 background:radial-gradient(ellipse at 50% 35%,#5a4430 0%,#2a1e13 75%);color:#f1e2bf;font:600 13px/1.25 Georgia,serif;text-align:center;
 cursor:pointer;transition:transform .15s,box-shadow .15s,border-color .15s;box-shadow:0 3px 8px rgba(0,0,0,.35)}
.cw-pick:hover,.cw-pick:focus-visible{transform:translateY(-3px);border-color:#e0b860;outline:none}
.cw-pick.chosen{border-color:#f2cf73;box-shadow:0 0 0 3px rgba(242,207,115,.45),0 6px 14px rgba(0,0,0,.45);transform:translateY(-4px)}
.cw-pick img{display:block;width:100%;max-width:84px;height:auto;aspect-ratio:84/98;object-fit:contain;margin:0 auto 4px;filter:drop-shadow(0 3px 2px rgba(0,0,0,.5))}
.cw-pick.slip{flex:0 0 132px;max-width:132px;min-height:64px;display:flex;align-items:center;justify-content:center;text-align:center;background:#f3e6c6;color:#3a2a17;border-color:#b0894a;font-weight:normal;text-align:left;padding:10px}
.cw-pick.slip b{display:block;font-size:14px}
.cw-pick.cleared{cursor:default;transform:none}
.cw-pick.cleared>img,.cw-pick.cleared>div:not(.cw-stamp),.cw-pick.cleared>b{opacity:.4;filter:grayscale(.85)}
.cw-stamp{position:absolute;left:50%;top:42%;transform:translate(-50%,-50%) rotate(-14deg);padding:2px 8px;border:3px solid #a3241c;color:#a3241c;
 background:rgba(255,240,220,.85);font:900 15px/1.1 Georgia,serif;letter-spacing:.06em;text-transform:uppercase;white-space:nowrap;border-radius:3px}
.cw-stamp.right{border-color:#1f6b2a;color:#1f6b2a}
.cw-stamp.new{animation:cwStamp .3s cubic-bezier(.2,1.6,.4,1)}
@keyframes cwStamp{from{transform:translate(-50%,-50%) rotate(-14deg) scale(2.2);opacity:0}to{transform:translate(-50%,-50%) rotate(-14deg) scale(1);opacity:1}}
.cw-hand{position:absolute;top:-30px;left:50%;font-size:34px;line-height:1;transform:translateX(-50%);pointer-events:none;animation:cwHand .55s ease-out forwards;text-shadow:0 2px 3px rgba(0,0,0,.5)}
@keyframes cwHand{0%{transform:translate(-50%,-40px) scale(1.4);opacity:0}60%{opacity:1}100%{transform:translate(-50%,0) scale(1);opacity:1}}
.cw-look{min-height:2.6em;margin:6px 4px 4px;padding:8px 10px;border:1px dashed #b0894a;border-radius:6px;background:rgba(255,248,230,.55)}
button.cw-point-now{display:block;margin:8px auto 4px;padding:10px 20px;font:700 17px Georgia,serif;color:#fff4dc;background:#7a2a1c;border:2px solid #d9a64a;border-radius:8px;cursor:pointer}
button.cw-point-now:disabled{opacity:.45;cursor:default}
@font-face{font-family:'CW Anton';src:url('newspapers/assets/anton-latin-400-normal.woff2') format('woff2');font-display:swap}
.cw-end{position:relative;margin:4px 0 10px}
.cw-end-stamp{position:absolute;right:-6px;top:-10px;z-index:2;transform:rotate(9deg);padding:4px 12px;border:4px double #1f6b2a;color:#1f6b2a;background:rgba(250,244,226,.9);
 font:900 20px/1 Georgia,serif;letter-spacing:.08em;animation:cwStampBig .45s cubic-bezier(.2,1.6,.4,1) .25s both}
@keyframes cwStampBig{from{transform:rotate(9deg) scale(2.6);opacity:0}to{transform:rotate(9deg) scale(1);opacity:1}}
.cw-paper{padding:12px 14px 14px;background:#efe6cf url('newspapers/assets/newsprint-sheet.webp') center/cover;color:#231a10;border:1px solid #a58d63;box-shadow:0 4px 12px rgba(0,0,0,.35);
 transform:rotate(-1.2deg);animation:cwPaper .5s ease-out both}
@keyframes cwPaper{from{transform:rotate(-8deg) scale(.85);opacity:0}to{transform:rotate(-1.2deg) scale(1);opacity:1}}
.cw-paper .mast{font:400 15px/1 'CW Anton',Impact,sans-serif;letter-spacing:.08em;text-align:center;border-bottom:2px solid #231a10;padding-bottom:5px;text-transform:uppercase}
.cw-paper .date{font:italic 11px Georgia,serif;text-align:center;margin:3px 0 6px;border-bottom:1px solid #231a10;padding-bottom:3px}
.cw-paper h4{font:400 25px/1.05 'CW Anton',Impact,sans-serif!important;color:#1a120a!important;margin:6px 0;text-transform:uppercase;letter-spacing:.01em}
.cw-paper img{display:block;width:100%;height:auto;margin:6px 0;filter:sepia(.35) contrast(1.05);border:1px solid #6d5a3d}
.cw-paper p{margin:4px 0;font:14px/1.35 Georgia,serif;color:#231a10}
.cw-score{list-style:none;padding:0;margin:10px 0 6px}
.cw-score li{display:flex;justify-content:space-between;gap:8px;padding:5px 2px;border-bottom:1px dotted #a58d63}
.cw-score b{white-space:nowrap}
.cw-verdict{text-align:center;font:700 18px Georgia,serif;margin:10px 0 4px}
.cw-note{margin:-6px 0 10px;padding:0 4px;font:italic 14px/1.35 Georgia,serif;opacity:.8}
.cw-thanks{font-size:14px;font-style:italic;text-align:center;opacity:.85}
@media (prefers-reduced-motion:reduce){.cw-said,.cw-stamp.new,.cw-hand,.cw-pick,.cw-paper,.cw-end-stamp{animation:none;transition:none}}`;
    doc.head.append(st);
  }
  function lineup(people,{prompt,onPoint,stampNew}){
    lineupStyle();
    const row=doc.createElement('div');row.className='cw-lineup';row.setAttribute('role','list');
    const look=doc.createElement('p');look.className='cw-look';look.textContent=prompt;
    const go=doc.createElement('button');go.type='button';go.className='cw-point-now';go.textContent='☛ Point';go.disabled=true;
    let chosen=null,busy=false;
    const choose=(p,el)=>{if(busy||p.cleared)return;if(chosen?.p!==p)sound('page-turn');for(const x of row.children)x.classList.remove('chosen');el.classList.add('chosen');chosen={p,el};
      look.textContent=(p.name?p.name+'. ':'')+(p.look||'');go.disabled=false;go.textContent='☛ Point at '+(p.short||p.name);};
    for(const p of people){
      const el=doc.createElement('div');el.className='cw-pick'+(p.key?'':' slip')+(p.cleared?' cleared':'');el.setAttribute('role','listitem');el.tabIndex=p.cleared?-1:0;
      if(p.key){const img=doc.createElement('img');img.alt=p.name;img.src='assets/characters-drawn-v1/'+p.key+'-portrait.webp';el.append(img);
        const n=doc.createElement('div');n.textContent=p.label||p.name;el.append(n);}
      else{const b=doc.createElement('b');b.textContent=p.name;el.append(b);}
      if(p.cleared){const stamp=doc.createElement('div');stamp.className='cw-stamp'+(p.id===stampNew?' new':'');stamp.textContent=p.key?'Not them':'No good';el.append(stamp);}
      el.onclick=()=>choose(p,el);el.onkeydown=e=>{if(e.key==='Enter'||e.key===' '){e.preventDefault();choose(p,el);}};
      el.onmouseenter=()=>{if(!chosen&&!p.cleared)look.textContent=(p.name?p.name+'. ':'')+(p.look||'');};
      row.append(el);
    }
    go.onclick=()=>{if(!chosen||busy)return;busy=true;go.disabled=true;
      const hand=doc.createElement('div');hand.className='cw-hand';hand.textContent='☟';chosen.el.append(hand);
      const reduced=globalThis.matchMedia?.('(prefers-reduced-motion: reduce)').matches;
      setTimeout(()=>onPoint(chosen.p),reduced?0:520);};
    box.append(row,look,go);
  }
  // Sounds for the lineup (existing game cues): whistle for the thief, a thump for a wrong point.
  const sound=id=>{try{globalThis.CWTeamAudio?.cue(id);}catch{}};
  function pointSound(id){
    const key=id.replace(/^(spot|point|prove)-/,'');
    const right=id.startsWith('spot-')?ALL_ONLOOKERS()[key]?.thief:id.startsWith('point-')?ALL_CARRIERS()[key]?.guilty:!!PROOF[key];
    sound(!right?'fight-block':id.startsWith('spot-')?'whistle':id.startsWith('point-')?'clue':'case-closed');
    return !right?'wrong':id.startsWith('prove-')?'proof':'right';
  }
  // Narrator asides for the lineups, shown as a footnote on the card (the city's footnote box sits behind it).
  const ASIDES={wrong:['Pointing is rude. It is also, unfortunately, the job.','In fairness, everyone in this city looks guilty of something. The trick is finding the right something.','The finger has been lowered. Its dignity has not entirely recovered.'],
    right:['There is no feeling in the world like being right in public. Enjoy it. It doesn’t happen often.','The Watch handbook says a good officer points with confidence. It also says to wash your hands, so nobody reads it.'],
    proof:['Evidence is just a story the facts have agreed to tell together.']};
  const asideAt={wrong:0,right:0,proof:0};
  const aside=kind=>{const list=ASIDES[kind];return list?list[asideAt[kind]++%list.length]:'';};
  function act(a,render){
    const current=makeStore(), latest=current.read();
    const result=apply(latest,{id:a.id,mentor:partner(latest),position:city.footPosition?.()||city.position()});
    if(!result||!current.replaceRecord(result.next,latest.revision)){city.tell('Your patrol changed. Reopen Duty and try again.');render();return;}
    onChange(result.message);
    const note=/^(spot|point|prove)-/.test(a.id)?aside(pointSound(a.id)):'';
    if(/^file-/.test(a.id))sound('case-closed');
    if(result.fight){dialog.close();onFight(result.fight);return;}
    if(result.chase){dialog.close();onChase();return;}
    if(a.id==='alarm'){dialog.close();if(!city.nav(STOPS.bridge.slice(0,2),STOPS.bridge[2]))city.tell('Follow the arrow to Brass Bridge.');return;}
    render(result.message,a.id,note);
  }
  // Jam (2 Dec): the case ends on the next morning's front page and how well you pointed.
  const STORY={arrested:['FAKE COPPER NICKED ON BRIDGE!','Real Watch collars pretend Watch! “His badge was painted on,” says carter. Our question: if you can’t tell the difference, what does that say about the real ones?','story-watch-bridge-arrest.webp'],
    escaped:['BRIDGE CROOK GIVES WATCH THE SLIP','Toll-taker legs it. Watch “confident” of arrest. We are less confident.','story-river.webp'],
    repaid:['WATCH LETS BRIDGE CROOK PAY UP AND WALK','Is crime now just a loan? Carters have their money back. Our readers want more.','story-watch-cart.webp'],
    none:['BRIDGE OPEN, QUESTIONS REMAIN','Who printed the notice? Who stamped it upside down? Why won’t anyone tell the Inquirer?','story-river.webp']};
  function ending(c,record){
    lineupStyle();
    const wrap=doc.createElement('div');wrap.className='cw-end';
    const stamp=doc.createElement('div');stamp.className='cw-end-stamp';stamp.textContent='CASE CLOSED';
    const paper=doc.createElement('div');paper.className='cw-paper';
    const [head,body,pic]=STORY[c.confront]||STORY.none;
    const mast=doc.createElement('div');mast.className='mast';mast.textContent='The Ankh-Morpork Inquirer';
    const date=doc.createElement('div');date.className='date';date.textContent='Next morning · One penny · “Fearless, mostly”';
    const h=doc.createElement('h4');h.textContent=head;
    const img=doc.createElement('img');img.alt='';img.src='newspapers/assets/'+pic;
    const p=doc.createElement('p');p.textContent=body;
    paper.append(mast,date,h,img,p);wrap.append(stamp,paper);box.append(wrap);
    if(!c.lineup){line2('p','You reopened the bridge, but whoever shut it got away unproved. Next time, find the proof and point the finger.');return;}
    const tries=n=>n?n+(n===1?' wrong point':' wrong points'):'First time';
    const rows=[['The thief at the rail',c.spotWrong||0],['The carrier who shut the bridge',(c.lineup.tried||[]).length],['The proof',(c.lineup.triedEvidence||[]).length]].filter((r,i)=>i>0||c.prologue);
    const list=doc.createElement('ul');list.className='cw-score';
    for(const [label,n] of rows){const li=doc.createElement('li'),a=doc.createElement('span'),b=doc.createElement('b');a.textContent=label;b.textContent=(n?'✗ ':'☛ ')+tries(n);li.append(a,b);list.append(li);}
    const merit=doc.createElement('li'),ma=doc.createElement('span'),mb=doc.createElement('b');ma.textContent='Merit for this case';mb.textContent=String(c.merit||0);merit.append(ma,mb);list.append(merit);
    box.append(list);
    const clean=rows.filter(r=>!r[1]).length;
    line2('p',clean===rows.length?'Sharp as a pike. Not one wrong point.':clean>=rows.length-1?'A fair eye. Vimes might even nod.':'Nobby says he’d have got it wrong too, which is not the comfort he thinks it is.').className='cw-verdict';
    line2('p','Thanks for playing City Watch: The Point. The city is still yours: close this card to keep patrolling, or open Duty → All duties.').className='cw-thanks';
  }
  let line2=null;
  function render(said,lastAct,note){
    const store=makeStore(), record=store.read(), mentor=partner(record), c=find(record), pos=city.footPosition?.()||city.position();
    box.replaceChildren();
    const line=(tag,value)=>{const el=doc.createElement(tag);el.textContent=value;box.append(el);return el;};line2=line;
    const button=(label,handler)=>{const el=doc.createElement('button');el.type='button';el.textContent=label;el.onclick=handler;box.append(el);};
    const pointing=c?.status==='active'&&c.lineup&&!c.confront;
    line('h3',c?.status==='filed'?'Case closed: '+TITLE:c?.status==='prologue'&&c.stage==='spot'?'Point out the thief':c?.status==='prologue'&&c.stage!=='fought'?'Thief on Brass Bridge!':pointing?'Point the finger':TITLE);
    // What was just said goes at the top, where it is seen.
    if(said&&c?.status!=='filed'){const el=doc.createElement('p');el.className='cw-said';el.textContent=said;lineupStyle();box.append(el);
      if(note){const n=doc.createElement('p');n.className='cw-note';n.textContent='* '+note;box.append(n);}}
    for(let n=box;n;n=n.parentElement)if(n.scrollTop)n.scrollTop=0;
    const opts=options(record,mentor,pos);
    const here=a=>a.here??standsAt(pos,STOPS[a.stop]);
    const pointActs=new Map(opts.filter(a=>/^(spot|point|prove)-/.test(a.id)&&here(a)).map(a=>[a.id,a]));
    const stampNew=lastAct&&/^(spot|point|prove)-/.test(lastAct)?lastAct.replace(/^(spot|point|prove)-/,''):null;
    if(c?.status==='prologue'){
      const say={alarm:'A runner bursts through the Watch House door, out of breath. “Thief! On Brass Bridge! A carter’s just been robbed!” Sergeant Colon jerks a thumb at you. “Well, don’t stand there, recruit. Take Nobby.”',
        robbery:'Follow the arrow to Brass Bridge and find the carter who was robbed.',
        spot:'The carter says: young lad, checked flat cap, green jacket. Point him out.',
        chase:'The lookout is running. Keep him in sight and follow him into the yards.',
        cornered:'You’ve run him into a yard with no way out.',collar:'The lad is squaring up. Collar him.',
        fought:c.lookoutResult==='escaped'?'He slipped away, but something fell from his pocket.':'The lad is caught. Ask him what he was really doing on the bridge.'}[c.stage];
      line('p',say||'');
      // Jam: the controls, on the first card a new player sees.
      if(c.stage==='alarm'&&globalThis.CWJamControls){const tip=line('p','How to play: '+globalThis.CWJamControls());tip.style.cssText='margin:10px 0;padding:8px 10px;border:1px dashed #b0894a;border-radius:6px;background:rgba(255,248,230,.55);font-size:15px';}
      if(c.stage==='spot'&&pointActs.size)lineup(spotCast(c).map(o=>({id:o.id,name:o.name,key:o.key,look:o.look,short:'the '+o.name.replace(/^[A-Z]/,x=>x.toLowerCase()),cleared:(c.spotTried||[]).includes(o.id)})),
        {prompt:'Tap someone to take a closer look.',stampNew,onPoint:p=>act(pointActs.get('spot-'+p.id),render)});
    }
    else if(!c)line('p','Drivers say the Watch has diverted them away from Brass Bridge. The Watch has no closure on record. Try the bridge notice or the dispatch clerk on Lower Broad Way first.');
    else if(c.status==='filed'){
      ending(c,record);
      if(c.followup)line('p',LEADS.copy);
      else if(record.state.night>c.publicReport?.night)line('p','A driver heard that a second notice appeared by Contract Bridge. The Inquirer is asking questions too. You can check it without buying a paper.');
    }
    else {
      if(pointing&&pointActs.size){
        if(!c.lineup.pick){
          line('p','Three carriers wait by the rail to collect the morning’s takings. One of them shut this bridge. Which one?');
          lineup(carrierCast(c).map(x=>({id:x.id,name:x.name,label:x.name.split(',')[0],key:x.key,look:x.look,short:x.name.split(',')[0],cleared:(c.lineup.tried||[]).includes(x.id)})),
            {prompt:'Tap a carrier to take a closer look. Your evidence is in your Notebook.',stampNew,onPoint:p=>act(pointActs.get('point-'+p.id),render)});
        } else {
          line('p','Point to the evidence that proves it was him.');
          lineup(c.evidence.filter(k=>SHORT[k]).map(k=>({id:k,name:SHORT[k].replace(/^the /,'').replace(/^./,x=>x.toUpperCase()),look:evidenceText(k),short:SHORT[k],cleared:(c.lineup.triedEvidence||[]).includes(k)})),
            {prompt:'Tap a piece of evidence to read it.',stampNew,onPoint:p=>act(pointActs.get('prove-'+p.id),render)});
        }
      } else {
        const hasProof=c.evidence.includes('tally')&&['order','declaration'].some(k=>c.evidence.includes(k));
        line('p',roster[c.partner]+' · '+(!c.confront&&hasProof?'You have the proof. Line up the carriers at Brass Bridge and point out who did it.':c.choice==='observe'&&!c.reopened?'Drivers are still waiting while you observe. End the watch at the bridge before you file.':c.confront==='faced'?TRADER+' is at the bridge with your partner between him and the alley. Decide what happens to him.':c.reopened?'The passage is open. You can file your report.':'Check either lead before deciding what to do about the notice.'));
        // Once Hobb is caught the choice matters more than the list: keep the buttons on screen.
        if(c.evidence.length&&c.confront!=='faced'&&c.confront!=='fighting'){const list=doc.createElement('ul');for(const id of c.evidence){const item=doc.createElement('li');item.textContent=evidenceText(id);list.append(item);}box.append(list);}
      }
      if(record.pending||record.state.flags.p21PatrolRounds?.active)line('p','Finish or stand down the current patrol before returning to this enquiry.');
      else if(c.partner!==mentor)line('p','Return with '+roster[c.partner]+', or stand down the enquiry at Watch Square.');
    }
    for(const a of opts){
      if(pointActs.has(a.id))continue;
      if(!here(a)){
        // Standing down is not a destination: don't offer it as "Walk to Watch Square" next to real leads.
        if(a.id==='stand-down'&&opts.length>1)continue;
        const place=a.stop==='watch'?'Watch Square':a.stop==='bridge'?'Brass Bridge approach':a.stop==='copy'?'Contract Bridge approach':'Lower Broad Way dispatch contact';
        if(box.querySelector('[data-case-stop="'+a.stop+'"]'))continue;
        button('Walk to '+place,()=>{
          dialog.close();if(!city.nav(STOPS[a.stop].slice(0,2),STOPS[a.stop][2]))city.tell('The route is blocked. Try from nearby public ground.');else city.tell('On arrival, tap the ✦ button, or open Duty → '+TITLE+'.');
        });box.lastElementChild.dataset.caseStop=a.stop;continue;
      }
      button(a.label,()=>act(a,render));
    }
    button('Back to Duty',showDuty);
    if(!dialog.open)dialog.showModal();
  }
  return {open};
}

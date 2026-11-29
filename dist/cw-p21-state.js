(function(root,factory){const api=factory(typeof module==='object'&&module.exports?require('./cw-patrol-partner.js'):root.CWPatrolPartner,typeof module==='object'&&module.exports?require('./cw-chase.js'):root.CWChase,typeof module==='object'&&module.exports?require('./cw-weapons.js'):root.CWWeapons,typeof module==='object'&&module.exports?require('./cw-supplies.js'):root.CWSupplies);if(typeof module==='object'&&module.exports)module.exports=api;else root.CWP21State=api;})(globalThis,function(Partner,Chase,Weapons,Supplies){
'use strict';const KEY='city_watch_p21_campaign_v1',LEGACY='city_watch_lab01_v01_player',CITY='city_watch_lab01_v07_city';
const clone=v=>JSON.parse(JSON.stringify(v));
const ranks=[
 {name:'Lance-Constable',merit:0,reports:0,pay:4},
 {name:'Constable',merit:8,reports:1,pay:5},
 {name:'Constable',merit:22,reports:2,pay:6},
 {name:'Corporal',merit:65,reports:4,pay:7},
 {name:'Sergeant',merit:125,reports:7,pay:8},
 {name:'Sergeant',merit:175,reports:9,pay:9},
 {name:'Captain',merit:220,reports:11,pay:10},
 {name:'Commander',merit:350,reports:16,pay:11}
];
function career(state){
 const rounds=state.flags?.p21PatrolRounds,merit=Number(state.merit)||0,reports=Math.max(0,(Number(rounds?.paidShifts)||0)-(Number(rounds?.unsuccessfulShifts)||0));
 const index=ranks.findLastIndex(rank=>merit>=rank.merit&&reports>=rank.reports);
 // Story promotions, so story-only players are not stuck at Lance-Constable: the commendation
 // (chapter three, stage 4) makes you at least Constable, the Commander's Decision at least Corporal.
 const story=(Number(state.chapter)||0)>=2&&(Number(state.stage)||0)>=4?(state.flags?.finalChoice?3:2):0;
 let current=Math.max(0,index,story);
 const active=state.flags?.p21PatrolRounds?.active;
 if(active?.shift){const signed=active.rankIndexAtSignOn??state.rank;if(Number.isSafeInteger(signed)&&signed>=0&&signed<ranks.length)current=signed;}
 return {index:current,...ranks[current],next:ranks[current+1]?{...ranks[current+1]}:null};
}
const fresh=()=>({x:67,y:60,place:'city',hp:24,maxhp:24,coins:5,merit:0,rank:0,chapter:0,stage:0,night:1,steps:0,patrol:0,patrolling:false,training:0,items:['Watch badge','Blunt truncheon'],flags:{},kills:0});
function validState(s){return s&&Number.isFinite(s.hp)&&Number.isFinite(s.maxhp)&&s.maxhp>0&&Number.isSafeInteger(s.chapter)&&s.chapter>=0&&Number.isSafeInteger(s.stage)&&s.stage>=0&&s.flags&&Array.isArray(s.items);}
function campaignHealth(state,officer){const offset=Number.isSafeInteger(officer?.campaignHpOffset)?officer.campaignHpOffset:0;return Math.max(0,Math.min(state.maxhp,Math.ceil(officer.hp/Math.max(1,officer.maxHp)*state.maxhp)+offset));}
function validRecord(r){return r&&r.schema===1&&Number.isSafeInteger(r.revision)&&r.revision>=0&&validState(r.state)&&Array.isArray(r.position)&&r.position.length===3&&Array.isArray(r.visited)&&Array.isArray(r.encounters);}
function restoredRecord(r){
 if(!r||r.schema!==1||!Number.isSafeInteger(r.revision)||r.revision<0||!validState(r.state)||!Array.isArray(r.position)||r.position.length!==3)return null;
 // The record has just been parsed from storage and is owned by this store.
 const next=r;
 if(next.visited===undefined)next.visited=[];else if(!Array.isArray(next.visited))return null;
 if(next.encounters===undefined)next.encounters=[];else if(!Array.isArray(next.encounters))return null;
 if(next.steps===undefined)next.steps=0;else if(!Number.isSafeInteger(next.steps)||next.steps<0)return null;
 if(!Object.prototype.hasOwnProperty.call(next,'pending'))next.pending=null;
 return validRecord(next)?next:null;
}
function create(storage){let value,initialJSON;const parse=k=>{try{const raw=storage.getItem(k)||'null';if(k===KEY&&initialJSON===undefined)initialJSON=raw;return JSON.parse(raw);}catch{return null;}};
 const previous=restoredRecord(parse(KEY));if(previous)value=previous;
 else{const old=parse(LEGACY),city=parse(CITY);value={schema:1,revision:0,state:validState(old)?old:fresh(),position:city?.version===7?city.position:[126,132,'RC1'],visited:city?.visited||[],steps:city?.steps||0,encounters:[],pending:null};}
 value.state.rank=career(value.state).index;
 function applyNavigation(position,visited,steps,foot=null){value.state.steps+=Math.max(0,steps-value.steps);value.position=position.slice();if(Array.isArray(foot)&&foot.length===3&&foot.slice(0,2).every(Number.isFinite)&&foot[2]===position[2]&&Math.abs(foot[0]-position[0])<=.5&&Math.abs(foot[1]-position[1])<=.5)value.cityFoot=foot.slice();else delete value.cityFoot;value.visited=[...visited];value.steps=steps;}
 // Keep the last committed JSON independently of mutable in-memory work. Reuse
 // the exact serialization written to storage; rollback only parses on failure.
 let committedJSON=previous?initialJSON:JSON.stringify(value),committedRecord=!!previous,normalizeRollback=!!previous;
 // Reuse the stored JSON for a cheap guard, including imports that reuse a revision.
 function isCurrent(){try{const raw=storage.getItem(KEY);return committedRecord?raw===committedJSON:raw===null||raw==='null';}catch{return false;}}
 function commitRecord(next){
  if(!isCurrent())throw Error('The patrol changed in another tab. Reload before saving.');
  const serialized=JSON.stringify(next);storage.setItem(KEY,serialized);value=next;committedJSON=serialized;committedRecord=true;normalizeRollback=false;
 }
 function persist(copy=true){
  try{const next=clone(value);next.state.rank=career(next.state).index;next.revision++;commitRecord(next);return copy?clone(value):undefined;}
  catch(error){value=JSON.parse(committedJSON);if(normalizeRollback){value=restoredRecord(value);value.state.rank=career(value.state).index;}throw error;}
 }
 return {read:()=>clone(value),readChase:()=>value.pending?.chase?{id:value.pending.id,chase:clone(value.pending.chase)}:null,replaceRecord(next,expectedRevision){if(expectedRevision!==value.revision||!isCurrent()||!validRecord(next)||next.revision!==expectedRevision)return false;const candidate=clone(next);candidate.state.rank=career(candidate.state).index;candidate.revision++;commitRecord(candidate);return true;},armoury(command,id,revision){if(value.pending)return {ok:false,reason:'Finish the current incident first.'};if(revision!==value.revision||!isCurrent())return {ok:false,reason:'Your purse or equipment changed. Please check again.'};const result=Weapons.change(value.state,command,id);if(!result.ok)return result;const candidate=clone(value);candidate.state=result.state;candidate.revision++;commitRecord(candidate);return {ok:true,cost:result.cost};},save(){return persist();},navigation(position,visited,steps,foot=null){applyNavigation(position,visited,steps,foot);return persist();},campaign(state){if(!validState(state))throw Error('Invalid campaign state');value.state=clone(state);return persist();},project(){storage.setItem(LEGACY,JSON.stringify(value.state));},begin(caseId,binding,encounterLocation){if(!isCurrent())throw Error('Encounter changed. Resume the current saved incident before starting another.');if(value.pending){if(binding!=null&&binding!==value.pending.binding)throw Error('Encounter binding conflict. Resume the current saved incident before starting another.');if(!value.pending.location&&encounterLocation){value.pending.location=clone(encounterLocation);persist();}return clone(value.pending);}const id='p21-'+value.revision+'-'+Date.now();value.pending={id,caseId,binding,...(encounterLocation?{location:clone(encounterLocation)}:{}),partnerAssignment:Partner.assignment(value.state),weaponLoadout:Weapons.loadout(value.state),supplyLoadout:Supplies.loadout(value.state),position:value.position.slice(),battle:null};persist();return clone(value.pending);},battle(id,battle){if(value.pending?.id!==id||value.pending.chase)return false;Weapons.capture(value.state,battle,value.pending);Supplies.capture(value.state,battle,value.pending);value.pending.battle=clone(battle);if(value.pending.location)value.pending.battle.location=clone(value.pending.location);persist();return true;},startChase(id,battle,route){if(value.pending?.id!==id)return false;const chase=Chase.create(value.pending,battle,route);if(!chase)return false;value.pending.battle=clone(battle);value.pending.chase=chase;value.pending.chaseCount=1;Weapons.capture(value.state,battle,value.pending);Supplies.capture(value.state,battle,value.pending);Partner.record(value.state,battle);const a=battle.actors.find(a=>a.id==='officer');value.state.hp=campaignHealth(value.state,a);persist();return true;},chase(id,command,context={}){const p=value.pending,c=p?.chase;if(p?.id!==id||!c)return false;if(!Chase.valid(c)){if(command!=='lost')return false;p.chase={status:'lost',suspectId:['patron','lookout'].includes(c.suspectId)?c.suspectId:Chase.candidate(p,p.battle)?.id||'lookout'};p.battle=Chase.finish(p.chase,p.battle,'lost');persist();return true;}if(Chase.terminal(c))return false;if(['demand','resume','arrested','released'].includes(command)&&(!Array.isArray(context.player)||Math.hypot(context.player[0]-c.route[c.index][0],context.player[1]-c.route[c.index][1])>(c.catchRadius||1.8)))return false;if(command==='tick')Chase.tick(c,context.player,context.dt,context.visible);else if(command==='demand'){if(!Chase.demand(c,p.battle))return false;}else if(command==='resume'){
 if(!isCurrent())return false;
 const nav=context.navigation;
 if(nav&&(!Array.isArray(nav.position)||nav.position.length!==3||!nav.position.slice(0,2).every(Number.isInteger)||typeof nav.position[2]!=='string'||nav.position.join(',')!==context.player.join(',')||!Array.isArray(nav.visited)||!Number.isSafeInteger(nav.steps)||nav.steps<value.steps))return false;
 const b=Chase.resume(c,p.battle);if(!b)return false;p.chaseHistory={status:'reconfronted',suspectId:c.suspectId,name:c.name,originLocation:clone(p.location||null)};p.battle=b;if(context.location){p.location=clone(context.location);p.battle.location=clone(context.location);}if(nav)applyNavigation(nav.position,nav.visited,nav.steps,nav.foot);delete p.chase;persist(false);return true;}else if(['arrested','released','lost'].includes(command)){const b=Chase.finish(c,p.battle,command);if(!b)return false;p.battle=b;}else return false;if(c.status==='lost')p.battle=Chase.finish(c,p.battle,'lost');persist(false);return true;},resolve(id,battle){if(!isCurrent()||value.encounters.some(e=>e.id===id)||value.pending?.id!==id||!battle?.result)return false;if(value.pending.chase){if(!Chase.terminal(value.pending.chase))return false;battle=clone(value.pending.battle);}const pending=value.pending,state=value.state,officer=battle.actors.find(a=>a.id==='officer');if(!officer)return false;
 Weapons.capture(state,battle,pending);Supplies.capture(state,battle,pending);Partner.record(state,battle);
 state.hp=campaignHealth(state,officer);
 const r=battle.result,lawful=r.arrested>0&&r.incapacitated===0,merit=r.outcome==='defeat'||r.outcome==='withdrawn'?0:lawful?8:r.released?5:r.incapacitated?3:0;state.merit+=merit;
 state.flags.p21EncounterResults=state.flags.p21EncounterResults||[];state.flags.p21EncounterResults.push({id,binding:pending.binding,arrested:r.arrested,released:r.released,outcome:r.outcome});
 if(battle.actors.some(a=>a.id==='patron'&&a.status==='arrested')){if(pending.binding==='smuggler'&&state.chapter===1&&state.stage===3)state.stage++;if(pending.binding==='crypt-raider')state.flags.cryptWon=true;if(/^cutpurse-[01]$/.test(pending.binding)){state.flags.lorePatrolArrests=[...new Set([...(state.flags.lorePatrolArrests||[]),pending.binding])];state.flags.hubCutpursesCaught=state.flags.lorePatrolArrests.length;if(state.chapter===2&&state.stage===1&&state.flags.hubCutpursesCaught>=2)state.stage++;}}
 if(!state.hp){state.hp=Math.ceil(state.maxhp/2);state.coins=Math.max(0,state.coins-3);value.position=[126,132,'RC1'];delete value.cityFoot;}
 const subjectStatus=['yard-purse-suspect','opening-lookout','bridge-hobb','incident-thief','incident-brawl'].includes(pending.binding)?battle.actors.find(a=>a.id==='patron')?.status:null;
 value.encounters.push({id,...(subjectStatus?{subjectStatus}:{}),...(pending.location?{location:clone(pending.location)}:{}),partnerAssignment:Partner.assignment(state,pending),partnerName:battle.actors.find(a=>a.id==='partner')?.name,caseId:pending.caseId,binding:pending.binding,...(pending.chase?{chase:{status:pending.chase.status,suspectId:pending.chase.suspectId,name:pending.chase.name}}:pending.chaseHistory?{chase:clone(pending.chaseHistory)}:{}),result:clone(r),merit});value.pending=null;persist();return true;},KEY};}
return {create,validState,fresh,career,KEY};});

// Locked beats (voice-call plan, Nov 2026): rough districts open as you rise in rank.
// The streets stay visible; your partner turns you back in their own voice.
// Districts are the nearest Morpork-bank place from city-design.json (engine coordinates).
// The Isle and the Ankh bank are never locked. ?beats=0 turns this off.

const NODES=[["hub_app",[168,319]],["upper_broad",[156,270]],["palace_forecourt",[143,239]],["brass_m",[136,195]],["new_m",[156,194]],["contract_m",[104,195]],["pon_m",[83,196]],["misbegot_m",[34,197]],["cheapside",[101,216]],["filigree",[108,239]],["short",[113,256]],["street_small",[118,277]],["broken_moons",[124,301]],["bookkeepers",[103,287]],["three_lamps",[101,267]],["cunning",[96,307]],["university_st",[177,243]],["guild_st",[131,254]],["sheer",[86,220]],["shades",[82,250]],["cattle",[60,270]],["treacle",[52,225]],["morpork_docks",[38,248]],["orig_shades_to_cattle",[71,256]],["role_04",[145,226]],["role_05",[189,245]],["role_06",[133,251]],["role_07",[47,244]],["role_08",[104,243]],["role_09",[57,274]],["role_11",[79,238]],["role_14",[174,237]],["role_15",[76,275]],["role_16",[122,260]],["role_17",[86,263]],["role_18",[30,250]]];

export const BEATS=Object.freeze({
  shades:{name:'the Shades',rank:1,need:'Make Constable to patrol the Shades: 8 merit and one paid shift.',nodes:['shades','orig_shades_to_cattle','role_11','role_17']},
  docks:{name:'the docks',rank:2,need:'The docks and the Cattle Market beyond them need 22 merit and two paid shifts.',nodes:['morpork_docks','role_07','role_18','misbegot_m']}
});
const owner=new Map();for(const [id,b] of Object.entries(BEATS))for(const n of b.nodes)owner.set(n,id);

export function districtAt(p){
  if(!p||p[1]<188)return null;
  let best=null,d=Infinity;
  for(const [id,[x,y]] of NODES){const e=(x-p[0])**2+(y-p[1])**2;if(e<d){d=e;best=id;}}
  return owner.get(best)||null;
}

// The partner's voice. Game-original lines in the spirit of each officer.
const LINES={
  nobby:{shades:'Nobby grabs your sleeve. “Not down the Shades, mate. Not on our pay.”',docks:'Nobby shakes his head. “The docks? They’d have the boots off you before you said ‘Watch’. Leave it to the big lads.”'},
  colon:{shades:'Sergeant Colon plants his feet. “Whoa. Not the Shades, lad. Not without a sergeant, and I’m the sergeant, and I’m not going.”',docks:'Colon sucks his teeth. “Docks is for later. Much later. Possibly never.”'},
  detritus:{shades:'Detritus puts one enormous hand on your shoulder. “DAT DA SHADES. YOU NOT READY. I CARRY YOU BACK IF YOU TRY.”',docks:'Detritus blocks the road like a small cliff. “NOT DA DOCKS. NOT YET.”'},
  angua:{shades:'Angua gives you a look that could stop a cart. “No. You’d smell of it for a week. So would I.”',docks:'Angua sniffs the wind and turns you round. “Not the docks. Not until you can look after yourself.”'},
  carrot:{shades:'Carrot smiles apologetically. “I’m awfully sorry, but the Shades is a Constable’s beat. You’ll get there. Shall we go this way?”',docks:'Carrot steers you gently back. “The docks need a bit more experience. That’s not a criticism!”'}
};
export function turnBack(partnerKey,beat){
  return (LINES[partnerKey]||LINES.nobby)[beat]+' ('+BEATS[beat].need+')';
}

// Pure check: may the officer step onto this cell right now?
export function stepAllowed({from,to,rank,target}){
  const beat=districtAt(to);if(!beat||rank>=BEATS[beat].rank)return true;
  if(districtAt(from)===beat)return true;                // already inside: never trap anyone
  if(target&&target[0]<100&&target[1]>195)return true;   // a case is sending you out west
  return false;
}

export function createBeats({player,tell,onBump=null}){
  const off=/[?&]beats=0(&|$)/.test(location.search);
  let rank=0,partner='nobby',stamp=0,lastTold=0;
  function refresh(){
    const now=performance.now();if(now-stamp<1500)return;stamp=now;
    try{const s=window.CWP21State.create(localStorage).read().state;rank=window.CWP21State.career?.(s)?.index??(Number(s.rank)||0);
      const a=window.CWPatrolPartner?.assignment?.(s),m=a&&window.BastionMentors?.get?.(a.mentorId);partner=m?.key||'nobby';}catch{}
  }
  function blocked(cell){
    if(off||!cell)return false;
    const beat=districtAt(cell);if(!beat)return false;
    refresh();
    let target=null;try{target=window.CWCityGuide?.report?.().target?.at||null;}catch{}
    if(stepAllowed({from:player(),to:cell,rank,target}))return false;
    const now=performance.now(),me=player()||cell;
    // Only speak when the officer actually walks into it, not while a route is being planned.
    if(Math.hypot(me[0]-cell[0],me[1]-cell[1])<=2.5&&now-lastTold>9000){lastTold=now;const line=turnBack(partner,beat);if(onBump)setTimeout(()=>onBump(line),0);else tell(line);}
    return true;
  }
  return Object.freeze({blocked,districtAt,report:()=>({off,rank,partner})});
}

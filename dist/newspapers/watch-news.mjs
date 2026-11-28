// The papers write up what the player actually did (Mark's plan: "newspapers report your arrests").
// Pure: state in, stories out. Game-original copy. The Times is dry; the Inquirer is not.
// Stories are city copy only: they never grant evidence, leads, merit or coins.

const INCIDENT={
  pickpocket:{
    won:{times:['PURSE RETURNED IN STREET ARREST','A pickpocket was detained by a Watch officer yesterday after a brief struggle. The purse was returned to its owner, who declined to comment beyond “about time”.'],
         inquirer:['COPPER COLLARS CUTPURSE!','“He went down like a sack of turnips,” says delighted eyewitness. Thief now enjoying the Watch House’s famous hospitality. Is the tide turning? (Probably not.)']},
    lost:{times:['THIEF ESCAPES WATCH OFFICER','A pickpocket escaped a Watch officer yesterday. The Watch says enquiries continue.'],
          inquirer:['WATCH FUMBLE: THIEF STROLLS OFF','Our reader saw a Watchman fall over his own feet while a cutpurse waved goodbye. Your taxes at work.']},
    shout:{times:['PICKPOCKET EVADES PURSUIT','A shouted challenge from a Watch officer failed to stop a pickpocket yesterday.'],
           inquirer:['“USELESS!” SAYS PURSE VICTIM','Woman robbed in broad daylight while Watchman “shouted at him a bit”. Is shouting the new policing?']}
  },
  brawl:{
    won:{times:['STREET BRAWL ENDED BY WATCH','Two men were separated by a Watch officer after a dispute over a bar bill. Both were later released with advice.'],
         inquirer:['ONE COPPER, TWO SORE HEADS','Docker and dwarf both flattened in single bout! “I’ve paid for worse shows,” says passer-by.']},
    lost:{times:['BRAWLERS LEAVE BEFORE ARREST','A street fight ended before the Watch could make an arrest.'],
          inquirer:['BRAWLERS BEAT WATCHMAN, THEN GO FOR A PINT','Witnesses report both men “were still arguing about who’d buy”.']},
    talk:{times:['WORDS, NOT FISTS','A Watch officer calmed a street argument yesterday without anyone needing a doctor.'],
          inquirer:['WATCHMAN TALKS BRAWLERS INTO HUG','Is this the softest copper in the city? We investigate. (He was very polite.)']}
  },
  cart:{
    push:{times:['TRAFFIC MOVING AGAIN','A Watch officer helped clear a broken cart from a busy street.'],
          inquirer:['COPPER PUTS HIS BACK INTO IT','Watchman spotted doing actual work. Horse unimpressed.']},
    ticket:{times:['CARTER FINED FOR OBSTRUCTION','A carter was fined for blocking a public street. He has written to us. At length.'],
            inquirer:['WATCH SQUEEZES HONEST CARTER','Wheel falls off, Watch hands him a bill. “Typical,” says everybody.']}
  },
  lost:{
    shawl:{times:['CHILD RETURNED TO MOTHER','A Watch officer reunited a lost boy with his mother. She was heard some distance away.'],
           inquirer:['TEARS AS LOST LAD FOUND','“She’s got a voice on her,” says Watchman, rubbing ears.']},
    house:{times:['LOST BOY SAFE AT WATCH HOUSE','A lost child was looked after at the Watch House until his mother arrived.'],
           inquirer:['BOY GETS BISCUIT FROM SERGEANT','Sergeant’s secret biscuit supply revealed! Where does he keep them? We demand answers.']}
  }
};

function bridgeStory(c,paper){
  if(!c||c.status!=='filed')return null;
  const arrested=c.confront==='arrested',escaped=c.confront==='escaped',repaid=c.confront==='repaid';
  const t=arrested?['FALSE WATCHMAN ARRESTED ON BRASS BRIDGE','A man calling himself Mr Hobb, who charged carters a toll to cross a bridge that was never closed, has been arrested by the City Watch. The notice he posted was a forgery. The bridge is open.']
   :escaped?['BRIDGE TOLL MAN SOUGHT','The Watch is looking for a man who charged carters to cross Brass Bridge using a forged closure notice. The bridge is open.']
   :repaid?['BRIDGE TOLLS REPAID','Carters charged to cross Brass Bridge under a forged notice have had their money returned. The Watch says the matter is closed.']
   :['BRASS BRIDGE OPEN AGAIN','The Watch removed a forged notice that had closed Brass Bridge to carts.'];
  const i=arrested?['FAKE COPPER NICKED ON BRIDGE!','Real Watch collars pretend Watch! “His badge was painted on,” says carter. Our question: if you can’t tell the difference, what does that say about the real ones?']
   :escaped?['BRIDGE CROOK GIVES WATCH THE SLIP','Toll-taker legs it. Watch “confident” of arrest. We are less confident.']
   :repaid?['WATCH LETS BRIDGE CROOK PAY UP AND WALK','Is crime now just a loan? Carters have their money back. Our readers want more.']
   :['BRIDGE OPEN, QUESTIONS REMAIN','Who printed the notice? Who stamped it upside down? Why won’t anyone tell the Inquirer?'];
  const [headline,body]=paper==='inquirer'?i:t;
  return {id:'watch-bridge-'+(c.confront||'filed')+'-'+paper,headline,body,watch:true};
}

// Newest first, at most two, so the paper still has room for the rest of the city.
export function watchStories(state,paper){
  const out=[],f=state?.flags||{};
  const log=Array.isArray(f.streetIncidentsV1?.log)?f.streetIncidentsV1.log:[];
  for(const e of [...log].reverse()){
    const copy=INCIDENT[e?.type]?.[e?.how]?.[paper];if(!copy)continue;
    out.push({id:'watch-inc-'+e.n+'-'+paper,headline:copy[0],body:copy[1],watch:true});
    if(out.length>=1)break;
  }
  const b=bridgeStory(f.bridgeClosurePilot,paper);
  if(b)out.unshift(b);
  return out.slice(0,2);
}

// The newsboy's shout for the newest thing the player did. Inquirer headlines shout better.
export function latestHeadline(state){
  const f=state?.flags||{},log=f.streetIncidentsV1?.log,last=Array.isArray(log)?log[log.length-1]:null;
  const b=f.bridgeClosurePilot,bridge=b?.status==='filed'?bridgeStory(b,'inquirer'):null;
  const inc=last?INCIDENT[last.type]?.[last.how]?.inquirer:null;
  if(inc&&(!bridge||(last.at||0)>(b.filedAt||0)))return {id:'inc-'+last.n,headline:inc[0]};
  return bridge?{id:bridge.id,headline:bridge.headline}:null;
}

/* Jam build only (Mark, 2 Dec 2026): in place of the full campaign ending (ceremony, service
   record and memorial), a thank-you for playing. Same hooks as dist/cw-ending.js: shown once
   after the Commander's Decision, and from Duty -> Your Watch record via window.CWEnding.open().
   Seen state: state.flags.endingV1, written with the store's revision check. */
(function () {
  'use strict';
  const FLAG = 'endingV1';
  const store = () => window.CWP21State.create(localStorage);
  const decided = s => (Number(s.chapter) || 0) >= 2 && (Number(s.stage) || 0) >= 4 && !!(s.flags && s.flags.finalChoice);

  function markSeen() {
    for (let i = 0; i < 3; i++) {
      const st = store(), r = st.read();
      if (r.state.flags && r.state.flags[FLAG]) return;
      const next = JSON.parse(JSON.stringify(r));
      next.state.flags = next.state.flags || {};
      next.state.flags[FLAG] = { seenAt: Date.now() };
      if (st.replaceRecord(next, r.revision)) return;
    }
  }

  function el(tag, cls, text) { const e = document.createElement(tag); if (cls) e.className = cls; if (text) e.textContent = text; return e; }

  function style() {
    if (document.getElementById('cw-jam-thanks-style')) return;
    const s = el('style'); s.id = 'cw-jam-thanks-style';
    s.textContent = `
#cw-jam-thanks{position:fixed;inset:0;z-index:100000;display:grid;place-items:center;background:rgba(10,7,4,.82);padding:16px;box-sizing:border-box;animation:cwThanksIn .5s ease-out}
@keyframes cwThanksIn{from{opacity:0}to{opacity:1}}
#cw-jam-thanks .card{max-width:520px;width:100%;max-height:calc(100dvh - 32px);overflow:auto;box-sizing:border-box;padding:26px 24px 20px;
 background:#efe2c4;color:#2a1d10;border:2px solid #8a6a35;border-radius:10px;box-shadow:0 10px 30px rgba(0,0,0,.5);text-align:center;font:17px/1.5 Georgia,serif}
#cw-jam-thanks h2{margin:0 0 4px;font:700 28px/1.15 Georgia,serif;color:#3a2614}
#cw-jam-thanks .sub{margin:0 0 16px;font-style:italic;opacity:.8}
#cw-jam-thanks p{margin:10px 0}
#cw-jam-thanks button{margin-top:14px;padding:10px 26px;font:700 17px Georgia,serif;color:#fff4dc;background:#7a2a1c;border:2px solid #d9a64a;border-radius:8px;cursor:pointer}
@media (prefers-reduced-motion:reduce){#cw-jam-thanks{animation:none}}`;
    document.head.append(s);
  }

  function open(auto) {
    if (document.getElementById('cw-jam-thanks')) return;
    style();
    window.CWP21City?.stop?.();
    const name = (() => { try { return store().read().state.flags.recruitName || ''; } catch (e) { return ''; } })();
    const wrap = el('div'); wrap.id = 'cw-jam-thanks'; wrap.setAttribute('role', 'dialog'); wrap.setAttribute('aria-modal', 'true'); wrap.setAttribute('aria-labelledby', 'cw-jam-thanks-title');
    const card = el('div', 'card');
    const h = el('h2', null, 'Thanks for playing'); h.id = 'cw-jam-thanks-title';
    card.append(h, el('p', 'sub', 'City Watch: The Point'),
      el('p', null, (name ? name + ', you' : 'You') + ' made it to the end of your watch. Thank you for walking these streets, pointing the finger and putting up with Corporal Skeets.'),
      el('p', null, 'City Watch was made for The Point game jam. If you enjoyed it, a rating or a comment on the jam page means a great deal.'),
      el('p', null, 'The city is still yours: close this to keep patrolling.'));
    const close = el('button', null, 'Keep patrolling');
    close.type = 'button';
    close.onclick = () => { wrap.remove(); if (auto) window.CWP21City?.tell?.('Free patrol. Thanks for playing.'); };
    card.append(close); wrap.append(card); document.body.append(wrap);
    close.focus();
    window.CWTeamAudio?.cue?.('case-closed');
    markSeen();
  }

  function start() {
    if (!window.CWP21City || document.body.dataset.cityBoot !== 'ready') return setTimeout(start, 500);
    const timer = setInterval(() => {
      if (document.body.dataset.cityBoot !== 'ready' || !window.CWP21State) return;
      let r; try { r = store().read(); } catch (e) { return; }
      if (!decided(r.state) || (r.state.flags && r.state.flags[FLAG])) { if (!decided(r.state)) return; clearInterval(timer); return; }
      if (document.querySelector('dialog[open]') || window.CWRecruitmentPending) return;
      clearInterval(timer); open(true);
    }, 1500);
  }
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', start); else start();
  window.CWEnding = { open: () => open(false) };
})();

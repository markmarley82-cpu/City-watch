/* Jam build only: if the game's loading screen reports a failure, show the loader's log under it,
   so a screenshot says exactly which files did not arrive and why. */
(function () {
  'use strict';
  let shown = false;
  const timer = setInterval(() => {
    if (shown) return clearInterval(timer);
    const failed = document.querySelector('.is-failed') || [...document.querySelectorAll('h1,h2,p,strong')].find(e => /could not finish loading/i.test(e.textContent || ''));
    if (!failed) return;
    shown = true; clearInterval(timer);
    fetch('__jam-log', { cache: 'no-store' }).then(r => r.json()).then(d => {
      const pre = document.createElement('pre');
      pre.style.cssText = 'position:fixed;left:8px;right:8px;bottom:8px;z-index:200000;max-height:40vh;overflow:auto;margin:0;padding:8px;background:rgba(0,0,0,.85);color:#ffd9a0;font:11px/1.35 monospace;white-space:pre-wrap;border:1px solid #b8913f';
      pre.textContent = 'Loader log (build ' + d.build + ', ranges ' + d.rangeMode + ', query ' + d.useQuery + ')\n' + (d.log.length ? d.log.join('\n') : 'no loader errors');
      document.body.append(pre);
    }).catch(e => { const p = document.createElement('pre'); p.textContent = 'Loader log unavailable: ' + e; p.style.cssText = 'position:fixed;left:8px;bottom:8px;z-index:200000;color:#ffd9a0;background:#000'; document.body.append(p); });
  }, 1000);
  setTimeout(() => clearInterval(timer), 300000);
})();

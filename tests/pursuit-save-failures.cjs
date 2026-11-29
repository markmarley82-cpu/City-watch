const assert = require('node:assert/strict'), fs = require('node:fs'), vm = require('node:vm');
const S = require('../dist/cw-p21-state.js'), Chase = require('../dist/cw-chase.js');
const source = fs.readFileSync(require.resolve('../dist/cw-p21-game.mjs'), 'utf8');
const between = (start, end) => source.slice(source.indexOf(start), source.indexOf(end, source.indexOf(start)));

(async () => {
  const {createCityFrameLoop} = await import('../dist/city-frame-loop.mjs');
  function fixture(status = 'pursuit') {
    const data = new Map(); let blocked = false, writesUntilFailure = Infinity;
    const db = {getItem: k => data.get(k) ?? null, setItem(k, v) {
      if (blocked || writesUntilFailure-- <= 0) throw Error('Storage full'); data.set(k, v);
    }};
    const store = S.create(db), pending = store.begin('taproom', 'taproom');
    const battle = {phase: 'result', round: 3, mode: 'hybrid', log: [], actors: [
      {id: 'officer', team: 'watch', hp: 18, maxHp: 24, status: 'active'},
      {id: 'patron', team: 'opposition', hp: 8, maxHp: 14, status: 'arrested'},
      {id: 'lookout', name: 'Lookout', team: 'opposition', hp: 8, maxHp: 8, morale: 5, status: 'escaped'}
    ], result: {outcome: 'arrest', arrested: 1, released: 0, incapacitated: 0, escaped: 1, rounds: 3}};
    const route = Array.from({length: 7}, (_, i) => [126 + i, 132, 'RC1']);
    assert.equal(store.startChase(pending.id, battle, route), true);
    if (Chase.terminal({status})) {
      const record = store.read(); record.pending.chase.status = status;
      record.pending.battle = Chase.finish({...record.pending.chase, status: status === 'arrested' ? 'surrendered' : 'caught'}, record.pending.battle, status);
      assert.equal(store.replaceRecord(record, record.revision), true);
    }
    const messages = [], errors = [], raf = new Map(), timers = new Map(); let id = 0, now = 1000;
    const context = vm.createContext({localStorage: db, window: {CWP21State: S},
      document: {hidden: false, querySelector: () => null}, Chase: {...Chase, visible: () => true},
      chaseLive: true, chaseTracking: false, lastChaseNow: 0, lastChaseTarget: '', saveFailureShown: false,
      runner: {p: [0, 0, 'RC1'], stoodDown: false},
      city: {position: () => route[0].slice(), visits: () => [], steps: () => 0, movementProfile: {timeScale: 1},
        world: {}, tell: message => messages.push(message), update() {}},
      chaseRouteValid: () => true, refresh() {}, syncPartner: () => Promise.resolve(),
      saveNav() { const st = S.create(db); st.navigation(route[0], [], 0); return st; },
      distance: (a, b) => Math.hypot(a[0] - b[0], a[1] - b[1])
    });
    vm.runInContext(between('function saveFailure(){', 'function savePatrol(') +
      between('function updateChase(now){', '// Save the new fight'), context);
    const loop = createCityFrameLoop({paint: time => context.updateChase(time), fail: error => errors.push(error),
      request: fn => { const token = id++; raf.set(token, fn); return token; }, cancel: token => raf.delete(token),
      setTimer: fn => { const token = id++; timers.set(token, fn); return token; }, clearTimer: token => timers.delete(token),
      now: () => now, hidden: () => false});
    loop.start();
    return {db, context, messages, errors, loop, saved: () => S.create(db).read(),
      block: value => { blocked = value; writesUntilFailure = Infinity; },
      failAfter: n => { writesUntilFailure = n; },
      tick() { const callback = raf.values().next().value; assert.ok(callback, 'city frame stays scheduled'); callback(now); now += 100; }};
  }
  {
    const f = fixture(), before = f.saved(); f.block(true); f.tick();
    assert.equal(f.loop.report().running, true, 'failed pursuit checkpoint must not stop the city frame loop');
    f.tick();
    assert.equal(f.errors.length, 0); assert.equal(f.messages.length, 1, 'save warning is not repeated every frame');
    assert.deepEqual(f.saved(), before);
    f.block(false); f.tick(); assert.ok(f.saved().revision > before.revision);
    f.block(true); f.tick(); assert.equal(f.messages.length, 2, 'a later failure can warn again after recovery');
    f.loop.stop();
  }
  for (const status of ['arrested', 'released', 'lost']) {
    const f = fixture(status); f.block(true); f.tick();
    assert.equal(f.loop.report().running, true, status + ': settlement failure must not freeze the city');
    assert.equal(f.saved().pending.chase.status, status);
    f.block(false); f.tick();
    assert.equal(f.saved().pending, null, status + ': retry completes the saved terminal pursuit');
    assert.equal(f.saved().encounters.length, 1);
    const merit = f.saved().state.merit; f.tick();
    assert.equal(f.saved().state.merit, merit); assert.equal(f.saved().encounters.length, 1);
    f.loop.stop();
  }
  {
    const f = fixture('released'); f.failAfter(1); f.tick();
    assert.equal(f.loop.report().running, true, 'failure after the navigation write keeps frames running');
    assert.equal(f.saved().pending.chase.status, 'released');
    assert.equal(f.saved().encounters.length, 0);
    f.block(false); f.tick();
    assert.equal(f.saved().pending, null); assert.equal(f.saved().encounters.length, 1);
    f.loop.stop();
  }
  {
    const f = fixture(); f.context.chaseRouteValid = () => false; f.block(true); f.tick();
    assert.equal(f.loop.report().running, true);
    assert.equal(f.messages.some(message => /incident has been recorded/i.test(message)), false,
      'a failed write must not announce that the incident was recorded');
    f.loop.stop();
  }
  console.log('PASS city frames survive pursuit save failures, warnings recover, terminal pursuits settle once and failed saves report accurately');
})().catch(error => { console.error(error); process.exitCode = 1; });

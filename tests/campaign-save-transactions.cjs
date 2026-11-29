const assert = require('node:assert/strict');
const S = require('../dist/cw-p21-state.js');
function storage() {
  const map = new Map(); let blocked = false;
  return {getItem: key => map.get(key) ?? null, removeItem: key => map.delete(key),
    setItem(key, value) { if (blocked) throw Error('Storage full'); map.set(key, value); },
    block(value) { blocked = value; }};
}
function result() {
  return {phase: 'result', actors: [
    {id: 'officer', hp: 18, maxHp: 24, status: 'active'},
    {id: 'patron', hp: 8, maxHp: 14, status: 'arrested'}
  ], result: {outcome: 'arrest', arrested: 1, released: 0, incapacitated: 0, escaped: 0, rounds: 2}};
}
function retryAfterFailure(label, prepare, operation, check) {
  const db = storage(), store = S.create(db); store.save();
  const context = prepare(store), before = store.read(), saved = db.getItem(S.KEY);
  db.block(true);
  assert.throws(() => operation(store, context), /Storage full/, label);
  assert.deepEqual(store.read(), before, label + ': failed write must roll back memory');
  assert.equal(db.getItem(S.KEY), saved, label + ': failed write preserves disk');
  db.block(false);
  operation(store, context);
  assert.deepEqual(store.read(), S.create(db).read(), label + ': same-instance retry reaches disk');
  check(store.read());
}
retryAfterFailure('begin encounter', () => null,
  store => store.begin('taproom', 'taproom'), record => assert.ok(record.pending?.id));
retryAfterFailure('walk checkpoint', () => null,
  store => store.navigation([127, 132, 'RC1'], ['RC1'], 1, [127.1, 132, 'RC1']), record => {
    assert.equal(record.steps, 1); assert.equal(record.state.steps, 1);
    assert.deepEqual(record.cityFoot, [127.1, 132, 'RC1']);
  });
retryAfterFailure('campaign update', store => ({...store.read().state, coins: 17}),
  (store, state) => store.campaign(state), record => assert.equal(record.state.coins, 17));
retryAfterFailure('battle checkpoint', store => store.begin('taproom', 'taproom').id,
  (store, id) => store.battle(id, result()), record => assert.equal(record.pending.battle.phase, 'result'));
retryAfterFailure('settle encounter', store => store.begin('taproom', 'taproom').id,
  (store, id) => store.resolve(id, result()), record => {
    assert.equal(record.state.merit, 8); assert.equal(record.state.hp, 18);
    assert.equal(record.encounters.length, 1); assert.equal(record.pending, null);
  });
retryAfterFailure('armoury purchase', store => {
  store.campaign({...store.read().state, coins: 50}); return store.read().revision;
}, (store, revision) => store.armoury('buy', 'balanced-truncheon', revision), record => {
  assert.equal(record.state.coins, 38);
  assert.ok(record.state.flags.weapons.owned.includes('balanced-truncheon'));
});
retryAfterFailure('replace record', store => store.read(), (store, before) => {
  const next = structuredClone(before); next.state.coins = 17;
  return store.replaceRecord(next, before.revision);
}, record => assert.equal(record.state.coins, 17));

const route = Array.from({length: 7}, (_, i) => [126 + i, 132, 'RC1']);
function escapedBattle() {
  const battle = result(); battle.mode = 'hybrid'; battle.round = 3; battle.log = [];
  battle.actors[0].team = 'watch'; battle.actors[1].team = 'opposition';
  battle.actors.push({id: 'lookout', name: 'Lookout', team: 'opposition', status: 'escaped', hp: 8, maxHp: 8, morale: 5});
  battle.result.escaped = 1; return battle;
}
function pursuit(store, caught = false) {
  const id = store.begin('taproom', 'taproom').id;
  assert.equal(store.startChase(id, escapedBattle(), route), true);
  if (caught) assert.equal(store.chase(id, 'tick', {player: route[3], dt: 100, visible: true}), true);
  return id;
}
retryAfterFailure('start pursuit', store => store.begin('taproom', 'taproom').id,
  (store, id) => store.startChase(id, escapedBattle(), route), record => assert.equal(record.pending.chase.status, 'pursuit'));
retryAfterFailure('pursuit checkpoint', store => pursuit(store),
  (store, id) => store.chase(id, 'tick', {player: route[3], dt: 100, visible: true}), record => assert.equal(record.pending.chase.status, 'caught'));
retryAfterFailure('demand surrender', store => pursuit(store, true),
  (store, id) => store.chase(id, 'demand', {player: route[3]}), record => assert.equal(record.pending.chase.demandUsed, true));
retryAfterFailure('resume confrontation', store => pursuit(store, true),
  (store, id) => store.chase(id, 'resume', {player: route[3]}), record => {
    assert.equal(record.pending.chase, undefined); assert.equal(record.pending.battle.phase, 'battle');
  });
retryAfterFailure('finish pursuit', store => pursuit(store, true),
  (store, id) => store.chase(id, 'released', {player: route[3]}), record => assert.equal(record.pending.chase.status, 'released'));

for (const operation of [store => store.save(), store => store.navigation([127, 132, 'RC1'], [], 1),
  store => store.campaign({...store.read().state, coins: 99}),
  store => store.battle(store.read().pending.id, result())]) {
  const db = storage(), setup = S.create(db); setup.begin('taproom', 'taproom');
  const stale = S.create(db), newer = S.create(db), state = newer.read().state;
  state.merit = 25; newer.campaign(state);
  const saved = db.getItem(S.KEY), before = stale.read();
  assert.throws(() => operation(stale), /changed/i, 'stale store must reject a write');
  assert.equal(db.getItem(S.KEY), saved, 'newer progress survives stale write');
  assert.deepEqual(stale.read(), before, 'stale rejection also rolls back memory');
}
for (const operation of [store => store.save(), store => store.navigation([127, 132, 'RC1'], [], 1),
  store => store.campaign({...store.read().state, coins: 99}), store => store.begin('taproom', 'taproom'),
  store => store.battle(store.read().pending.id, result())]) {
  const db = storage(), store = S.create(db); store.begin('taproom', 'taproom');
  const before = store.read(); db.removeItem(S.KEY);
  assert.throws(() => operation(store), /changed/i, 'old handler cannot resurrect a deleted save');
  assert.equal(db.getItem(S.KEY), null);
  assert.deepEqual(store.read(), before);
  assert.equal(store.resolve(before.pending.id, result()), false);
  assert.equal(store.replaceRecord(before, before.revision), false);
}
{
  const db = storage(), store = S.create(db), before = store.read();
  db.block(true); assert.throws(() => store.begin('taproom', 'taproom'), /Storage full/);
  assert.deepEqual(store.read(), before); assert.equal(db.getItem(S.KEY), null);
  db.block(false); store.begin('taproom', 'taproom');
  assert.deepEqual(store.read(), S.create(db).read(), 'a genuinely new patrol can retry its first write');
}
{
  const db = storage(), initial = S.create(db).read(); db.setItem(S.KEY, JSON.stringify(initial));
  const store = S.create(db); db.removeItem(S.KEY);
  assert.throws(() => store.save(), /changed/i, 'deletion guard also handles stored revision zero');
}
{
  const db = storage(), store = S.create(db); store.save();
  const imported = store.read(); imported.state.coins = 99;
  const serialized = JSON.stringify(imported); db.setItem(S.KEY, serialized);
  assert.throws(() => store.save(), /changed/i, 'an imported record can change without a revision increment');
  assert.equal(db.getItem(S.KEY), serialized);
}
{
  const db = storage(), initial = S.create(db).read();
  delete initial.visited; delete initial.encounters; delete initial.steps; delete initial.pending;
  initial.state.rank = 99; db.setItem(S.KEY, JSON.stringify(initial));
  const store = S.create(db), before = store.read(); db.block(true);
  assert.throws(() => store.navigation([127, 132, 'RC1'], [], 1), /Storage full/);
  assert.deepEqual(store.read(), before, 'rollback preserves restored defaults and normalized rank');
}

// Rollback must preserve successful commits made through either candidate API.
for (const commit of [store => {
  const next = store.read(); next.state.coins = 50;
  assert.equal(store.replaceRecord(next, next.revision), true);
}, store => {
  store.campaign({...store.read().state, coins: 50});
  assert.equal(store.armoury('buy', 'balanced-truncheon', store.read().revision).ok, true);
}]) {
  const db = storage(), store = S.create(db); store.save(); commit(store);
  const before = store.read(); db.block(true);
  assert.throws(() => store.navigation([127, 132, 'RC1'], [], 1), /Storage full/);
  assert.deepEqual(store.read(), before);
}
{
  const db = storage(), store = S.create(db), state = store.read().state;
  state.items.push('Bandages', 'Bandages', 'Strong coffee');
  state.flags.weapons = {owned: ['issued-truncheon', 'service-crossbow'], equipped: 'service-crossbow', bolts: 6};
  store.campaign(state);
  const pending = store.begin('taproom', 'taproom'), battle = result();
  Object.assign(battle.actors[0], {weaponProfile: 'service-crossbow', bolts: 5});
  battle.items = 1;
  battle.supplies = {schema: 1, encounterId: pending.id, coffee: 0, revived: [], dibbler: []};
  const before = store.read(); db.block(true);
  assert.throws(() => store.battle(pending.id, battle), /Storage full/);
  assert.deepEqual(store.read(), before, 'failed battle checkpoint preserves provisions and bolts');
  db.block(false); assert.equal(store.battle(pending.id, battle), true);
  const checkpoint = store.read();
  assert.equal(checkpoint.state.items.filter(x => x === 'Bandages').length, 1);
  assert.equal(checkpoint.state.items.filter(x => x === 'Strong coffee').length, 0);
  assert.equal(checkpoint.state.flags.weapons.bolts, 5);
  assert.equal(store.resolve(pending.id, battle), true);
  assert.deepEqual(store.read().state.items, checkpoint.state.items, 'settlement does not consume supplies twice');
  assert.equal(store.read().state.flags.weapons.bolts, 5);
  const settled = store.read();
  assert.equal(store.resolve(pending.id, battle), false);
  assert.deepEqual(store.read(), settled, 'retry after settlement cannot award merit twice');
}
console.log('PASS save rollback and retries, one-time rewards, stale/deleted record guards, first writes and candidate commits');

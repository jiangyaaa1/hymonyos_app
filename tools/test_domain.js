/* Executes the actual pure business functions after erasing their small, explicitly
 * supported set of type annotations. This does not validate ArkUI/ArkTS syntax. */
const fs = require('fs');
const path = require('path');
const vm = require('vm');
const assert = require('assert');
const root = path.resolve(__dirname, '..');
const common = path.join(root, 'entry/src/main/ets/common');
const context = vm.createContext({ Date, Math, String, Number });
for (const filename of ['DateUtils.ets', 'TaskRules.ets']) {
  let source = fs.readFileSync(path.join(common, filename), 'utf8');
  source = source.replace(/^import .*;\s*$/gm, '').replace(/export function /g, 'function ');
  source = source.replace(/:\s*(?:TaskRecord|Date|string|number|boolean)(?:\[\])?/g, '');
  vm.runInContext(source, context, { filename });
}
let cases = 0;
function check(name, fn) { fn(); cases++; console.log('PASS ' + name); }
check('leap days and invalid dates', () => {
  assert(context.validDate('2024-02-29'));
  for (const d of ['2026-02-29', '2026-04-31', '2026-13-01', '2026-00-01', '2026-12-00', '12-4', '']) {
    assert.strictEqual(context.validDate(d), false, d);
  }
});
check('clock and picker time validation', () => {
  assert(context.validTime('00:00')); assert(context.validTime('23:59'));
  assert(!context.validTime('24:00')); assert(!context.validTime('9:30'));
  assert.strictEqual(context.clock(1500), '25:00');
  assert.strictEqual(context.clock(-1), '00:00');
});
const tasks = [
  { id: 'future', date: '2026-12-05', time: '08:00', done: false, projectId: '' },
  { id: 'done-yesterday', date: '2026-12-03', time: '09:00', done: true, projectId: '' },
  { id: 'done-today', date: '2026-12-04', time: '07:00', done: true, projectId: 'p' },
  { id: 'later', date: '2026-12-04', time: '19:00', done: false, projectId: 'p' },
  { id: 'overdue', date: '2026-12-03', time: '22:00', done: false, projectId: '' },
  { id: 'earlier', date: '2026-12-04', time: '08:00', done: false, projectId: '' }
];
check('today includes overdue, excludes future and old completed, sorts unfinished first', () => {
  const result = context.selectTasks(tasks, '今天', '2026-12-04');
  assert.strictEqual(result.map(t => t.id).join(','), 'overdue,earlier,later,done-today');
  assert.strictEqual(tasks[0].id, 'future', 'must not mutate caller order');
});
check('group view selects shared task records', () => {
  const result = context.selectTasks(tasks, '小组', '2026-12-04');
  assert.strictEqual(result.length, 2);
  assert(result.every(t => t.projectId === 'p'));
  assert.strictEqual(context.projectProgress(tasks, 'p'), 50);
  assert.strictEqual(context.projectProgress(tasks, 'missing'), 0);
});
check('background countdown derives remaining time from deadline', () => {
  assert.strictEqual(context.remainingAt(10000, 0), 10);
  assert.strictEqual(context.remainingAt(10000, 5300), 5);
  assert.strictEqual(context.remainingAt(10000, 10000), 0);
  assert.strictEqual(context.remainingAt(10000, 15000), 0);
});
check('date keys use local calendar day', () => {
  assert.strictEqual(context.dateKey(new Date(2026, 11, 4, 0, 5)), '2026-12-04');
  assert.strictEqual(context.dateKey(new Date(2026, 0, 1, 23, 59)), '2026-01-01');
});
check('review scheduling advances local dates and clamps levels', () => {
  const today = new Date(); const next = new Date(today.getTime()); next.setDate(next.getDate() + 1);
  assert.strictEqual(context.nextReviewDate(0), context.dateKey(next));
  const later = new Date(today.getTime()); later.setDate(later.getDate() + 30);
  assert.strictEqual(context.nextReviewDate(100), context.dateKey(later));
});
console.log(`${cases} business-rule test groups passed.`);

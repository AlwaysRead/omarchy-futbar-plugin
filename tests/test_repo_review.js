const assert = require('node:assert/strict');
const fs = require('node:fs');
const vm = require('node:vm');
const path = require('node:path');
const data = vm.createContext({});
vm.runInContext(fs.readFileSync(path.join(__dirname, '../qml/data/FutData.js'), 'utf8').replace(/^\.pragma library\s*/, ''), data);

// Reject oversized input before the quadratic collision solver does any work.
data.players = Array.from({length: 5000}, () => ({name: 'Player'}));
vm.runInContext('result = layoutPitchPlayers(players)', data, {timeout: 200});
assert.equal(data.result.length, 0);
for (const invalid of [null, 'wrong', {length: 1e30}]) {
  assert.equal(data.layoutPitchPlayers(invalid).length, 0);
}
const normal = Array.from({length: 11}, (_, i) => ({name: 'Player ' + i, formationPlace: i + 1}));
const placed = data.layoutPitchPlayers(normal);
assert.equal(placed.length, 11);
assert.ok(placed.every(p => Number.isFinite(p.x) && Number.isFinite(p.y)));
assert.equal(data.layoutPitchPlayers([null, ...normal.slice(0, 10)]).length, 10);

const form4231 = data.layoutPitchPlayers('4-2-3-1', normal);
assert.equal(form4231.length, 11);
const yRows = Array.from(new Set(form4231.map(p => Number(p.y.toFixed(2))))).sort((a, b) => b - a);
assert.equal(yRows.length, 5);
assert.deepEqual(yRows.map(y => form4231.filter(p => Number(p.y.toFixed(2)) === y).length), [1, 4, 2, 3, 1]);

const form433 = data.layoutPitchPlayers('4-3-3', [
  {name: 'GK', positionAbbr: 'G', formationPlace: 1, subMinute: "90'", ratingEstimated: true},
  {name: 'RB', positionAbbr: 'RB', formationPlace: 2},
  {name: 'CB1', positionAbbr: 'CD-R', formationPlace: 4},
  {name: 'CB2', positionAbbr: 'CD-L', formationPlace: 5},
  {name: 'LB', positionAbbr: 'LB', formationPlace: 3},
  {name: 'DM', positionAbbr: 'DM', formationPlace: 6},
  {name: 'CM1', positionAbbr: 'CM-R', formationPlace: 8},
  {name: 'CM2', positionAbbr: 'CM-L', formationPlace: 10},
  {name: 'RW', positionAbbr: 'RW', formationPlace: 7},
  {name: 'ST', positionAbbr: 'ST', formationPlace: 9},
  {name: 'LW', positionAbbr: 'LW', formationPlace: 11}
]);
assert.equal(form433.length, 11);
assert.equal(form433.find(p => p.name === 'GK').subMinute, "90'");
assert.equal(form433.find(p => p.name === 'GK').ratingEstimated, true);
assert.ok(form433.find(p => p.name === 'LB').x < form433.find(p => p.name === 'RB').x);
assert.ok(form433.find(p => p.name === 'LW').x < form433.find(p => p.name === 'RW').x);
assert.ok(form433.find(p => p.name === 'CB2').x < form433.find(p => p.name === 'CB1').x);

assert.deepEqual(Array.from(data.formatGroupedScorers([
  {name: 'constructor', clock: '10'}, {name: '__proto__', clock: '20'}, {name: 'toString', clock: '30'}
])), ["constructor 10'", "__proto__ 20'", "toString 30'"]);
console.log('PASS: bounded pitch layout and prototype-safe scorer names');

for (const note of ['Club win 5–4 on penalties', 'Club win on penalties (5-4)']) {
  const score = data.penaltyScore(note);
  assert.equal(score[1], '5'); assert.equal(score[2], '4');
}
data.note = '9'.repeat(65536);
vm.runInContext('for (var i = 0; i < 1000; i++) penaltyScore(note)', data, {timeout: 200});
assert.equal(data.penaltyScore(data.note), null);

const oldRow = {id: '1', state: 'post', homeScore: '1', awayScore: '0', homeName: 'Old', homeLogo: 'old.png', seriesNote: ''};
const original = [oldRow];
assert.equal(data.mergeRows(original, [{...oldRow}]), original);
for (const key of ['homeName', 'homeLogo', 'seriesNote', 'competitionName', 'kickoff']) {
  const incoming = {...oldRow, [key]: 'updated'};
  const merged = data.mergeRows(original, [incoming]);
  assert.equal(merged[0], incoming);
  assert.equal(merged[0][key], 'updated');
}
console.log('PASS: bounded penalty parsing and corrected fixture presentation refresh');

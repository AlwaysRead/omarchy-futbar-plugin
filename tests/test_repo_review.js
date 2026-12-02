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

// Match-specific ESPN/Opta slots: broad D/M/F labels cannot identify wings.
const fixture = require('./fixtures/barcelona-atletico-lineups.json');
const barca = fixture.teams[0];
const lineup = data.layoutPitchPlayers(barca.formation, barca.starters);
function assertRows(players, rows) {
  assert.equal(players.length, 11);
  const actual = Array.from(new Set(players.map(p => p.y))).sort((a, b) => b - a)
    .map(y => Array.from(players.filter(p => p.y === y).sort((a, b) => a.x - b.x), p => p.name));
  assert.deepEqual(actual, rows);
}
assertRows(lineup, [
  ['Joan García'],
  ['Gerard Martín', 'Eric García', 'Pau Cubarsí', 'Jules Koundé'],
  ['Pedri', 'Rodri'],
  ['Anthony Gordon', 'Dani Olmo', 'Lamine Yamal'],
  ['Raphinha']
]);
const atleti = fixture.teams[1];
assertRows(data.layoutPitchPlayers(atleti.formation, atleti.starters), [
  ['Jan Oblak'],
  ['Alejandro Grimaldo', 'Dávid Hancko', 'Robin Le Normand', 'Marcos Llorente'],
  ['Álex Baena', 'Koke', 'Pablo Barrios', 'Giuliano Simeone'],
  ['Julián Álvarez', 'Lee Kang-In']
]);
// Roster order and broad position labels must not change known slot placement.
assertRows(data.layoutPitchPlayers(barca.formation, barca.starters.slice().reverse()), [
  ['Joan García'],
  ['Gerard Martín', 'Eric García', 'Pau Cubarsí', 'Jules Koundé'],
  ['Pedri', 'Rodri'],
  ['Anthony Gordon', 'Dani Olmo', 'Lamine Yamal'],
  ['Raphinha']
]);
const form433 = data.layoutPitchPlayers('4-3-3', normal);
assertRows(form433, [
  ['Player 0'], ['Player 2', 'Player 5', 'Player 4', 'Player 1'],
  ['Player 7', 'Player 3', 'Player 6'], ['Player 10', 'Player 8', 'Player 9']
]);
const metadata = data.layoutPitchPlayers('4-2-3-1', normal.map((p, i) =>
  ({...p, subMinute: i === 0 ? "90'" : '', ratingEstimated: true})));
assert.equal(metadata.find(p => p.formationPlace === 1).subMinute, "90'");
assert.equal(metadata.find(p => p.formationPlace === 1).ratingEstimated, true);
for (const starters of [barca.starters.map(p => ({...p, formationPlace: 99})),
                        barca.starters.map(p => ({...p, formationPlace: 1})),
                        barca.starters.slice(0, 10)]) {
  const fallback = data.layoutPitchPlayers('4-2-3-1', starters);
  assert.equal(fallback.length, starters.length);
  assert.ok(fallback.every(p => Number.isFinite(p.x) && Number.isFinite(p.y)));
}
console.log('PASS: Barcelona/Atlético slot mapping, sides, formation changes and incomplete data');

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

assert.equal(data.pitchPlayerName({name: 'Lamine Yamal', shortName: 'L. Yamal'}), 'Yamal');
assert.equal(data.pitchPlayerName({shortName: 'F. de Jong'}), 'de Jong');
assert.equal(data.pitchPlayerName({name: 'Raphinha'}), 'Raphinha');
assert.equal(data.pitchMinute("45'+2'"), '45+2′');
assert.equal(data.pitchMinute('unknown'), '');
const pitchEvents = Array.from(data.pitchPlayerEvents({goals: 2, assists: 1, yellowCards: 1,
  subbedOut: true, subMinute: "78'", subPartner: 'Frenkie de Jong', pitchEvents: [
    {kind: 'goal', minute: "12'"}, {kind: 'goal', minute: "45'+2'", penalty: true},
    {kind: 'yellow', minute: "42'"}
  ]}));
assert.equal(pitchEvents[0].label, '×2');
assert.equal(pitchEvents[0].description, 'Goal · 12′\nGoal (penalty) · 45+2′');
assert.equal(pitchEvents[1].label, ''); // No invented minute when only stats are available.
assert.equal(pitchEvents[2].label, '42′');
assert.equal(pitchEvents[3].kind, 'subOut');
assert.equal(pitchEvents[3].label, '78′');
assert.equal(pitchEvents[3].description, 'Subbed off · 78′ · Frenkie de Jong');
console.log('PASS: clean player names, event counts, stoppage time and substitution details');

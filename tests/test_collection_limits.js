const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');
const source = fs.readFileSync(path.join(__dirname, '../qml/panels/FutBarPanel.qml'), 'utf8');
const data = vm.createContext({});
vm.runInContext(fs.readFileSync(path.join(__dirname, '../qml/data/FutData.js'), 'utf8').replace(/^\.pragma library\s*/, ''), data);

// Run the production callback, including nested parsing, under a time limit.
const request = source.slice(source.indexOf('id: internalMatchDetailRequest'));
const start = request.indexOf('onStreamFinished: {') + 'onStreamFinished: {'.length;
const end = request.indexOf('\n      }\n    }\n    stderr:', start);
assert.ok(end > start);
const script = new vm.Script('(function(){' + request.slice(start, end) + '\n})()');
const home = {id: '1', displayName: 'Home'}, away = {id: '2', displayName: 'Away'};
const team = (t, side) => ({homeAway: side, team: t, score: '1'});
const event = {text: 'Goal', type: {text: 'Goal'}, team: home, participants: [{athlete: {displayName: 'Player'}}]};
const payload = {
  id: '123', header: {league: {slug: 'esp.1'}, competitions: [{competitors: [team(home, 'home'), team(away, 'away')], status: {type: {state: 'post', description: 'Full Time'}}, details: Array(500).fill(event)}]},
  keyEvents: Array(500).fill(event),
  leaders: Array(40).fill({team: home, leaders: Array(100).fill({displayName: 'Goals', leaders: [{athlete: {displayName: 'Leader'}, value: 1}]})}),
  momentum: Array(500).fill(1),
  seasonseries: [{events: Array(100).fill({competitors: [team(home, 'home'), team(away, 'away')]})}],
  lastFiveGames: [home, away].map(t => ({team: t, events: Array(100).fill({opponent: away, gameResult: 'W', score: '1-0'})})),
  commentary: Array(100).fill({text: 'Kick', play: {period: {number: 5}, type: {text: 'Penalty - Scored'}}})
};
const root = {league: 'esp.1', matchDetail: {id: '123'}, matchDetailTab: 'stats', sanitizePlainText: String, sanitizeImageUrl: String, safeIdentifier: String};
script.runInNewContext({root, text: JSON.stringify(payload), internalMatchDetailRequest: {responseCurrent: true}, FutData: data, console, Qt: {formatDate: () => '2026-12-04'}}, {timeout: 1000});
assert.equal(root.matchDetailError, undefined);
assert.equal(root.matchDetailLoading, false);
const result = root.matchDetail;
assert.equal(result.events.length, 200);
assert.equal(result.leaders.length, 2);
assert.equal(result.leaders[0].categories.length, 16);
assert.equal(result.momentum.length, 150);
assert.equal(result.h2h.length, 10);
assert.equal(result.homeForm.length, 5);
assert.equal(result.awayForm.length, 5);
assert.equal(result.commentary.length, 60);
assert.equal(result.shootoutKicks.length, 40);

// Nested leaders used to multiply provider collections on the GUI thread.
data.boxPayload = {boxscore: {teams: [{team: home, statistics: []}, {team: away, statistics: []}]}, leaders: Array(100).fill({leaders: Array(100).fill({leaders: Array(100).fill({statistics: Array(100).fill({name: 'expectedGoals', displayValue: '1.5'})})})})};
vm.runInContext('boundedStats = parseBoxscoreStats(boxPayload, {id:"1"})', data, {timeout: 200});
assert.ok(data.boundedStats.length <= 64);
console.log('PASS: match details and nested statistics have field-specific collection limits');

const controller = fs.readFileSync(path.join(__dirname, '../qml/controllers/FutProfileRequests.qml'), 'utf8');
const search = controller.slice(controller.indexOf('id: internalSearchRequest'));
const searchStart = search.indexOf('onStreamFinished: {') + 'onStreamFinished: {'.length;
const searchEnd = search.indexOf('\n      }\n    }\n    stderr:', searchStart);
const searchRoot = {sanitizePlainText: String};
const searchData = {results: [null, ...Array(30).fill({type: 'player', contents: Array(200).fill({type: 'player', id: '123', sport: 'soccer', displayName: 'Player'})})]};
new vm.Script('(function(){' + search.slice(searchStart, searchEnd) + '\n})()').runInNewContext({root: searchRoot, internalSearchRequest: {responseCurrent: true}, text: JSON.stringify(searchData)}, {timeout: 200});
assert.equal(searchRoot.searchResults.length, 100);

const trending = fs.readFileSync(path.join(__dirname, '../qml/views/FutTrendingView.qml'), 'utf8');
const parseStart = trending.indexOf('function parseEvents(events)');
const parseEnd = trending.indexOf('readonly property var filteredMatches:', parseStart);
const trendingContext = vm.createContext({root: null, FutData: data, Qt: {formatDate: () => '', formatTime: () => ''}, rawMatches: []});
vm.runInContext(trending.slice(parseStart, parseEnd), trendingContext);
trendingContext.payload = Array.from({length: 1000}, (_, i) => ({id: String(i), uid: '', competitions: [{competitors: [team(home, 'home'), team(away, 'away')]}]}));
vm.runInContext('parseEvents(payload)', trendingContext, {timeout: 200});
assert.equal(trendingContext.rawMatches.length, 300);
console.log('PASS: production search and trending callbacks bound retained provider results');

const acc = {seasonYear: 2026, map: Object.create(null), seenSeries: Object.create(null)};
function bracketEvent(i, leg) {
  return {season: {year: 2026, slug: 'quarterfinals'}, competitions: [{series: {leg}, competitors: [team({id: String(i * 2 + 1), displayName: 'Club ' + i * 2}, 'home'), team({id: String(i * 2 + 2), displayName: 'Club ' + (i * 2 + 1)}, 'away')]}]};
}
data.collectTournamentBracketRounds(Array.from({length: 100}, (_, i) => bracketEvent(i, 1)), acc);
assert.equal(acc.map.Quarterfinals.length, 64);
data.collectTournamentBracketRounds([bracketEvent(0, 2)], acc);
assert.equal(acc.map.Quarterfinals.length, 64);
assert.equal(acc.map.Quarterfinals[0].isLeg2Found, true);
assert.equal(data.finishTournamentBracketRequest(acc).find(r => r.roundName === 'Quarterfinals').matchups.length, 64);
for (const slug of ['semifinals', 'final', 'round-of-16', 'round-of-32']) {
  const events = Array.from({length: 100}, (_, i) => { const e = bracketEvent(i, 1); e.season.slug = slug; return e; });
  data.collectTournamentBracketRounds(events, acc);
}
assert.equal(acc.seriesCount, 256);
assert.equal(Object.values(acc.map).reduce((n, rows) => n + rows.length, 0), 256);
console.log('PASS: capped bracket rounds retain updates to existing series');

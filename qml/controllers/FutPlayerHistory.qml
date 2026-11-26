import QtQuick

Item {
  id: history
  visible: false
  property string athleteId: ""
  property bool active: false
  property int season: new Date().getFullYear()
  property string competition: ""
  readonly property var parsed: parse(request.result)
  readonly property string seasonLabel: {
    for (var i = 0; i < parsed.seasons.length; i++) {
      if (parsed.seasons[i].value === String(season)) return parsed.seasons[i].label
    }
    return String(season)
  }
  readonly property var matches: parsed.matches
  readonly property var competitions: parsed.competitions
  readonly property bool loading: request.loading
  readonly property string error: request.error
  readonly property double updatedAt: request.updatedAt
  readonly property int retryInSeconds: request.retryInSeconds

  function refresh() { request.refresh() }

  function requestUrl(athlete, seasonYear, comp) {
    if (!/^\d{1,12}$/.test(String(athlete)) || !/^\d{4}$/.test(String(seasonYear)) || Number(seasonYear) < 1980 || Number(seasonYear) > new Date().getFullYear() + 1) return ""
    if (comp && !/^[a-z0-9_.-]{1,64}$/.test(comp)) return ""
    return "https://site.web.api.espn.com/apis/common/v3/sports/soccer/athletes/" + athlete + "/gamelog?season=" + seasonYear + (comp ? "&league=" + encodeURIComponent(comp) : "")
  }

  function _cleanText(value) {
    return typeof value === "string" ? value.slice(0, 160) : ""
  }

  function parse(data) {
    var result = { matches: [], competitions: [], seasons: [] }
    if (!data || typeof data !== "object") return result
    var filters = Array.isArray(data.filters) ? data.filters.slice(0, 16) : []
    filters.forEach(function(f) {
      if (!f || !Array.isArray(f.options)) return
      f.options.slice(0, 100).forEach(function(o) {
        if (!o) return
        var v = _cleanText(o.value), label = _cleanText(o.displayValue) || v
        if (f.name === "league" && /^[a-z0-9_.-]{1,64}$/.test(v)) result.competitions.push({ value: v, label: label })
        if (f.name === "season" && /^\d{4}$/.test(v)) result.seasons.push({ value: v, label: label })
      })
    })
    var names = Array.isArray(data.names) ? data.names.slice(0, 80) : []
    var events = data.events && typeof data.events === "object" ? data.events : {}
    var groups = Array.isArray(data.seasonTypes) ? data.seasonTypes.slice(0, 32) : []
    var seen = Object.create(null)
    groups.forEach(function(group) {
      var cats = group && Array.isArray(group.categories) ? group.categories.slice(0, 32) : []
      cats.forEach(function(cat) {
        var rows = cat && Array.isArray(cat.events) ? cat.events.slice(0, 200) : []
        rows.forEach(function(row) {
          if (!row || result.matches.length >= 200) return
          var id = String(row.eventId || ""), e = events[id]
          if (!/^\d{1,16}$/.test(id) || seen[id] || !e || typeof e !== "object") return
          seen[id] = true
          var stats = Array.isArray(row.stats) ? row.stats : []
          function stat(name) {
            var i = names.indexOf(name), value = i >= 0 ? String(stats[i]) : ""
            return /^\d{1,3}(\.\d{1,2})?$/.test(value) ? value : "—"
          }
          var goals = stat("totalGoals"), assists = stat("goalAssists"), shotsOnTarget = stat("shotsOnTarget")
          var saves = stat("saves"), goalsConceded = stat("goalsConceded"), totalShots = stat("totalShots")
          var yellows = stat("yellowCards"), reds = stat("redCards")
          var resStr = _cleanText(e.gameResult)
          var resUp = resStr.toUpperCase()
          var rating = "—"
          if (goals !== "—" && assists !== "—") {
            var base = 6.2
            if (resUp === "W") base += 0.35
            else if (resUp === "L") base -= 0.25
            base += Number(goals) * 1.1 + Number(assists) * 0.7
            if (shotsOnTarget !== "—") base += Number(shotsOnTarget) * 0.12
            else if (totalShots !== "—") base += Number(totalShots) * 0.05
            if (saves !== "—" && Number(saves) > 0) base += Math.min(1.8, Number(saves) * 0.25)
            if (goalsConceded !== "—" && Number(goalsConceded) > 0) base -= Math.min(1.0, Number(goalsConceded) * 0.25)
            if (yellows !== "—" && Number(yellows) > 0) base -= Number(yellows) * 0.2
            if (reds !== "—" && Number(reds) > 0) base -= Number(reds) * 1.0
            rating = Math.max(4.0, Math.min(10.0, base)).toFixed(1)
          }
          var opponent = e.opponent && typeof e.opponent === "object" ? _cleanText(e.opponent.displayName) : "Opponent"
          var opponentAbbr = e.opponent && typeof e.opponent === "object" ? _cleanText(e.opponent.abbreviation || e.opponent.shortDisplayName || "") : ""
          var date = _cleanText(e.gameDate)
          result.matches.push({ id: id, timestamp: Date.parse(date) || 0, date: date.slice(0, 10), leagueName: _cleanText(e.leagueName), matchTitle: (e.atVs === "@" ? "@ " : "vs ") + opponent, opponentName: opponent, opponentAbbr: opponentAbbr, score: _cleanText(e.score) || "—", result: resStr, goals: goals, assists: assists, saves: saves, rating: rating })
        })
      })
    })
    result.matches.sort(function(a, b) { return b.timestamp - a.timestamp })
    return result
  }

  onAthleteIdChanged: { season = new Date().getFullYear(); competition = "" }
  FutApiRequest {
    id: request
    responseKind: "gamelog"
    active: history.active && url !== ""
    url: history.requestUrl(history.athleteId, history.season, history.competition)
  }
}

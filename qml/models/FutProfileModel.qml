import QtQuick

// State owner and native QML profile/comparison logic; the panel exposes compatibility aliases.
QtObject {
  id: profileModel
  property bool showSearch: false
  property string searchQuery: ""
  property bool searchLoading: false
  property var searchResults: []
  property string searchError: ""
  property var selectedPlayerProfile: null
  property bool searchPlayerLoading: false
  property string searchPlayerStatsTab: "all"
  property string searchPlayerCardTab: "info"
  property string statsPlayerKey: ""
  property string statsPlayerLeague: ""
  property bool playerStatsLoading: false
  property var playerCompStatQueue: []
  property var playerCompStatCache: ({})
  property string clubNamesResolvedFor: ""
  property var clubNameQueue: []
  property var teamNameCache: ({})
  property var teamAbbrevCache: ({})
  property var teamShortCache: ({})
  property var transferTeamQueue: []
  property string _transferTeamInFlight: ""
  property string compStatInFlightUrl: ""
  property int _compStatRequestGen: 0
  property int compStatInFlightGen: 0
  property var clubAggQueue: []
  property var clubAggSums: ({})
  property string clubAggTarget: ""
  property var careerAggQueue: []
  property var careerAggSums: ({})
  property string careerAggTarget: ""
  property var selectedClubProfile: null
  property var clubProfileHistory: null
  property bool searchClubLoading: false
  property var _pendingClubProfile: null
  property int _clubFetchPending: 0
  property var clubLeaderQueue: []
  property var matchDetailJerseyUrls: []
  property string searchClubCardTab: "overview"
  property string clubSquadPositionFilter: "all"
  property int clubFixtureCarouselIndex: 0
  property string clubFixtureViewMode: "upcoming"
  property var _clubCache: ({})
  property var _playerCache: ({})
  property var _leagueStandingsCache: ({})
  property bool clubStandingsExpanded: false
  property var _teamAbbrevCache: ({})
  property var _teamShortCache: ({})

  function cacheProfile(cacheObj, id, profile, maxEntries) {
    var key = String(id || "")
    if (!key || !profile) return cacheObj || ({})
    var next = Object.assign({}, cacheObj || {})
    var limit = maxEntries || 24
    var keys = Object.keys(next)
    if (!next[key] && keys.length >= limit) {
      delete next[keys[0]]
    }
    next[key] = Object.assign({}, profile)
    return next
  }

  property bool showComparison: false
  property var comparisonProfiles: []
  readonly property int comparisonMaxPins: 4

  function comparisonNumber(value) {
    if (typeof value !== "string" && typeof value !== "number") return "—"
    var s = String(value)
    return /^\d+(?:\.\d+)?$/.test(s) && Number(s) <= 1e9 ? s : "—"
  }

  function comparisonSnapshot(profile, kind, context, identity, providerStats) {
    var fields = kind === "player"
      ? [["Appearances","seasonAppearances","appearances"],["Minutes","seasonMinutes","minutes"],["Goals","seasonGoals","totalGoals"],["Assists","seasonAssists","goalAssists"],["Shots","seasonShots","totalShots"],["On target","seasonShotsOnTarget","shotsOnTarget"],["Key passes","seasonKeyPasses","shotAssists"],["Tackles","seasonTackles","effectiveTackles"],["Interceptions","seasonInterceptions","interceptions"],["Yellow cards","seasonYellowCards","yellowCards"],["Red cards","seasonRedCards","redCards"],["Saves","seasonSaves","saves"],["Clean sheets","seasonCleanSheets","cleanSheet"]]
      : [["Played","gamesPlayed"],["Points","points"],["Wins","wins"],["Draws","ties"],["Losses","losses"],["Goals for","goalsFor"],["Goals against","goalsAgainst"]]
    var name = typeof profile.fullName === "string" ? profile.fullName : (typeof profile.displayName === "string" ? profile.displayName : "")
    var id = identity !== undefined ? identity : profile.id
    return {
      id: /^\d{1,16}$/.test(String(id)) ? String(id) : "",
      kind: kind,
      name: name.slice(0, 160),
      context: context,
      values: fields.map(function(f) {
        return { label: f[0], value: comparisonNumber(providerStats !== undefined && kind === "player" ? providerStats[f[2]] : profile[f[1]]) }
      }),
      form: kind === "club" ? (typeof profile.form === "string" ? profile.form : "").replace(/[^WDL]/g, "").slice(-5) : "",
      time: Date.now()
    }
  }

  function comparisonCompatible(a, b) {
    return !!(a && b && a.kind === b.kind && a.context !== "" && a.context === b.context)
  }

  function comparisonIndexOf(profiles, kind, id) {
    if (!Array.isArray(profiles) || !id) return -1
    for (var i = 0; i < profiles.length; i++) {
      if (profiles[i].kind === kind && profiles[i].id === String(id)) return i
    }
    return -1
  }

  function pinComparisonCandidate(profiles, candidate) {
    var current = Array.isArray(profiles) ? profiles.slice(0, comparisonMaxPins) : []
    if (!candidate || !/^\d{1,16}$/.test(candidate.id) || (candidate.kind !== "player" && candidate.kind !== "club")) {
      return { profiles: current, error: "This profile has no valid ESPN ID yet." }
    }
    if (current.length && current[0].kind !== candidate.kind) {
      return { profiles: current, error: "Clear the current pins to compare " + (candidate.kind === "player" ? "players." : "clubs.") }
    }
    var index = comparisonIndexOf(current, candidate.kind, candidate.id)
    if (index >= 0) {
      current[index] = candidate
      return { profiles: current, error: "", updated: true }
    }
    if (current.length >= comparisonMaxPins) {
      return { profiles: current, error: "All four comparison slots are full. Remove one to add another." }
    }
    current.push(candidate)
    return { profiles: current, error: "", updated: false }
  }

  function removeComparisonProfile(profiles, kind, id) {
    return Array.isArray(profiles) ? profiles.filter(function(p) { return p.kind !== kind || p.id !== String(id) }) : []
  }

  // Missing provider values remain unknown, including a metric absent from one player.
  function comparisonRows(profiles) {
    if (!profiles || profiles.length < 2 || profiles.length > comparisonMaxPins) return []
    var labels = []
    profiles.forEach(function(p) {
      p.values.forEach(function(v) {
        if (labels.indexOf(v.label) < 0) labels.push(v.label)
      })
    })
    return labels.map(function(label) {
      var values = profiles.map(function(p) {
        for (var i = 0; i < p.values.length; i++) {
          if (p.values[i].label === label) return p.values[i].value
        }
        return "—"
      })
      return { label: label, values: values, left: values[0], right: values[1] }
    }).filter(function(row) {
      return row.values.some(function(v) { return v !== "—" })
    })
  }

  function comparisonSameContext(profiles) {
    return Array.isArray(profiles) && profiles.length >= 2 && profiles.every(function(p) { return comparisonCompatible(profiles[0], p) })
  }

  function formatPassPercentage(value) {
    if (typeof value !== "number" && typeof value !== "string") return ""
    var raw = String(value).trim()
    if (raw.length > 32) return ""
    if (!/^\d+(?:\.\d+)?%?$/.test(raw)) return ""
    var percent = raw.endsWith("%")
    var num = Number(percent ? raw.slice(0, -1) : raw)
    if (!isFinite(num) || num < 0 || num > 100) return ""
    return Math.round(!percent && num <= 1 ? num * 100 : num) + "%"
  }

  function applySingleStatMap(prof, statMap, label) {
    if (!prof || !statMap) return prof
    var p = Object.assign({}, prof)

    p.seasonAppearances = (statMap["appearances"] || statMap["starts"]) ? String(statMap["appearances"] || statMap["starts"]) : "0"
    p.seasonGoals = statMap["totalGoals"] !== undefined ? String(statMap["totalGoals"]) : "0"
    p.seasonAssists = statMap["goalAssists"] !== undefined ? String(statMap["goalAssists"]) : "0"
    p.seasonKeyPasses = statMap["shotAssists"] !== undefined ? String(statMap["shotAssists"]) : "0"
    p.seasonPassPct = formatPassPercentage(statMap["passPct"])
    p.seasonTackles = (statMap["effectiveTackles"] || statMap["totalTackles"]) ? String(statMap["effectiveTackles"] || statMap["totalTackles"]) : ""
    p.seasonInterceptions = statMap["interceptions"] ? String(statMap["interceptions"]) : ""
    p.seasonShots = statMap["totalShots"] !== undefined ? String(statMap["totalShots"]) : "0"
    p.seasonShotsOnTarget = statMap["shotsOnTarget"] !== undefined ? String(statMap["shotsOnTarget"]) : "0"
    p.seasonSaves = statMap["saves"] ? String(statMap["saves"]) : ""
    p.seasonCleanSheets = statMap["cleanSheet"] ? String(statMap["cleanSheet"]) : ""
    var gkConceded = statMap["goalsConceded"] !== undefined ? statMap["goalsConceded"] : statMap["goalsAgainst"]
    p.seasonGoalsConceded = gkConceded !== undefined ? String(gkConceded) : "0"
    var gkShotsFacedRaw = statMap["shotsFaced"] !== undefined ? statMap["shotsFaced"] : statMap["shotsOnGoalFaced"]
    var gkSavesNum = parseFloat(statMap["saves"] || "0") || 0
    var gkConcededNum = parseFloat(p.seasonGoalsConceded || "0") || 0
    var gkShotsFacedNum = gkShotsFacedRaw !== undefined ? (parseFloat(gkShotsFacedRaw) || 0) : (gkSavesNum + gkConcededNum)
    p.seasonShotsFaced = gkShotsFacedNum > 0 ? String(Math.round(gkShotsFacedNum)) : "0"
    if (gkShotsFacedNum > 0) {
      p.seasonSavePct = Math.round((gkSavesNum / gkShotsFacedNum) * 100) + "%"
    } else if (statMap["savePct"] !== undefined) {
      p.seasonSavePct = formatPassPercentage(statMap["savePct"]) || "—"
    } else {
      p.seasonSavePct = "—"
    }
    var gkPkSaved = statMap["penaltyKicksSaved"] !== undefined ? statMap["penaltyKicksSaved"] : statMap["penaltiesSaved"]
    p.seasonPenaltySaves = gkPkSaved !== undefined ? String(gkPkSaved) : "0"
    p.seasonChances = statMap["bigChanceCreated"] ? String(statMap["bigChanceCreated"]) : ""

    p.seasonYellowCards = statMap["yellowCards"] !== undefined ? String(statMap["yellowCards"]) : "0"
    p.seasonRedCards = statMap["redCards"] !== undefined ? String(statMap["redCards"]) : "0"

    var fc = statMap["foulsCommitted"] !== undefined ? statMap["foulsCommitted"] : "0"
    var fs = statMap["foulsSuffered"] !== undefined ? statMap["foulsSuffered"] : "0"
    p.seasonFouls = fc + " / " + fs
    p.seasonFoulsCommitted = String(fc)
    p.seasonFoulsSuffered = String(fs)

    if (statMap["minutes"] !== undefined && parseInt(statMap["minutes"]) > 0) {
      p.seasonMinutes = String(statMap["minutes"])
      var aInt = parseInt(p.seasonAppearances || "0")
      var mInt = parseInt(statMap["minutes"])
      if (mInt > 0 && aInt > 0) {
        p.seasonMinPerApp = Math.round(mInt / aInt) + "'"
      } else {
        p.seasonMinPerApp = "—"
      }
    } else {
      p.seasonMinutes = "0"
      p.seasonMinPerApp = "—"
    }

    var subIn = statMap["subIns"] || "0"
    var subOut = statMap["subOuts"] || "0"
    p.seasonSubIns = String(subIn)
    p.seasonSubOuts = String(subOut)
    p.seasonSubs = String((parseInt(subIn) || 0) + (parseInt(subOut) || 0))

    var curGoals = parseFloat(p.seasonGoals || "0")
    var curShots = parseFloat(p.seasonShots || "0")
    var curSog = parseFloat(p.seasonShotsOnTarget || "0")
    if (curShots > 0 && curGoals >= 0) {
      p.goalConversionRate = ((curGoals / curShots) * 100).toFixed(1) + "%"
    } else {
      p.goalConversionRate = "—"
    }
    if (curShots > 0 && curSog >= 0) {
      p.shotAccuracy = Math.round((curSog / curShots) * 100) + "%"
    } else if (statMap["shotPct"]) {
      p.shotAccuracy = Math.round(parseFloat(statMap["shotPct"])) + "%"
    } else {
      p.shotAccuracy = "—"
    }

    var lb = statMap["accurateLongBalls"] || statMap["totalLongBalls"]
    var kp = statMap["shotAssists"]
    p.longBalls = (lb !== undefined && lb !== "") ? String(lb) : "0"
    p.keyPasses = (kp !== undefined && kp !== "") ? String(kp) : "0"
    if (p.longBalls && p.keyPasses && (p.longBalls !== "0" || p.keyPasses !== "0")) {
      p.passDistribution = p.longBalls + " LB · " + p.keyPasses + " KP"
    } else {
      p.passDistribution = "—"
    }

    p.seasonStatMap = Object.assign({}, statMap)
    if (p.seasonPassPct !== "") p.seasonStatMap["passPct"] = p.seasonPassPct
    if (label) p.selectedSeasonYear = label

    return p
  }

  function formatCompetitionName(lg) {
    if (!lg || typeof lg !== "string") return { full: "Competition", short: "Comp" }
    var l = lg.toLowerCase()
    var known = {
      "esp.1": { full: "LaLiga", short: "LaLiga" },
      "esp.2": { full: "LaLiga 2", short: "Segunda" },
      "esp.copa_del_rey": { full: "Copa del Rey", short: "Copa" },
      "esp.super_cup": { full: "Supercopa", short: "Supercopa" },
      "esp.joan_gamper": { full: "Joan Gamper", short: "Gamper" },
      "eng.1": { full: "Premier League", short: "PL" },
      "eng.2": { full: "Championship", short: "Championship" },
      "eng.fa": { full: "FA Cup", short: "FA Cup" },
      "eng.league_cup": { full: "Carabao Cup", short: "EFL Cup" },
      "eng.charity": { full: "Community Shield", short: "Shield" },
      "ger.1": { full: "Bundesliga", short: "Bundesliga" },
      "ger.dfb_pokal": { full: "DFB-Pokal", short: "DFB-Pokal" },
      "ger.super_cup": { full: "DFL-Supercup", short: "Supercup" },
      "ita.1": { full: "Serie A", short: "Serie A" },
      "ita.coppa_italia": { full: "Coppa Italia", short: "Coppa" },
      "ita.super_cup": { full: "Supercoppa", short: "Supercoppa" },
      "fra.1": { full: "Ligue 1", short: "Ligue 1" },
      "fra.coupe_de_france": { full: "Coupe de France", short: "Coupe" },
      "fra.trophee_champions": { full: "Trophée des Champions", short: "Trophée" },
      "uefa.champions": { full: "Champions League", short: "UCL" },
      "uefa.europa": { full: "Europa League", short: "UEL" },
      "uefa.europa.conf": { full: "Conference League", short: "UECL" },
      "uefa.super_cup": { full: "UEFA Super Cup", short: "Super Cup" },
      "usa.1": { full: "MLS", short: "MLS" },
      "usa.us_open": { full: "US Open Cup", short: "US Open" },
      "por.1": { full: "Liga Portugal", short: "Liga PT" },
      "ned.1": { full: "Eredivisie", short: "Eredivisie" },
      "sau.1": { full: "Saudi Pro League", short: "SPL" },
      "bra.1": { full: "Brasileirão", short: "Brasileirão" },
      "uefa.euro": { full: "Euro", short: "Euro" },
      "uefa.euroq": { full: "Euro Qualifiers", short: "Euro Q" },
      "fifa.world": { full: "World Cup", short: "World Cup" },
      "fifa.worldq.uefa": { full: "World Cup Qualifiers", short: "WC Q" },
      "uefa.nations": { full: "Nations League", short: "Nations" },
      "fifa.friendly": { full: "Friendly", short: "Friendly" },
      "conmebol.america": { full: "Copa América", short: "Copa América" },
      "conmebol.copa_america": { full: "Copa América", short: "Copa América" },
      "fifa.cwc": { full: "Club World Cup", short: "CWC" }
    }
    if (known[l]) return known[l]
    if (l.indexOf("fifa.worldq") === 0) return { full: "World Cup Qualifiers", short: "WC Q" }
    var pretty = l.replace(/^[a-z0-9_]+\./, "").replace(/_/g, " ")
    pretty = pretty.charAt(0).toUpperCase() + pretty.slice(1)
    return { full: pretty, short: pretty.slice(0, 10) }
  }

  function isValidEspnApiUrl(url) {
    if (typeof url !== "string" || url.length === 0 || url.length > 1024) return false
    var trimmed = url.trim()
    if (trimmed.charAt(0) === "-") return false
    return /^https:\/\/(?:sports\.core\.api|site\.api|site\.web\.api)\.espn\.com\/(?:v2\/sports\/soccer|apis)\/[a-zA-Z0-9_.\/?:=&%+-]+$/.test(trimmed)
  }

  function formatTransferValue(rawAmt, amtType, currencyObj, sanitizeFn) {
    var sanitize = sanitizeFn || function(s) {
      if (s === undefined || s === null) return ""
      return String(s).replace(/<[^>]*>/g, "").replace(/["'\\\r\n\t]/g, "").trim()
    }
    var currSign = "€"
    if (currencyObj) {
      if (currencyObj.sign) {
        currSign = sanitize(currencyObj.sign)
      } else if (currencyObj.code === "GBP") {
        currSign = "£"
      } else if (currencyObj.code === "USD") {
        currSign = "$"
      } else if (currencyObj.code === "EUR") {
        currSign = "€"
      }
    }
    var numVal = Number(rawAmt)
    if (!isNaN(numVal) && numVal > 0) {
      if (numVal >= 1000000) {
        var mVal = Math.round((numVal / 1000000) * 10) / 10
        return currSign + (mVal === Math.floor(mVal) ? Math.floor(mVal) : mVal) + "M"
      } else if (numVal >= 1000) {
        var kVal = Math.round((numVal / 1000) * 10) / 10
        return currSign + (kVal === Math.floor(kVal) ? Math.floor(kVal) : kVal) + "K"
      }
      return currSign + Math.round(numVal)
    }
    var strAmt = sanitize(String(rawAmt || "")).toLowerCase().trim()
    var strType = sanitize(String(amtType || "")).toLowerCase().trim()
    if (strAmt === "free" || strType === "free") return "Free Transfer"
    if (strAmt === "loan" || strType === "loan") return "Loan"
    if (strAmt === "undisclosed" || strType === "undisclosed") return "Undisclosed"
    if (strType === "fee" && (rawAmt === "" || numVal === 0)) return "Undisclosed Fee"
    if (rawAmt !== "" && isNaN(numVal)) return sanitize(String(rawAmt))
    if (amtType !== "") return sanitize(String(amtType))
    return "Undisclosed"
  }

  function resolveTeamNameFromRef(ref, teamTabLabelFn, teamNameForIdFn) {
    if (!ref || typeof ref !== "string") return { name: "", shortName: "", abbrev: "", logo: "", id: "" }
    var labelFn = teamTabLabelFn || function(n) { return n }
    var nameCache = profileModel.teamNameCache || ({})
    var shortCache = profileModel.teamShortCache || ({})
    var abbrevCache = profileModel.teamAbbrevCache || ({})

    if (ref.indexOf("/faux") !== -1 || ref.indexOf("faux?") !== -1) {
      var dMatch = ref.match(/[?&]displayName=([^&]+)/)
      if (dMatch) {
        var dn = dMatch[1].replace(/\+/g, " ")
        try { dn = decodeURIComponent(dn) } catch (e) {}
        return { name: dn, shortName: labelFn(dn, "", "short") || dn, abbrev: labelFn(dn, "", "abbrev") || dn, logo: "", id: "" }
      }
      var nMatch = ref.match(/[?&]name=([^&]+)/)
      if (nMatch) {
        var nn = nMatch[1].replace(/\+/g, " ")
        try { nn = decodeURIComponent(nn) } catch (e) {}
        return { name: nn, shortName: labelFn(nn, "", "short") || nn, abbrev: labelFn(nn, "", "abbrev") || nn, logo: "", id: "" }
      }
      var lMatch = ref.match(/[?&]location=([^&]+)/)
      if (lMatch) {
        var ln = lMatch[1].replace(/\+/g, " ")
        try { ln = decodeURIComponent(ln) } catch (e) {}
        return { name: ln, shortName: labelFn(ln, "", "short") || ln, abbrev: labelFn(ln, "", "abbrev") || ln, logo: "", id: "" }
      }
      var slugM = ref.match(/[?&]slug=([^&]+)/)
      if (slugM) {
        try {
          var s = decodeURIComponent(slugM[1].replace(/[-_]/g, " "))
          var sName = s.charAt(0).toUpperCase() + s.slice(1)
          return { name: sName, shortName: labelFn(sName, "", "short") || sName, abbrev: labelFn(sName, "", "abbrev") || sName, logo: "", id: "" }
        } catch (e) {
          return { name: slugM[1], shortName: slugM[1], abbrev: "FA", logo: "", id: "" }
        }
      }
      return { name: "Unattached", shortName: "Free Agent", abbrev: "FA", logo: "", id: "" }
    }

    var tMatch = ref.match(/\/teams\/(\d+)/)
    if (tMatch) {
      var tid = tMatch[1]
      var knownName = nameCache[tid] || (teamNameForIdFn ? teamNameForIdFn(tid) : "") || ""
      var knownShort = shortCache[tid] || ""
      var knownAbbr = abbrevCache[tid] || ""
      var p = profileModel.selectedPlayerProfile
      if (p) {
        var lists = [p.clubOptions, p.careerHistory]
        for (var li = 0; li < lists.length; li++) {
          var arr = lists[li]
          if (!Array.isArray(arr)) continue
          for (var ci = 0; ci < arr.length; ci++) {
            if (String(arr[ci].teamId) === String(tid)) {
              if (!knownName && arr[ci].name) knownName = arr[ci].name
              if (!knownShort && arr[ci].shortName) knownShort = arr[ci].shortName
              if (!knownAbbr && arr[ci].abbreviation) knownAbbr = arr[ci].abbreviation
              break
            }
          }
        }
      }
      var finalName = knownName !== "" ? knownName : ("Team " + tid)
      if (!knownShort && finalName) knownShort = labelFn(finalName, "", "short", tid)
      if (!knownAbbr && finalName) knownAbbr = labelFn(finalName, "", "abbrev", tid)
      return {
        id: tid,
        name: finalName,
        shortName: knownShort || finalName,
        abbrev: knownAbbr || finalName,
        logo: "https://a.espncdn.com/i/teamlogos/soccer/500/" + tid + ".png"
      }
    }
    return { name: "", shortName: "", abbrev: "", logo: "", id: "" }
  }
}

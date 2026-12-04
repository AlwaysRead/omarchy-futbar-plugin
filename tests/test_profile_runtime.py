"""Keep profile navigation and request completion working after controller extraction."""
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest
ROOT=Path(__file__).resolve().parents[1]
SHELL=Path(os.environ.get('FUTBAR_SHELL_ROOT','/usr/share/omarchy/shell'))


@unittest.skipUnless(shutil.which('quickshell') and os.environ.get('WAYLAND_DISPLAY') and (SHELL/'Ui').is_dir(),'Omarchy runtime is required')
class ProfileRuntimeTests(unittest.TestCase):
    def test_player_then_club_profiles_complete(self):
        with tempfile.TemporaryDirectory(prefix='futbar-profile-test-') as directory:
            work=Path(directory); plugin=work/'plugin'
            shutil.copytree(ROOT/'qml',plugin/'qml')
            shutil.copytree(ROOT/'lib',plugin/'lib',ignore=shutil.ignore_patterns('__pycache__'))
            for name in ('Commons','Ui','services'):
                (work/name).symlink_to(SHELL/name,target_is_directory=True)
            panel=plugin/'qml/panels/FutBarPanel.qml'
            panel.write_text(panel.read_text().replace('Quickshell.env("HOME") + "/.local/state/omarchy/futbar.json"',json.dumps(str(work/'favorite.json'))))
            panel.write_text(panel.read_text().replace('["omarchy", "shell", "-q", "shell", "setBarWidget"','["true", "shell", "-q", "shell", "setBarWidget"'))
            (work/'favorite.json').write_text(json.dumps({'teamName':'Fixture club','teamId':'83','league':'esp.1','antiSpoiler':True,'enableNotifications':False}))
            (plugin/'lib/fetch_json.py').write_text('''
import json,sys,time
import datetime
url=sys.argv[-1]
time.sleep(.05)
data={'events':[],'items':[],'sports':[],'leagues':[],'categories':[]}
if '/standings?' in url:
 data={'children':[{'name':'Fixture league','standings':{'entries':[{'team':{'id':'83','displayName':'Fixture club'},'stats':[{'name':'rank','value':1},{'name':'points','value':35}]}]}}]}
if '/athletes/123' in url:
 data.update({'id':'123','fullName':'Fixture player','displayName':'Fixture player'})
if '/athletes/456' in url:
 data.update({'id':'456','fullName':'Second player','displayName':'Second player'})
if '/transactions' in url:
 base=datetime.date(2020,1,1)
 data={'items':[{'date':(base+datetime.timedelta(days=i)).isoformat(),'amount':str(i+1)} for i in range(200)]}
if '/statisticslog' in url:
 def entry(i,league,team):
  return {'season':{'$ref':'https://sports.core.api.espn.com/v2/seasons/2026'},'statistics':[{'type':'total','league':{'$ref':'https://sports.core.api.espn.com/v2/leagues/'+league},'team':{'$ref':'https://sports.core.api.espn.com/v2/teams/'+str(team)},'statistics':{'$ref':'https://sports.core.api.espn.com/v2/sports/soccer/statistics/'+str(i)}}]}
 data={'entries':[entry(i,'fixture.'+str(i),83) for i in range(200)]+[entry(201,'esp.1',83),entry(202,'esp.1',84)]}
if '/teams/83' in url:
 data.update({'team':{'id':'83','displayName':'Fixture club','record':{'items':[]}}})
if '/roster' in url:
 data={'athletes':[{'id':str(i+1),'displayName':'Fixture player '+str(i+1),'position':{'displayName':'Forward'},'citizenship':'Fixtureland','headshot':{'href':'https://images.example/player.png'},'flag':{'href':'https://images.example/flag.png','alt':'Fixtureland'}} for i in range(200)]}
print(json.dumps(data))
''')
            for helper in ('fetch_image.py','fetch_photo.py'):
                (plugin/'lib'/helper).write_text('print("")\n')
            (work/'shell.qml').write_text('''
import QtQuick
import QtQuick.Window
import Quickshell
import "plugin/qml/panels"
import "plugin/qml/views/profile" as ProfileViews
ShellRoot {
 id: test
 property int phase: 0
 property int ticks: 0
 FutBarPanel { id: panel; manageIpc: false }
 function find(item,name) {
  if(item.objectName===name)return item
  for(var i=0;i<item.children.length;i++){var found=find(item.children[i],name);if(found)return found}
  return null
 }
 function countNamed(item,name) {
  var count=item.objectName===name?1:0
  for(var i=0;i<item.children.length;i++)count+=countNamed(item.children[i],name)
  return count
 }
 Window {visible:true;width:360;height:800
  ProfileViews.FutPlayerInfoTab {id:playerInfo;root:panel;width:336;visible:!!panel.selectedPlayerProfile && panel.searchPlayerCardTab==="info"}
  ProfileViews.FutPlayerStatsTab {id:playerStats;root:panel;width:336;visible:!!panel.selectedPlayerProfile && panel.searchPlayerCardTab==="stats"}
  ProfileViews.FutClubOverviewTab {id:overview;root:panel;width:336;visible:panel.searchClubCardTab==="overview"}
  ProfileViews.FutClubSquadTab {id:squad;root:panel;width:336;visible:!!panel.selectedClubProfile && panel.searchClubCardTab==="squad"}
 }
 Timer {
  interval: 50; running: true; repeat: true
  onTriggered: {
   test.ticks++
   if (test.ticks>100) { console.error("PROFILE_TIMEOUT",test.phase,panel._clubFetchPending); Qt.quit() }
   if (test.phase === 0 && test.ticks > 2) {
    if(panel.openComparison()) {console.error("EMPTY_COMPARISON_FAILURE");Qt.quit();return}
    if(panel.comparisonNumber(undefined)!=="—" || panel.comparisonNumber("0")!=="0" || panel.comparisonNumber("12 minutes")!=="—") {console.error("COMPARISON_NUMBER_FAILURE");Qt.quit();return}
    var cmpA=panel.comparisonSnapshot({id:"1",fullName:"Player",seasonGoals:"2"},"player","2026 · esp.1")
    var cmpB=panel.comparisonSnapshot({id:"2",fullName:"Player 2"},"player","2026 · esp.1")
    if(!panel.comparisonCompatible(cmpA,cmpB) || panel.comparisonCompatible(cmpA,Object.assign({},cmpB,{context:""})) || panel.comparisonCompatible(cmpA,Object.assign({},cmpB,{kind:"club"})) || cmpB.values[0].value!=="—") {console.error("COMPARISON_COMPAT_FAILURE");Qt.quit();return}
    var det=panel.comparisonSnapshot({id:"9",fullName:"Detailed",seasonGoals:"999"},"player","2026 · esp.1","9",{totalGoals:"0",minutes:"180",shotsOnTarget:"4"})
    if(det.values[2].value!=="0" || det.values[3].value!=="—" || det.values[1].value!=="180" || panel.comparisonRows([det,det]).length!==3) {console.error("COMPARISON_PROVIDER_FAILURE");Qt.quit();return}
    var pctCases=[[0.86,"86%"],["86%","86%"],[86,"86%"],[0,"0%"],["0%","0%"],[1,"100%"],["1%","1%"]]
    for(var pi=0;pi<pctCases.length;pi++) {
     var pctIn=pctCases[pi][0], pctExp=pctCases[pi][1]
     if(panel.formatPassPercentage(pctIn)!==pctExp) {console.error("PASS_PCT_FAILURE",pctIn);Qt.quit();return}
     panel.selectedPlayerProfile={id:"1",fullName:"Pct"}
     panel.applySingleStatMap({passPct:pctIn,appearances:"10"},"2026")
     panel.applySingleStatMap({passPct:pctIn,appearances:"10"},"2026")
     panel.applySingleStatMap(panel.selectedPlayerProfile.seasonStatMap,"2026")
     if(panel.selectedPlayerProfile.seasonPassPct!==pctExp) {console.error("STAT_MAP_REPEAT_FAILURE",pctIn,panel.selectedPlayerProfile.seasonPassPct);Qt.quit();return}
    }
    var badPct=[null,undefined,"","NaN","Infinity","86junk",-1,101,{},[]]
    for(var bi=0;bi<badPct.length;bi++) {
     if(panel.formatPassPercentage(badPct[bi])!=="") {console.error("BAD_PCT_FAILURE",bi);Qt.quit();return}
    }
    panel.selectedPlayerProfile={id:"77",fullName:"Keeper",position:"Goalkeeper"}
    panel.applySingleStatMap({appearances:"20",saves:"45",goalsConceded:"15",cleanSheet:"8"},"2026")
    if(panel.selectedPlayerProfile.seasonSavePct!=="75%" || panel.selectedPlayerProfile.seasonShotsFaced!=="60" || panel.selectedPlayerProfile.seasonGoalsConceded!=="15") {
     console.error("GK_STAT_MAP_FAILURE",panel.selectedPlayerProfile.seasonSavePct,panel.selectedPlayerProfile.seasonShotsFaced);Qt.quit();return
    }
    var parsedStats=panel.parseStats({stats:[{name:"goals",leaders:[{value:12,athlete:{id:"99",displayName:"Leader One",jersey:"9"},team:{id:"83",displayName:"Fixture club"}}]}]})
    if(!parsedStats.goals.length || parsedStats.goals[0].id!=="99" || parsedStats.goals[0].teamId!=="83") {
     console.error("PARSE_STATS_ID_FAILURE",JSON.stringify(parsedStats));Qt.quit();return
    }
    panel.rawSavesLeaders=[{athleteId:"77",teamId:"83",teamLogo:"",value:"45"}];panel.rebuildCardStats();panel.savedFavorite={teamName:"Fixture club",teamId:"83",league:"eng.1",antiSpoiler:true,enableNotifications:false};
    if(panel.statsSaves.length!==0 || panel.rawSavesLeaders.length!==0) {console.error("LEAGUE_CHANGE_SAVES_FAILURE");Qt.quit();return}
    panel.savedFavorite={teamName:"Fixture club",teamId:"83",league:"esp.1",antiSpoiler:true,enableNotifications:false}
    panel.selectedPlayerProfile=null
    panel.openPlayerSearchDetail({id:"123",displayName:"Initial player",subtitle:"",leagueSlug:"esp.1",image:"",webUrl:""})
    test.phase=1
   } else if (test.phase===1 && !panel.searchPlayerLoading && !panel.searchPlayerTransactionsRequest.running && !panel.searchPlayerLogRequest.running && panel.selectedPlayerProfile && panel.selectedPlayerProfile.fullName === "Fixture player") {
    var first=Object.assign({},panel.selectedPlayerProfile)
    var comps=panel.currentSeasonComps()
    if(comps.length!==16 || comps[0].league!=="esp.1" || comps[1].league!=="esp.1" || comps[0].teamId!=="83" || comps[1].teamId!=="84") {console.error("SEASON_COMP_LIMIT_FAILURE",JSON.stringify(comps));Qt.quit();return}
    var competitionButtons=find(playerStats,"playerCompetitionButtons")
    panel.searchPlayerStatsTab="tournament"
    if(!competitionButtons || competitionButtons.count!==0) {console.error("HIDDEN_STATS_COMPETITIONS_FAILURE");Qt.quit();return}
    panel.searchPlayerCardTab="stats"
    if(competitionButtons.count!==16) {console.error("VISIBLE_STATS_COMPETITIONS_FAILURE",competitionButtons.count);Qt.quit();return}
    panel.searchPlayerStatsTab="all"
    if(competitionButtons.count!==0) {console.error("HIDDEN_SELECTOR_COMPETITIONS_FAILURE",competitionButtons.count);Qt.quit();return}
    panel.searchPlayerCardTab="info"
    if(first.transferHistory.length!==40 || first.transferHistoryTotal!==200 || first.transferHistory[0].rawAmount!==200) {console.error("TRANSFER_PARSE_LIMIT_FAILURE",first.transferHistory.length,first.transferHistoryTotal,first.transferHistory[0] && first.transferHistory[0].rawAmount);Qt.quit();return}
    var nations=[], career=[], transfers=[]
    for(var ri=0;ri<100;ri++) {
     nations.push({id:"n"+ri,name:"Nation "+ri,logo:"",isYouth:false,type:"Senior",seasons:"",seasonCount:""})
     career.push({teamId:String(ri+1),name:"Club "+ri,teamLogo:"",years:"2020"})
     transfers.push({fromName:"From "+ri,fromShort:"From",fromAbbr:"F",fromLogo:"https://images.example/from.png",toName:"To "+ri,toShort:"To",toAbbr:"T",toLogo:"https://images.example/to.png",fee:"Free",rawAmount:0,date:"2020",year:"2020",timestamp:ri})
    }
    first.nationalTeams=nations;first.careerHistory=career;first.transferHistory=transfers;first.transferHistoryTotal=100;first.transferHistoryTruncated=true
    panel.selectedPlayerProfile=first;panel.searchPlayerCardTab="info"
    var nationalRows=find(playerInfo,"playerNationalTeamsRows"),careerRows=find(playerInfo,"playerCareerRows"),transferRows=find(playerInfo,"playerTransferRows")
    if(!nationalRows || nationalRows.count!==12 || !careerRows || careerRows.count!==10 || !transferRows || transferRows.count!==20) {console.error("PLAYER_INFO_LIMIT_FAILURE",nationalRows && nationalRows.count,careerRows && careerRows.count,transferRows && transferRows.count);Qt.quit();return}
    panel.searchPlayerCardTab="stats"
    if(nationalRows.count!==0 || careerRows.count!==0 || transferRows.count!==0 || countNamed(playerInfo,"playerTransferFromLogo")!==0 || countNamed(playerInfo,"playerTransferToLogo")!==0) {console.error("HIDDEN_PLAYER_INFO_FAILURE",nationalRows.count,careerRows.count,transferRows.count);Qt.quit();return}
    panel.searchPlayerCardTab="info"
    var showTransfers=find(playerInfo,"showMoreTransfers")
    if(!showTransfers || !showTransfers.visible) {console.error("TRANSFER_MORE_BUTTON_FAILURE");Qt.quit();return}
    showTransfers.clicked()
    if(transferRows.count!==40 || showTransfers.visible || countNamed(playerInfo,"playerTransferFromLogo")!==40 || countNamed(playerInfo,"playerTransferToLogo")!==40) {console.error("TRANSFER_PAGE_LIMIT_FAILURE",transferRows.count);Qt.quit();return}
    first.availableSeasons=[{seasonYear:2026,competitions:[{league:"esp.1",url:"fixture-stats"}]}]
    first.seasonGoals="5";panel.selectedPlayerProfile=first;panel.searchPlayerStatsTab="tournament"
    panel.playerCompStatCache={"fixture-stats":{appearances:"20",totalGoals:"5"}}
    panel.pinComparison()
    if(panel.showComparison || panel.comparisonProfiles.length!==1 || panel.comparisonProfiles[0].id!=="123") {console.error("FIRST_PIN_FAILURE");Qt.quit();return}
    panel.openPlayerSearchDetail({id:"456",displayName:"Second player",subtitle:"",leagueSlug:"esp.1",image:"",webUrl:""})
    test.phase=10
   } else if(test.phase===10 && !panel.searchPlayerLoading && panel.selectedPlayerProfile && panel.selectedPlayerProfile.fullName==="Second player") {
    var second=Object.assign({},panel.selectedPlayerProfile)
    second.availableSeasons=[{seasonYear:2026,competitions:[{league:"esp.1",url:"fixture-stats"}]}]
    second.seasonGoals="7";panel.selectedPlayerProfile=second;panel.searchPlayerStatsTab="tournament"
    panel.playerCompStatCache={"fixture-stats":{appearances:"21",totalGoals:"7"}}
    panel.pinComparison()
    if(panel.showComparison || panel.comparisonProfiles.length!==2 || panel.comparisonProfiles[0].id!=="123" || panel.comparisonProfiles[1].id!=="456") {console.error("SECOND_PIN_FAILURE");Qt.quit();return}
    if(!panel.openComparison() || !panel.showComparison || panel.currentViewKey!=="comparison") {console.error("OPEN_COMPARISON_FAILURE");Qt.quit();return}
    panel.showComparison=false
    panel.pinComparison()
    if(panel.showComparison || panel.comparisonProfiles.length!==2 || panel.comparisonProfiles[0].id!=="123") {console.error("UPDATE_PIN_FAILURE");Qt.quit();return}
    panel.removeComparison("player","123")
    if(panel.comparisonProfiles.length!==1 || panel.comparisonProfiles[0].id!=="456") {console.error("REMOVE_PIN_FAILURE");Qt.quit();return}
    var cmpP1=panel.comparisonSnapshot({id:"1",fullName:"Player",seasonGoals:"2"},"player","2026 · esp.1")
    var cmpP2=panel.comparisonSnapshot({id:"2",fullName:"Player 2"},"player","2026 · esp.1")
    var cmpClub=panel.comparisonSnapshot({id:"83",displayName:"Club"},"club","2026 · esp.1")
    if(!panel.comparisonSameContext([cmpP1,cmpP2,cmpP1,cmpP2]) || panel.comparisonSameContext([cmpP1,Object.assign({},cmpP1,{context:"2025"})])) {console.error("COMPARISON_CONTEXT_FAILURE");Qt.quit();return}
    if(!panel.comparisonRows([cmpP1,cmpP2,cmpP1,cmpP2])[0] || panel.comparisonRows([cmpP1,cmpP2,cmpP1,cmpP2])[0].values.length!==4) {console.error("COMPARISON_ROWS_FAILURE");Qt.quit();return}
    panel.comparisonProfiles=[cmpP1,cmpP2,panel.comparisonSnapshot({id:"789",fullName:"Third"},"player","2026 · esp.1"),panel.comparisonSnapshot({id:"999",fullName:"Fourth"},"player","2026 · esp.1")]
    var capMsg=panel.pinComparison()
    if(panel.comparisonProfiles.length!==4 || capMsg.indexOf("full")<0) {console.error("COMPARISON_CAPACITY_FAILURE",capMsg);Qt.quit();return}
    panel.comparisonProfiles=[cmpClub]
    var mixMsg=panel.pinComparison()
    if(panel.comparisonProfiles.length!==1 || mixMsg.indexOf("players")<0) {console.error("COMPARISON_MIXED_FAILURE",mixMsg);Qt.quit();return}
    panel.comparisonProfiles=[]
    panel.showComparison=false
    panel.openClubSearchDetail({id:"83",displayName:"Initial club",subtitle:"La Liga",leagueSlug:"esp.1",image:"",webUrl:""})
    test.phase=2
   } else if (test.phase===2 && !panel.searchClubLoading && panel.selectedClubProfile && panel.selectedClubProfile.displayName === "Fixture club") {
    if (panel._clubFetchPending !== 0) { console.error("PROFILE_PENDING_FAILURE"); Qt.quit(); return }
    if (panel.selectedClubProfile.rosterAll.length !== 40 || panel.selectedClubProfile.squadSize !== 200 || !panel.selectedClubProfile.rosterTruncated) {console.error("ROSTER_LIMIT_FAILURE",panel.selectedClubProfile.rosterAll.length,panel.selectedClubProfile.squadSize);Qt.quit();return}
    panel.selectedClubProfile=Object.assign({},panel.selectedClubProfile,{form:"WLD".repeat(1000)})
    if(overview.recentFormResults.length!==5) {console.error("FORM_LIMIT_FAILURE",overview.recentFormResults.length);Qt.quit();return}
    panel.searchClubCardTab="squad"
    var rosterRows=find(squad,"squadRosterRows")
    var showMore=find(squad,"showMoreSquadPlayers")
    if(!rosterRows || rosterRows.count!==20 || !showMore || !showMore.visible || countNamed(squad,"squadHeadshot")!==20 || countNamed(squad,"squadFlag")!==20) {console.error("ROSTER_PAGE_FAILURE",rosterRows && rosterRows.count,countNamed(squad,"squadHeadshot"),countNamed(squad,"squadFlag"));Qt.quit();return}
    showMore.clicked()
    if(rosterRows.count!==40 || showMore.visible || countNamed(squad,"squadHeadshot")!==40 || countNamed(squad,"squadFlag")!==40) {console.error("ROSTER_MORE_FAILURE",rosterRows.count,countNamed(squad,"squadHeadshot"),countNamed(squad,"squadFlag"));Qt.quit();return}
    if (!panel.spoilerGuardActive) { console.error("SPOILER_GUARD_FAILURE"); Qt.quit(); return }
    panel.spoilerSessionRevealed = true
    if (panel.spoilerGuardActive || !panel.antiSpoiler) { console.error("SPOILER_SESSION_FAILURE"); Qt.quit(); return }
    panel.setSettingValue("reducedMotion",true)
    if (!panel.reducedMotion) { console.error("PREFERENCE_WRITE_FAILURE"); Qt.quit(); return }
    panel.restoreSettings(JSON.stringify({format:"futbar-settings",version:1,settings:{density:"compact",reducedMotion:false,enableNotifications:false}}))
    if (panel.reducedMotion || panel.density !== "compact") { console.error("PREFERENCE_RESTORE_FAILURE"); Qt.quit(); return }
    panel.savedFavorite={teamName:"Fixture club",teamId:"83",league:"esp.1",enableNotifications:false}
    panel.needsTeam=false
    panel.loadStandings(true)
    if (!panel.standingsRequest.running) {console.error("STANDINGS_START_FAILURE",panel.needsTeam,panel.league,JSON.stringify(panel.standingsRequest.command));Qt.quit();return}
    test.phase=3
   } else if(test.phase===3 && !panel.standingsLoading && panel.standings.length===1) {
    if(panel.standings[0].teamName!=="Fixture club") {console.error("STANDINGS_DATA_FAILURE");Qt.quit();return}
    panel._lastStandingsKey=panel.league+"|"+String(panel.standingsSeasonOffset)
    panel.loadStandings(true)
    if(panel.standings.length!==1) {console.error("STANDINGS_CACHE_FAILURE");Qt.quit();return}
    console.log("PROFILE_PASS"); Qt.quit()
   }
  }
 }
}
''')
            result=subprocess.run(['quickshell','--no-color','-p',str(work/'shell.qml')],env={**os.environ,'QT_QPA_PLATFORM':'wayland'},capture_output=True,text=True,timeout=15)
            output=result.stdout+result.stderr
            self.assertIn('PROFILE_PASS',output,output)
            for failure in ('ReferenceError','TypeError','FAILURE','Binding loop'):
                self.assertNotIn(failure,output,output)

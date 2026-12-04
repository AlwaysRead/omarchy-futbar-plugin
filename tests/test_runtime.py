"""Exercise the real Qt 6 component with deterministic, local image responses."""
import base64
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

from test_fetch_image import png

ROOT = Path(__file__).resolve().parents[1]


@unittest.skipUnless(shutil.which('quickshell'), 'Quickshell is not installed')
class RuntimeTests(unittest.TestCase):
    def test_hidden_image_defers_fetch_and_reuses_loaded_image(self):
        with tempfile.TemporaryDirectory(prefix='futbar-hidden-image-') as directory:
            work = Path(directory)
            for name in ('qml/components/FutRemoteImage.qml', 'qml/services/FutImageCache.js', 'qml/services/FutNetwork.js'):
                destination = work / name
                destination.parent.mkdir(parents=True, exist_ok=True)
                shutil.copy(ROOT / name, destination)
            (work / 'lib').mkdir()
            data = 'data:image/png;base64,' + base64.b64encode(png()).decode()
            (work / 'lib/fetch_image.py').write_text('import pathlib\np=pathlib.Path(__file__).with_name("calls")\np.write_text(p.read_text()+"1" if p.exists() else "1")\nprint(' + repr(data) + ')\n')
            (work / 'shell.qml').write_text('''
import QtQuick
import QtQuick.Window
import Quickshell
import "qml/components"
import "qml/services/FutImageCache.js" as Cache
ShellRoot {
 property int phase:0
 property int ticks:0
 Window {visible:true;width:64;height:64
  Item {id:container;visible:false
   FutRemoteImage {id:image;visible:status===Image.Ready;remoteSource:"https://a.espncdn.com/hidden.png"}
  }
 }
 Timer {interval:100;running:true;repeat:true;onTriggered:{
  ticks++;if(ticks>50){console.error("VISIBILITY_FAILURE timeout",phase);Qt.quit();return}
  if(phase===0 && ticks===4){
   if(Cache.active!==0 || Cache.lookup(image.cacheKey)!==undefined){console.error("VISIBILITY_FAILURE hidden fetch");Qt.quit();return}
   container.visible=true;phase=1;
  }else if(phase===1 && image.status===Image.Ready){container.visible=false;phase=2}
  else if(phase===2){if(image.status!==Image.Ready){console.error("VISIBILITY_FAILURE lost image");Qt.quit();return}container.visible=true;phase=3}
  else if(phase===3 && Cache.active===0){console.log("VISIBILITY_PASS");Qt.quit()}
 }}
}
''')
            result = subprocess.run(['quickshell', '--no-color', '-p', str(work / 'shell.qml')], env={**os.environ, 'QT_QPA_PLATFORM': 'offscreen'}, capture_output=True, text=True, timeout=10)
            output = result.stdout + result.stderr
            self.assertIn('VISIBILITY_PASS', output, output)
            self.assertEqual((work / 'lib/calls').read_text(), '1')
            for error in ('VISIBILITY_FAILURE', 'TypeError', 'ReferenceError', 'Binding loop'):
                self.assertNotIn(error, output, output)

    def test_image_queue_cancellation_and_cleanup(self):
        with tempfile.TemporaryDirectory(prefix='futbar-image-test-') as directory:
            work = Path(directory)
            for name in ('qml/components/FutRemoteImage.qml', 'qml/components/FutSearchResultImage.qml', 'qml/services/FutImageCache.js', 'qml/services/FutNetwork.js'):
                destination = work / name
                destination.parent.mkdir(parents=True, exist_ok=True)
                shutil.copy(ROOT / name, destination)
            (work / 'lib').mkdir()
            data = 'data:image/png;base64,' + base64.b64encode(png()).decode()
            (work / 'lib' / 'fetch_image.py').write_text(
                'import sys, time\nif "297362" in sys.argv[1]: assert sys.argv[1].startswith("https://a.espncdn.com/combiner/i?img=") and sys.argv[1].endswith("&w=128&h=128")\nif "failed" in sys.argv[1]: sys.exit(1)\ntime.sleep(1 if "slow" in sys.argv[1] else .05)\nprint(' + repr(data) + ')\n')
            (work / 'shell.qml').write_text('''
import QtQuick
import QtQuick.Window
import Quickshell
import "qml/components"
import "qml/services/FutImageCache.js" as Cache
ShellRoot {
  id: test
  property var images: []
  property var cancelled: null
  property var destroyed: null
  property var failed: null
  property var jersey: null
  property int peak: 0
  property int ticks: 0
  Window { visible: true; width:64; height:64
  Item { id: container }
  FutSearchResultImage {id:playerFallback;resultType:"player"}
  FutSearchResultImage {id:clubFallback;resultType:"team"}
  FutSearchResultImage {id:failedPhoto;imageUrl:"https://a.espncdn.com/failed"}
  FutSearchResultImage {id:loadedPhoto;imageUrl:"https://a.espncdn.com/search-photo"}
  }
  Component.onCompleted: {
    var component = Qt.createComponent("qml/components/FutRemoteImage.qml")
    if (component.status !== Component.Ready) { console.error(component.errorString()); Qt.quit(); return }
    jersey = component.createObject(container, {remoteSource: "https://stitcher.espn.com/sports/soccer/leagues/esp.1/events/401882913/athletes/297362/jersey.png?darkMode=false"})
    failed = component.createObject(container, {remoteSource: "https://a.espncdn.com/failed", width:32, height:32})
    cancelled = component.createObject(container, {remoteSource: "https://a.espncdn.com/slow-cancel"})
    destroyed = component.createObject(container, {remoteSource: "https://a.espncdn.com/slow-destroy"})
    for (var i = 0; i < 12; i++) images.push(component.createObject(container, {remoteSource: "https://a.espncdn.com/" + i}))
  }
  Timer { interval: 250; running: true; onTriggered: { container.visible=false; test.cancelled.remoteSource = "https://a.espncdn.com/replacement"; test.destroyed.destroy() } }
  Timer { interval: 450; running: true; onTriggered: container.visible=true }
  Timer {
    interval: 20; repeat: true; running: true
    onTriggered: {
      test.ticks++
      test.peak = Math.max(test.peak, Cache.active)
      if (Cache.active > 4) { console.error("CONCURRENCY_FAILED"); Qt.quit(); return }
      var ready = test.cancelled && test.cancelled.status === Image.Ready && test.jersey && test.jersey.status === Image.Ready
      for (var i = 0; i < test.images.length; i++) ready = ready && test.images[i].status === Image.Ready
      if (test.ticks > 40 && ready && Cache.active === 0) {
        if (Cache.lookup("https://a.espncdn.com/slow-cancel") !== undefined) { console.error("CANCELLED_RESULT_CACHED"); Qt.quit(); return }
        if (!test.failed.fallbackVisible || test.cancelled.fallbackVisible) {console.error("FALLBACK_FAILURE");Qt.quit();return}
        if (!playerFallback.fallbackVisible || !clubFallback.fallbackVisible || !failedPhoto.fallbackVisible || loadedPhoto.fallbackVisible) {console.error("SEARCH_IMAGE_FALLBACK_FAILURE");Qt.quit();return}
        console.log("RUNTIME_PASS", test.peak, test.images.length)
        Qt.quit()
      }
      if (test.ticks > 250) { console.error("RUNTIME_TIMEOUT", Cache.active); Qt.quit() }
    }
  }
}
''')
            result = subprocess.run(['quickshell', '--no-color', '-p', str(work / 'shell.qml')],
                                    env={**os.environ, 'QT_QPA_PLATFORM': 'offscreen'},
                                    capture_output=True, text=True, timeout=15)
            output = result.stdout + result.stderr
            self.assertIn('RUNTIME_PASS', output, output)
            self.assertNotIn('ReferenceError', output, output)
            self.assertNotIn('TypeError', output, output)


if __name__ == '__main__':
    unittest.main()

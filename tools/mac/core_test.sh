#!/bin/bash
# From the laptop: sends the C++ sources to the Mac and tests them there. The parts run at the same time: core_test.sh [part...]
cd "$(dirname "$0")/../.."; S="source/GMVoiceFX_gml/extensions/GMVoiceFX/source/src source/GMVoiceFX_gml/extensions/GMVoiceFX/source/third_party"
tar cf - tests $S source/GMVoiceFX_gml/datafiles | ssh macmini "mkdir -p ~/Github/GMVoiceFX && cd ~/Github/GMVoiceFX && rm -rf $S && tar xf - && SAN=$SAN OUT=/tmp/gmvfx_core\$SAN bash ~/tools/heavy.sh bash -c 'bash tests/run.sh math && cd /tmp/gmvfx_core$SAN && for p in ${*:-blocks delay pitch time clicks limiter others voices speech wavs abuse}; do (SPEECH=~/Github/GMVoiceFX/source/GMVoiceFX_gml/datafiles/voicefx/ ./core_test \$p > \$p.txt 2>&1; echo \"== \$p\"; cat \$p.txt) & done; wait'"

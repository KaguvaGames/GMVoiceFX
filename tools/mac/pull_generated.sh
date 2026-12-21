#!/bin/bash
# Copies what extgen generated on the Mac (and the Mac/iOS binaries) back into this repo.
# Run it after every extgen run, before the next sync_to_mac.sh / sync_to_windowspc.sh: those send this repo's
# GMVoiceFX.yy, which must be the one extgen patched.
set -e
cd "$(dirname "$0")/../../.."
E=GMVoiceFX/source/GMVoiceFX_gml/extensions/GMVoiceFX
ssh macmini "cd ~/Github && tar cf - GMVoiceFX/docs GMVoiceFX/source/GMVoiceFX_gml/scripts/GMVoiceFX_API GMVoiceFX/source/GMVoiceFX_gml/scripts/ExtensionCore_api \
  $E/GMVoiceFX.yy $E/injections $E/AndroidSource/Java $E/source/code_gen $E/source/cmake $E/source/CMakeLists.txt \
  $E/source/CMakePresets.json $E/source/extgen.schema.json \
  \$(ls -d $E/libGMVoiceFX.dylib $E/iOSSourceFromMac 2>/dev/null)" | tar xf -

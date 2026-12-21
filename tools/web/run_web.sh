#!/bin/bash
# Builds the GMVoiceFX demo for HTML5 (Igor), serves it and runs the autotest in headless Edge:
# plan_autotest.json. Laptop (Windows, Git Bash):  bash tools/web/run_web.sh [work folder]
# QUERY= PLAN=tools/web/plan_play.json bash tools/web/run_web.sh   plays the demo with real key presses and clicks
# BUILDONLY=1 and NOBUILD=1 do one half of it. ON=windowspc runs Edge on that machine (ssh; both ports go through the tunnel), with ON_FOLDER=a folder there.
# GPU=1 (with ON) draws with that machine's graphics card, for speed: GPU=1 QUERY='?autotest=1&speed=1' PLAN=tools/web/plan_speed.json
set -u
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
WORK="${1:-$LOCALAPPDATA/Temp/gmx_gmvoicefx_web}"
WIN_WORK="$(cygpath -w "$WORK")"
mkdir -p "$WORK"
if [ -z "${NOBUILD:-}" ]; then
echo "== build"
powershell -NoProfile -ExecutionPolicy Bypass -File "$(cygpath -w "$ROOT/../GameNetworkingSockets/tools/html5_check/build_html5.ps1")" \
    -Project "$(cygpath -w "$ROOT/source/GMVoiceFX_gml/GMVoiceFX.yyp")" -Out "$WIN_WORK"
[ -f "$WORK/out/game.zip" ] || { echo "BUILD FAILED"; grep -iE "error" "$WORK/build.log" | head -20; exit 1; }
[ -n "${BUILDONLY:-}" ] && { rm -rf "$WORK/site"; mkdir -p "$WORK/site"; cd "$WORK/site" && unzip -q ../out/game.zip; exit; }
rm -rf "$WORK/site"; mkdir -p "$WORK/site"; (cd "$WORK/site" && unzip -q ../out/game.zip)
fi
PORT=$((20000 + RANDOM % 20000))
python "$ROOT/../GameNetworkingSockets/tools/html5_check/serve.py" "$WORK/site" $PORT > "$WORK/serve.log" 2>&1 &
SERVER=$!
sleep 1
RUN="$WORK/run_$(date +%H%M%S)"; mkdir -p "$RUN"
echo "== run (port $PORT, output $RUN)"
if [ -n "${ON:-}" ]; then
    export EDGE_PORT=$((PORT + 20000))
    F="${ON_FOLDER:?a folder on that machine}\\edge_$PORT"
    if [ -n "${GPU:-}" ]; then
        scp -q "$ROOT/tools/web/edge_task.ps1" "$ON:${ON_FOLDER//\\//}/" 2>/dev/null
        REMOTE="powershell -NoProfile -ExecutionPolicy Bypass -File $ON_FOLDER\\edge_task.ps1 -Port $EDGE_PORT -Folder $F"
    else
        REMOTE="\"C:\\Program Files (x86)\\Microsoft\\Edge\\Application\\msedge.exe\" --headless=new --remote-debugging-port=$EDGE_PORT --user-data-dir=$F --no-first-run --use-angle=swiftshader --enable-unsafe-swiftshader --mute-audio --window-size=1280,720 about:blank & ping -n 1000 127.0.0.1 >nul"
    fi
    ssh -o BatchMode=yes -L $EDGE_PORT:127.0.0.1:$EDGE_PORT -R $PORT:127.0.0.1:$PORT "$ON" "$REMOTE" > "$RUN/edge.log" 2>&1 </dev/null &
    TUNNEL=$!
fi
node "$ROOT/tools/web/vf_cdp.mjs" "http://127.0.0.1:$PORT/index.html${QUERY-?autotest=1}" "$RUN" "${PLAN:-$ROOT/tools/web/plan_autotest.json}"
[ -n "${GPU:-}" ] && { ssh -o BatchMode=yes "$ON" "echo x> $F.stop" 2>/dev/null; sleep 4; }
kill $SERVER ${TUNNEL:-} 2>/dev/null
grep -E "GVF: |\[exception\]|\[timeout\]|\[eval\]|Unhandled|\[cdp-error\]" "$RUN/console.txt"

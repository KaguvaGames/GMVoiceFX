"""Puts back into GMVoiceFX.yy what extgen's output lacks: the HTML5 file (run by tools/mac/extgen.sh; twice does no harm)."""
import pathlib
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parents[1]
subprocess.check_call([sys.executable, str(ROOT / 'tools/web/make_web.py'), '--yy'])

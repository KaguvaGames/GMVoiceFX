"""Writes the demo's .yy files and GMVoiceFX.yyp by hand (never gm-cli resourcetool): python tools/gen_demo_yy.py"""
import os, sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
G = os.path.join(ROOT, 'source', 'GMVoiceFX_gml')
sys.path.insert(0, os.path.join(ROOT, 'tools'))
from demo_templates import *

# event file -> (number, type)
EV = {"Create_0": (0, 0), "Step_0": (0, 3), "Draw_0": (0, 8), "Draw_64": (64, 8), "Draw_75": (75, 8), "CleanUp_0": (0, 12)}
d = os.path.join(G, 'objects', 'obj_vf_app')
write(os.path.join(d, 'obj_vf_app.yy'), object_yy('obj_vf_app', [EV[f[:-4]] for f in sorted(os.listdir(d)) if f.endswith('.gml')], None))
SCRIPTS = ["scr_vf_demo", "scr_vf_pages", "scr_vf_cast", "scr_vf_tests"]
for s in SCRIPTS:
    write(os.path.join(G, 'scripts', s, s + '.yy'), script_yy(s))
write(os.path.join(G, 'rooms', 'rm_vf_demo', 'rm_vf_demo.yy'), room_yy('rm_vf_demo', ['obj_vf_app']))

res = [("ExtensionCore", "extensions/ExtensionCore/ExtensionCore.yy"), ("GMVoiceFX", "extensions/GMVoiceFX/GMVoiceFX.yy")]
res += [(s, f"scripts/{s}/{s}.yy") for s in ["ExtensionCore_api", "ExtensionCore_exports", "GMVoiceFX_API", "GMVoiceFX_Tools"] + SCRIPTS]
res += [("obj_vf_app", "objects/obj_vf_app/obj_vf_app.yy"), ("rm_vf_demo", "rooms/rm_vf_demo/rm_vf_demo.yy")]
res += [(f, f"fonts/{f}/{f}.yy") for f in ["fnt_vf", "fnt_vf_mono"]]  # tools/make_fonts.py
res += [("shd_vf_cast", "shaders/shd_vf_cast/shd_vf_cast.yy")]
files = [(f, n) for f in ["voicefx"] for n in sorted(os.listdir(os.path.join(G, 'datafiles', f)))]
write(os.path.join(G, 'GMVoiceFX.yyp'), project_yy('GMVoiceFX', res, ['rm_vf_demo'], files))
print('ok', len(res), 'resources')

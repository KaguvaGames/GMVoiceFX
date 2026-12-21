"""Makes a project that tries the scripts in examples/ with GMMicrophone's codec, in a folder of its own. No microphone is opened and
nothing is sent: a stand-in gives the demo's computer voice as the microphone's sound, and takes the packets.

    python tests/examples/make_project.py <new folder> [folder that has the GMMicrophone repository]

Windows: tools/windows/vf_task.ps1 -Root <new folder> runs it. The log ends with RESULT=PASS or FAIL.
"""
import os, re, shutil, sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..'))
sys.path.insert(0, os.path.join(ROOT, 'tools'))
from demo_templates import *

out = os.path.abspath(sys.argv[1])
repos = os.path.abspath(sys.argv[2] if len(sys.argv) > 2 else os.path.join(ROOT, '..'))
if os.path.exists(out):
    sys.exit('give a folder that does not exist yet')
out = os.path.join(out, 'source', 'GMVoiceFX_gml')
no = shutil.ignore_patterns('out', 'third_party', 'src', 'code_gen', 'obj_vf_app', 'rm_vf_demo', 'scr_vf_*')
shutil.copytree(os.path.join(ROOT, 'source', 'GMVoiceFX_gml'), out, ignore=no)
mic = os.path.join(repos, 'GMMicrophone', 'source', 'GMMicrophone_gml')
shutil.copytree(os.path.join(mic, 'extensions', 'GMMicrophone'), os.path.join(out, 'extensions', 'GMMicrophone'), ignore=no)
shutil.copytree(os.path.join(mic, 'scripts', 'GMMicrophone_API'), os.path.join(out, 'scripts', 'GMMicrophone_API'))
res = [(e, f'extensions/{e}/{e}.yy') for e in ('ExtensionCore', 'GMVoiceFX', 'GMMicrophone')]
scripts = ['ExtensionCore_api', 'ExtensionCore_exports', 'GMVoiceFX_API', 'GMVoiceFX_Tools', 'GMMicrophone_API']
for yy in ('extensions/GMMicrophone/GMMicrophone.yy', 'scripts/GMMicrophone_API/GMMicrophone_API.yy'):
    p = os.path.join(out, yy)
    write(p, re.sub(r'"path":\s*"folders/[^"]*"', '"path":"folders/Demo.yy"', open(p, encoding='utf-8').read()))
for s, source in (('microphone_voice', 'examples'), ('unifiednet_voice', 'examples'), ('stand_in', 'tests/examples')):
    text = open(os.path.join(ROOT, source, s + '.gml'), encoding='utf-8').read()
    if s != 'stand_in':  # the calls that need a microphone go to the stand-in
        text, n = re.subn(r'\bmic_(start|stop|voice|pcm_next)\(', r'fake_mic_\1(', text)
        assert n >= 2
    write(os.path.join(out, 'scripts', s, s + '.yy'), script_yy(s))
    write(os.path.join(out, 'scripts', s, s + '.gml'), text)
    scripts.append(s)
res += [(s, f'scripts/{s}/{s}.yy') for s in scripts] + [(f, f'fonts/{f}/{f}.yy') for f in ('fnt_vf', 'fnt_vf_mono')]
write(os.path.join(out, 'objects', 'obj_examples', 'obj_examples.yy'), object_yy('obj_examples', [(0, 0)], None))
shutil.copy(os.path.join(ROOT, 'tests', 'examples', 'Create_0.gml'), os.path.join(out, 'objects', 'obj_examples', 'Create_0.gml'))
write(os.path.join(out, 'rooms', 'rm_examples', 'rm_examples.yy'), room_yy('rm_examples', ['obj_examples']))
res += [('obj_examples', 'objects/obj_examples/obj_examples.yy'), ('rm_examples', 'rooms/rm_examples/rm_examples.yy')]
files = [('voicefx', n) for n in sorted(os.listdir(os.path.join(out, 'datafiles', 'voicefx')))]
write(os.path.join(out, 'GMVoiceFX.yyp'), project_yy('GMVoiceFX', res, ['rm_examples'], files))
print(len(res), 'resources in', out)

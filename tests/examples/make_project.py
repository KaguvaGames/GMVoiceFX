"""Makes a project that tries the scripts in examples/ with GMMicrophone's codec, in a folder of its own. No microphone is opened and
nothing is sent: a stand-in gives the demo's computer voice as the microphone's sound, and takes the packets.

    python tests/examples/make_project.py <new folder> [folder that has the GMMicrophone repository]
    python tests/examples/make_project.py --phone <new folder> [...]

--phone makes the demo with the real microphone in front of it, for a real phone (phone.gml): the examples use GMMicrophone as
they are, and only numbers about the sound are logged. A copy of tools/ goes with it, so tools/windows/vf_apk.ps1 and the iOS
scripts build it as they build the demo.

Windows: tools/windows/vf_task.ps1 -Root <new folder> runs it. The log ends with RESULT=PASS or FAIL.
"""
import os, re, shutil, sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..'))
sys.path.insert(0, os.path.join(ROOT, 'tools'))
from demo_templates import *

phone = '--phone' in sys.argv
args = [a for a in sys.argv[1:] if a != '--phone']
out = os.path.abspath(args[0])
repos = os.path.abspath(args[1] if len(args) > 1 else os.path.join(ROOT, '..'))
if os.path.exists(out):
    sys.exit('give a folder that does not exist yet')


def make_phone():
    top = out
    g = os.path.join(top, 'source', 'GMVoiceFX_gml')
    shutil.copytree(os.path.join(ROOT, 'source', 'GMVoiceFX_gml'), g, ignore=shutil.ignore_patterns('out'))
    shutil.copytree(os.path.join(ROOT, 'tools'), os.path.join(top, 'tools'), ignore=shutil.ignore_patterns('__pycache__'))
    mic = os.path.join(repos, 'GMMicrophone', 'source', 'GMMicrophone_gml')
    shutil.copytree(os.path.join(mic, 'extensions', 'GMMicrophone'), os.path.join(g, 'extensions', 'GMMicrophone'), ignore=shutil.ignore_patterns('source', 'out'))
    shutil.copytree(os.path.join(mic, 'scripts', 'GMMicrophone_API'), os.path.join(g, 'scripts', 'GMMicrophone_API'))
    new = [('GMMicrophone', 'extensions/GMMicrophone/GMMicrophone.yy'), ('GMMicrophone_API', 'scripts/GMMicrophone_API/GMMicrophone_API.yy')]
    for _, yy in new:
        p = os.path.join(g, yy)
        write(p, re.sub(r'"path":\s*"folders/[^"]*"', '"path":"folders/Demo.yy"', open(p, encoding='utf-8').read()))
    for s, source in (('microphone_voice', 'examples'), ('unifiednet_voice', 'examples'), ('stand_in', 'tests/examples')):
        write(os.path.join(g, 'scripts', s, s + '.yy'), script_yy(s))
        shutil.copy(os.path.join(ROOT, source, s + '.gml'), os.path.join(g, 'scripts', s, s + '.gml'))
        new.append((s, f'scripts/{s}/{s}.yy'))
    o = os.path.join(g, 'objects', 'obj_vf_phone')
    write(os.path.join(o, 'obj_vf_phone.yy'), object_yy('obj_vf_phone', [(0, 0), (0, 3)], None))
    shutil.copy(os.path.join(ROOT, 'tests', 'examples', 'phone.gml'), os.path.join(o, 'Create_0.gml'))
    shutil.copy(os.path.join(ROOT, 'tests', 'examples', 'phone_step.gml'), os.path.join(o, 'Step_0.gml'))
    write(os.path.join(g, 'rooms', 'rm_vf_phone', 'rm_vf_phone.yy'), room_yy('rm_vf_phone', ['obj_vf_phone']))
    new += [('obj_vf_phone', 'objects/obj_vf_phone/obj_vf_phone.yy'), ('rm_vf_phone', 'rooms/rm_vf_phone/rm_vf_phone.yy')]
    p = os.path.join(g, 'GMVoiceFX.yyp')
    text = open(p, encoding='utf-8').read()
    lines = ''.join('    {"id":{"name":"%s","path":"%s",},},\n' % r for r in new)
    text = re.sub(r'"resources":\[\r?\n', lambda m: m[0] + lines, text, count=1)
    text = re.sub(r'"RoomOrderNodes":\[\r?\n', lambda m: m[0] + '    {"roomId":{"name":"rm_vf_phone","path":"rooms/rm_vf_phone/rm_vf_phone.yy",},},\n', text, count=1)
    assert text.count('rm_vf_phone') == 6, 'the project file has another form'
    write(p, text)
    # the self-test's log starts with what the microphone gave
    p = os.path.join(g, 'objects', 'obj_vf_app', 'Step_0.gml')
    text = open(p, encoding='utf-8').read()
    a = 'var _text = $"{voicefx_get_version()}, on os {os_type}, browser {os_browser}\\n";'
    assert a in text
    write(p, text.replace(a, a + '\nif (variable_global_exists("vf_phone_text")) _text += global.vf_phone_text;'))
    p = os.path.join(g, 'scripts', 'scr_vf_demo', 'scr_vf_demo.gml')
    write(p, open(p, encoding='utf-8').read().replace('#macro DEMO_AUTOTEST false', '#macro DEMO_AUTOTEST true'))
    print(len(new), 'resources added in', g)
if phone:
    make_phone()
    sys.exit()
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

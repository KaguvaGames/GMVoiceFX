"""Makes extensions/GMVoiceFX/GMVoiceFX.js: the WebAssembly module (deflated, base64), tools/web/bridge.js and one function per export.

    python tools/web/make_web.py <GMVoiceFX.wasm>   writes GMVoiceFX.js (tools/web/build_wasm.sh calls it)
    python tools/web/make_web.py --yy              puts GMVoiceFX.js back into GMVoiceFX.yy (extgen's output has no HTML5)
"""
import base64, gzip, pathlib, re, sys, zlib

ROOT = pathlib.Path(__file__).resolve().parents[2]
EXT = ROOT / 'source/GMVoiceFX_gml/extensions/GMVoiceFX'


def exports():
    text = (EXT / 'source/code_gen/native/GMVoiceFXInternal_exports.h').read_text(encoding='utf-8')
    for ret, name, params in re.findall(r'^GMEXPORT (double|char\*) (__EXT_NATIVE__\w+)\((.*?)\);', text, re.M):
        params = [p.strip().rsplit(' ', 1) for p in params.split(',') if p.strip()]
        yield ret, name, [(t, n) for t, n in params]


def function(ret, name, params):
    if name.endswith('_queue_buffer'):
        return f'function {name}(b, n) {{ return GMVoiceFX_wasm.queue(b, n); }}'
    if name.endswith('_invocation_handler'):
        return f'function {name}(b, n) {{ return GMVoiceFX_wasm.events(b, n); }}'
    names = [n for _, n in params]
    none = "''" if ret == 'char*' else '0'
    if names[:1] == ['__arg_buffer']:
        sig = 'b, n, r, m' if '__ret_buffer' in names else 'b, n'
        call = f'GMVoiceFX_wasm.packed(e.{name}, {sig})'
        if ret == 'char*':
            call = f'GMVoiceFX_wasm.string({call})'
        return f'function {name}({sig}) {{ var e = GMVoiceFX_wasm.exports(); return e === null ? {none} : {call}; }}'
    has_ret = '__ret_buffer' in names
    js, call = [], []
    for i, (t, n) in enumerate(params):
        v = chr(97 + i)
        js.append(v)
        call.append('GMVoiceFX_wasm.ret()' if n == '__ret_buffer' else f'GMVoiceFX_wasm.text({v}, {i})' if t == 'char*' else v if n.startswith('__ret') else f'GMVoiceFX_wasm.num({v})')
    expr = f'GMVoiceFX_wasm.exports().{name}({", ".join(call)})'
    if ret == 'char*':
        expr = f'GMVoiceFX_wasm.string({expr})'
    if has_ret:
        body = f'var v = {expr}; GMVoiceFX_wasm.result({js[-2]}, {js[-1]}); return v;'
    else:
        body = f'return {expr};'
    return f'function {name}({", ".join(js)}) {{ if (!GMVoiceFX_wasm.ready()) return {none}; {body} }}'


def imports(data):
    """The names that the module wants from outside"""
    def number(at):
        value = shift = 0
        while True:
            b = data[at]
            value |= (b & 127) << shift
            at, shift = at + 1, shift + 7
            if b < 128:
                return value, at

    def name(at):
        n, at = number(at)
        return data[at:at + n].decode(), at + n
    at = 8
    while at < len(data):
        kind, at = data[at], at + 1
        size, at = number(at)
        if kind == 2:
            count, i = number(at)
            for _ in range(count):
                module, i = name(i)
                field, i = name(i)
                assert data[i] == 0, 'only functions are expected'
                _, i = number(i + 1)
                yield module, field
            return
        at += size


def make(wasm):
    data = pathlib.Path(wasm).read_bytes()
    out = (ROOT / 'tools/web/bridge.js').read_text(encoding='utf-8')
    missing = [f for m, f in imports(data) if m == 'env' and not re.search(r'\b' + re.escape(f) + r'\b', out)]
    if missing:
        sys.exit('the module wants functions that are nowhere: ' + ', '.join(missing))
    out += '\n'.join(function(*e) for e in exports())
    packer = zlib.compressobj(9, zlib.DEFLATED, -15)
    packed = packer.compress(data) + packer.flush()
    out += "\n\nGMVoiceFX_wasm.load('" + base64.b64encode(packed).decode() + f"', {len(data)});\n"
    (EXT / 'GMVoiceFX.js').write_text(out, encoding='utf-8', newline='\n')
    print(f'GMVoiceFX.js: {len(out) / 1024:.0f} KB, {len(gzip.compress(out.encode(), 9)) / 1024:.0f} KB gzipped '
          f'(wasm alone {len(data) / 1024:.0f} KB, {len(gzip.compress(data, 9)) / 1024:.0f} KB gzipped)')


def yy():
    path = EXT / 'GMVoiceFX.yy'
    text = path.read_text(encoding='utf-8')
    if '"GMVoiceFX.js"' in text:
        return
    entry = '''
        {
          "$GMProxyFile": "",
          "%Name": "GMVoiceFX.js",
          "name": "GMVoiceFX.js",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 5
        },'''
    assert '"ProxyFiles": [' in text
    path.write_text(text.replace('"ProxyFiles": [', '"ProxyFiles": [' + entry, 1), encoding='utf-8', newline='\n')
    print('GMVoiceFX.js added to GMVoiceFX.yy')


if __name__ == '__main__':
    yy() if sys.argv[1:] == ['--yy'] else make(sys.argv[1])

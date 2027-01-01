/* GMVoiceFX for HTML5: the C++ of the native platforms compiled to WebAssembly, plus this glue.
 * Made by tools/web/make_web.py: edit tools/web/bridge.js or the C++ sources, not GMVoiceFX.js.
 *
 * GameMaker's functions pass numbers, strings, and ArrayBuffers (buffer_get_address). Numbers go straight in. Arguments
 * packed by extgen are copied into WebAssembly's memory, results out of it. For the game's own buffers the C++ says which
 * bytes it reads and writes (gmvf_reading, gmvf_written).
 *
 * Contains Signalsmith Stretch 1.4.0 and Linear 0.6.6, Copyright (c) 2022-2025 Geraint Luff / Signalsmith Audio Ltd., MIT License,
 * and RNNoise 0.1.1, Copyright (c) 2017 Mozilla, 2007-2017 Jean-Marc Valin, 2005-2017 Xiph.Org Foundation, 2003-2004 Mark Borgerding,
 * BSD 3-Clause License. The full texts are in the extension's LICENSE-THIRD-PARTY.txt.
 */
var GMVoiceFX_wasm = (function () {
    'use strict';
    var RET = 1024; // bytes copied back for a returned struct: more than the largest one
    var E = null, u8 = null, dv = null, error = '';
    var events = 0, eventsSize = 0;
    var args = 0, argsSize = 0, ret = 0, texts = [];
    var pool = [], queued = 0; // [address, capacity, ArrayBuffer, size] for each buffer of the coming call
    var enc = new TextEncoder(), dec = new TextDecoder('utf-8');

    function mem() {
        if (u8 === null || u8.buffer !== E.memory.buffer) { u8 = new Uint8Array(E.memory.buffer); dv = new DataView(E.memory.buffer); }
        return u8;
    }
    function find(p) {
        for (var i = 0; i < queued; i++) { var r = pool[i]; if (p >= r[0] && p <= r[0] + r[3]) return r; }
        return null;
    }
    function string(p) {
        var m = mem(), e = p;
        while (m[e] !== 0) e++;
        return e === p ? '' : dec.decode(m.subarray(p, e));
    }
    // GameMaker 2024.14 turns the samples of audio_create_buffer_sound into v / 32768 - 1, also when they have a sign: the sound is moved
    // down by one and cut off. We look at the AudioBuffer it makes, and only when its first sample is wrong in this way, 1 is added.
    var RealAudioBuffer = null, made = null;
    function sound(begin, first) {
        if (typeof AudioBuffer === 'undefined') return -1;
        if (begin) {
            if (RealAudioBuffer) return -1;
            RealAudioBuffer = window.AudioBuffer;
            made = null;
            window.AudioBuffer = function (options) { return made = new RealAudioBuffer(options); };
            window.AudioBuffer.prototype = RealAudioBuffer.prototype;
            return 0;
        }
        if (!RealAudioBuffer) return -1;
        window.AudioBuffer = RealAudioBuffer;
        RealAudioBuffer = null;
        var b = made;
        made = null;
        if (!b || !b.length) return -1;
        if (Math.abs(b.getChannelData(0)[0] - (first - 1)) > 1e-5) return 0;
        for (var c = 0; c < b.numberOfChannels; c++) { var d = b.getChannelData(c); for (var i = 0; i < d.length; i++) d[i] += 1; }
        return Math.abs(b.getChannelData(0)[0] - first) < 1e-5 ? 1 : -1;
    }
    // What the module needs from JavaScript
    function runtime(memory, hooks) {
        var dec = new TextDecoder('utf-8');
        function clock() { return typeof performance !== 'undefined' ? performance.now() : Date.now(); }
        var known = {
            emscripten_get_now: clock,
            clock_time_get: function (id, precision, out) { new DataView(memory()).setBigUint64(out, BigInt(Math.round(clock() * 1e6)), true); return 0; },
            fd_write: function (fd, iov, n, out) {
                var m = memory(), dv = new DataView(m), s = '', total = 0;
                for (var i = 0; i < n; i++) { var p = dv.getUint32(iov + i * 8, true), l = dv.getUint32(iov + i * 8 + 4, true); s += dec.decode(new Uint8Array(m, p, l)); total += l; }
                dv.setUint32(out, total, true); if (s.trim() !== '') console.log('GMVoiceFX: ' + s); return 0;
            },
            proc_exit: function (c) { throw new Error('GMVoiceFX: the WebAssembly module stopped with code ' + c); }
        };
        for (var k in hooks) known[k] = hooks[k];
        // Everything else the C library names (files, environment...) is never used: 52 is "not supported"
        return function (module) {
            var o = {};
            WebAssembly.Module.imports(module).forEach(function (i) {
                if (!o[i.module]) o[i.module] = {};
                if (i.kind === 'function') o[i.module][i.name] = known[i.name] || function () { return 52; };
            });
            return o;
        };
    }
    var imports = runtime(function () { return E.memory.buffer; }, {
        gmvf_reading: function (p, n) { var r = find(p); if (r) mem().set(new Uint8Array(r[2], p - r[0], n), p); },
        gmvf_written: function (p, n) { var r = find(p); if (r) new Uint8Array(r[2], p - r[0], n).set(mem().subarray(p, p + n)); },
        gmvf_sound: sound,
        emscripten_notify_memory_growth: function () { u8 = null; }
    });
    function start(instance) {
        E = instance.exports;
        if (E._initialize) E._initialize();
        ret = E.malloc(8192);
    }
    function bytes(b64) {
        var s = atob(b64), b = new Uint8Array(s.length);
        for (var i = 0; i < s.length; i++) b[i] = s.charCodeAt(i);
        return b;
    }
    // Raw deflate (RFC 1951). The browser's own DecompressionStream can't be waited for, and the game starts right away
    function inflate(src, size) {
        var out = new Uint8Array(size), o = 0, i = 0, hold = 0, have = 0;
        function bits(n) {
            while (have < n) { hold |= src[i++] << have; have += 8; }
            var v = hold & ((1 << n) - 1);
            hold >>>= n; have -= n;
            return v;
        }
        function tree(lengths) {
            var count = new Uint16Array(16), next = new Uint16Array(16), symbols = new Uint16Array(lengths.length), k;
            for (k = 0; k < lengths.length; k++) count[lengths[k]]++;
            count[0] = 0;
            for (k = 1; k < 16; k++) next[k] = next[k - 1] + count[k - 1];
            for (k = 0; k < lengths.length; k++) if (lengths[k]) symbols[next[lengths[k]]++] = k;
            return { count: count, symbols: symbols };
        }
        function symbol(t) {
            var code = 0, first = 0, index = 0;
            for (var n = 1; n < 16; n++) {
                if (have === 0) { hold = src[i++]; have = 8; }
                code |= hold & 1; hold >>>= 1; have--;
                var c = t.count[n];
                if (code - c < first) return t.symbols[index + code - first];
                index += c; first = (first + c) << 1; code <<= 1;
            }
            throw new Error('damaged data');
        }
        var lenBase = [3, 4, 5, 6, 7, 8, 9, 10, 11, 13, 15, 17, 19, 23, 27, 31, 35, 43, 51, 59, 67, 83, 99, 115, 131, 163, 195, 227, 258];
        var lenBits = [0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4, 4, 5, 5, 5, 5, 0];
        var order = [16, 17, 18, 0, 8, 7, 9, 6, 10, 5, 11, 4, 12, 3, 13, 2, 14, 1, 15];
        var last, type, lit, dist, k;
        do {
            last = bits(1); type = bits(2);
            if (type === 0) {
                hold = have = 0;
                var n = src[i] | src[i + 1] << 8; i += 4;
                out.set(src.subarray(i, i + n), o); o += n; i += n;
                continue;
            }
            if (type === 1) {
                var f = new Uint8Array(288);
                f.fill(8, 0, 144); f.fill(9, 144, 256); f.fill(7, 256, 280); f.fill(8, 280, 288);
                lit = tree(f); dist = tree(new Uint8Array(30).fill(5));
            } else {
                var nl = bits(5) + 257, nd = bits(5) + 1, nc = bits(4) + 4, cl = new Uint8Array(19), all = new Uint8Array(nl + nd);
                for (k = 0; k < nc; k++) cl[order[k]] = bits(3);
                var ct = tree(cl);
                for (k = 0; k < nl + nd;) {
                    var s = symbol(ct);
                    if (s < 16) all[k++] = s;
                    else { var v = s === 16 ? all[k - 1] : 0, r = s === 16 ? 3 + bits(2) : s === 17 ? 3 + bits(3) : 11 + bits(7); while (r--) all[k++] = v; }
                }
                lit = tree(all.subarray(0, nl)); dist = tree(all.subarray(nl));
            }
            for (;;) {
                var y = symbol(lit);
                if (y < 256) { out[o++] = y; continue; }
                if (y === 256) break;
                var len = lenBase[y - 257] + bits(lenBits[y - 257]), d = symbol(dist);
                var eb = d < 4 ? 0 : (d >> 1) - 1, back = d < 4 ? d + 1 : ((2 + (d & 1)) << eb) + 1 + bits(eb);
                while (len--) { out[o] = out[o - back]; o++; }
            }
        } while (!last);
        if (o !== size) throw new Error('damaged data');
        return out;
    }
    function failed(e) { error = String(e); console.error('GMVoiceFX: WebAssembly did not start (' + error + '). It needs a browser of 2023 or later.'); }
    function load(b64, size) {
        if (typeof WebAssembly === 'undefined') { failed('no WebAssembly'); return; }
        var code;
        try { code = inflate(bytes(b64), size); } catch (e) { failed(e); return; }
        try {
            var m = new WebAssembly.Module(code);
            start(new WebAssembly.Instance(m, imports(m)));
        } catch (e) {
            // Some browsers refuse to compile on the main thread: voicefx_is_ready() turns true a moment later
            WebAssembly.compile(code).then(function (m) { return WebAssembly.instantiate(m, imports(m)).then(start); }).catch(failed);
        }
    }

    return {
        load: load,
        // GameMaker's numbers; an instance id or another reference is an object here: { type, value }
        num: function (v) { return typeof v === 'number' ? v : v !== null && typeof v === 'object' && typeof v.value === 'number' ? v.value : Number(v); },
        ready: function () { return E !== null; },
        exports: function () { return E; },
        queue: function (ab, size) {
            if (E === null) return 0;
            size = Math.min(size, ab.byteLength);
            // the same buffer twice in one call (source and destination): the same copy, so that overlapping parts are noticed
            for (var i = 0; i < queued; i++) if (pool[i][2] === ab && pool[i][3] === size) { E.__EXT_NATIVE__GMVoiceFX_queue_buffer(pool[i][0], size); return 1; }
            var r = pool[queued];
            if (!r) r = pool[queued] = [0, 0, null, 0];
            if (r[1] < size || r[0] === 0) {
                if (r[0]) E.free(r[0]);
                r[1] = Math.max(size + (size >> 1), 4096);
                r[0] = E.malloc(r[1]);
            }
            r[2] = ab; r[3] = size;
            queued++;
            E.__EXT_NATIVE__GMVoiceFX_queue_buffer(r[0], size);
            return 1;
        },
        // f(args, length[, result, length]): a packed call
        packed: function (f, ab, n, rab, rn) {
            if (argsSize < n || args === 0) { if (args) E.free(args); argsSize = Math.max(n * 2, 4096); args = E.malloc(argsSize); }
            mem().set(new Uint8Array(ab, 0, n), args);
            try {
                var v = rab ? f(args, n, ret, rn) : f(args, n);
                if (rab) this.result(rab, rn);
                return v;
            } finally {
                while (queued > 0) pool[--queued][2] = null;
            }
        },
        // the callbacks that wait: n bytes, or less than 0 when they need a larger buffer
        events: function (ab, size) {
            if (E === null) return 0;
            if (size > eventsSize) { if (events) E.free(events); eventsSize = size; events = E.malloc(size); }
            E.gmvf_slice(); // some milliseconds of work in the background: a browser gives WebAssembly no threads without special headers
            var n = E.__EXT_NATIVE__GMVoiceFX_invocation_handler(events, size);
            if (n > 0) new Uint8Array(ab, 0, n).set(mem().subarray(events, events + n));
            return n;
        },
        ret: function () { return ret; },
        result: function (ab, n) { n = Math.min(n, RET, ab.byteLength); new Uint8Array(ab, 0, n).set(mem().subarray(ret, ret + n)); },
        string: string,
        // k: which argument it is. Each has memory of its own, so one call can take several texts
        text: function (s, k) {
            var b = enc.encode(s === undefined || s === null ? '' : String(s)), x = texts[k] || (texts[k] = { p: 0, size: 0 });
            if (x.size <= b.length) { if (x.p) E.free(x.p); x.size = b.length * 2 + 64; x.p = E.malloc(x.size); }
            var m = mem(); m.set(b, x.p); m[x.p + b.length] = 0;
            return x.p;
        }
    };
})();

// Two faults of GameMaker's HTML5 runner (seen in 2024.14, and in the source of 2026.1) put right, for every sound of audio_create_buffer_sound:
// 1. The sound made after an audio_free_buffer_sound is silent. It gets the number of a playing sound (300000 and more) in place of its own
//    (100000 and more), and its samples are stored under that number, where nobody looks. It can't be freed either: after 128 such there are no
//    more sounds. Here the samples go to the first place without any, and the sound gets that place's number.
// 2. 16-bit samples are read as v / 32768 - 1: the sound is moved down by 1 and its lower half is cut off. Here 1 is added.
// A runner without these faults is left alone.
(function () {
    var mark = '__gm_buffer_sounds_fixed', text = 'audio_create_buffer_sound - ' + 'unhandled _bufferFormat'; // in two parts: this script must not find itself
    if (window[mark]) return; // another extension did it
    window[mark] = true;
    function find(fits) { // the runner's names are different in every game
        var names = Object.getOwnPropertyNames(window);
        for (var i = 0; i < names.length; i++) {
            var p = Object.getOwnPropertyDescriptor(window, names[i]);
            if (p && p.writable && p.value && fits(p.value)) return names[i];
        }
        return null;
    }
    function lost(what) {
        console.warn('Buffer sounds: ' + what + ' was not found in GameMaker\'s script (is it wrapped or changed by another tool?). '
            + 'Sounds made after audio_free_buffer_sound can be silent, and 16-bit ones distorted.');
    }
    var name = find(function (v) { return typeof v === 'function' && v.length === 6 && Function.prototype.toString.call(v).indexOf(text) >= 0; });
    if (name === null) { lost('audio_create_buffer_sound'); return; }
    var create = window[name], sounds = null, moved = 0; // moved: 1 = this runner has fault 2, -1 = it has not, 0 = not known yet
    function up(b) {
        var c, i, d, low = 0, high = -2;
        if (moved === 0) {
            for (c = 0; c < b.numberOfChannels; c++) for (d = b.getChannelData(c), i = 0; i < d.length; i++) { if (d[i] < low) low = d[i]; if (d[i] > high) high = d[i]; }
            if (high >= 0) moved = -1; else if (low < -1) moved = 1; // from -1 to below 0 can be both: more likely silence moved down
        }
        if (moved >= 0) for (c = 0; c < b.numberOfChannels; c++) for (d = b.getChannelData(c), i = 0; i < d.length; i++) d[i] += 1;
    }
    window[name] = function (buffer, format) {
        var Real = window.AudioBuffer, made = null, id;
        window.AudioBuffer = function (options) { return made = new Real(options); };
        window.AudioBuffer.prototype = Real.prototype;
        try { id = create.apply(this, arguments); } finally { window.AudioBuffer = Real; }
        if (made === null) return id;
        if (id >= 300000) {
            var at = id - 100000, i = 0, list = sounds === null ? find(function (v) { return Array.isArray(v) && v[at] && v[at].buffer === made; }) : '';
            if (list === null) { window[name] = create; lost('the list of sounds'); return id; }
            if (list !== '') sounds = window[list];
            while (i < at && sounds[i]) i++;
            if (i < at) { sounds[i] = sounds[at]; delete sounds[at]; }
            id = 100000 + i;
        }
        if (Number(format) === 4) up(made); // buffer_s16
        return id;
    };
})();


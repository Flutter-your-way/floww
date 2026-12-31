/* The line between the onboarding and the Flutter app.
   ask(): needs an answer from Dart, always resolves to { ok, ... }.   tell(): Dart only needs to know.
   FlowwHost is what Dart calls. The page waits for FlowwHost.start(config) before it shows anything. */
const NATIVE = (() => {
  const open = new Map(); let id = 0, go, cost; const post = m => { try { window.FlowwNative.postMessage(JSON.stringify(m)); } catch (e) { console.error('No Flutter host', m.type); } };
  const N = {
    cfg: {}, os: 'ios', kb: 0, insets: { top: 0, bottom: 0 }, ready: new Promise(r => { go = r; }), priced: new Promise(r => { cost = r; }), onInsets() {}, onBack: () => false, onPause() {},
    ask: (type, data = {}) => new Promise(r => { const k = ++id; open.set(k, r); post({ id: k, type, data }); }),
    tell: (type, data = {}) => post({ type, data }),
    /* Android has Health Connect where iPhone has Apple Health */
    words: t => N.os !== 'android' || typeof t !== 'string' ? t : t.replace(/Connect Apple Health/g, 'Open Health Connect').replace(/Apple Health/g, 'Health Connect').replace(/choose Turn On All, then tap Allow/g, 'choose Allow all, then tap Allow').replace(/iPhone/g, 'phone'),
    dress(node) { if (N.os !== 'android' || !node) return; const w = document.createTreeWalker(node, NodeFilter.SHOW_TEXT); for (let q; (q = w.nextNode());) { const t = N.words(q.nodeValue); if (t !== q.nodeValue) q.nodeValue = t; } }
  };
  /* too old to draw this (before iOS 16.4, or Android System WebView 111): say so, and let the app show something else */
  if (!(window.CSS && CSS.supports('selector(:has(a))') && window.CSSPropertyRule && window.structuredClone)) { N.tell('unsupported'); throw new Error('WebView is too old for the FLOWW onboarding'); }
  window.FlowwHost = {
    start(cfg) { N.cfg = cfg || {}; N.os = N.cfg.os || 'ios'; N.insets = N.cfg.insets || N.insets; go(); },
    prices(p) { cost(p); },                              // from the store, or null when the store could not be reached
    reply(k, r) { const f = open.get(k); open.delete(k); f?.(r || { ok: false }); },
    insets(top, bottom) { N.insets = { top, bottom }; N.onInsets(); },
    keyboard(h) { N.kb = h; N.onInsets(); dispatchEvent(new Event('floww-kb')); },
    back: () => N.onBack(),
    pause(v) { N.onPause(!!v); }
  };
  return N;
})();

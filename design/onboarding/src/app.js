/* The interface. Everything you can touch is a Drop of the same liquid WAVE is made of; the DOM
   only holds the words and the real inputs, and rides on top of the drops. */
{
const $ = (s, r = document) => r.querySelector(s), el = (h) => { const t = document.createElement('template'); t.innerHTML = h.trim(); return t.content.firstElementChild; };
const esc = s => String(s).replace(/[&<>"']/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' })[c]);
const keyOf = l => l.replace(/–/g, '-');
const phone = $('#phone'), views = $('#views'), cta = $('#cta'), over = $('#over'), head = $('#head'), chapter = $('#chapter'), prog = $('#prog');
const MONTHS = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];

const RUN = 4;                                        // raise it to begin everyone at the first screen after an update
let busy = 0, A = structuredClone(DEFAULTS), cur = 1, reached = 1, view = null, scale = 1, thinkTimers = [], bottom = 400, answered = new Set();
const orb = new Orb(e => { const v = HAPTICS[e]; if (v && !orb.quiet) NATIVE.tell('haptic', { kind: e }); if (e === 'ignite' && cur === 1) $('#bgIntro').style.opacity = 1; });
const liq = new Liquid(orb), paint = new OrbRenderer($('#orb')), bodies = new Bodies($('#body')), cast = new Cast(bodies), backdrop = $('#scene');
/* who stands on the cards: a mix until we know, then someone like you */
const mySex = () => A.sex === 'Female' ? 'f' : 'm';
cast.sex = i => (answered.has(7) || reached > 7) && /^(Male|Female)$/.test(A.sex) ? mySex() : i % 2 ? 'f' : 'm';
if (paint.dead) phone.classList.add('nogl');
const CALM = [23, 24, 28, 29, 30];

/* ---------- WAVE's home ----------
   WAVE never asks: the questions stand on their own. It welcomes you, sums up each finished section, builds the plan and shows it. */
const quietScreen = n => (n > 1 && n < 37 && n !== 1.2) || n === 38.6;
function stage(n) {
  if (n === 1) return { mode: 'at', x: 220, y: 280, r: 60, sway: 0 };
  if (n === 1.2) return { mode: 'at', x: 220, y: 440, r: 74, sway: 0 };
  if (n === 38.3) return { mode: 'at', x: 354, y: 317, r: 38, sway: 0 };          // the signal from the watch runs into WAVE
  if (n === 41) return { mode: 'at', x: 220, y: 194, r: 58, sway: 0 };
  if (n === 37) return { mode: 'at', x: 220, y: 330, r: 92, sway: 0 };
  if (n === 38) return { mode: 'at', x: 220, y: 147, r: 26, sway: 0 };
  if (n === 39) return { mode: 'at', x: orb.s.x.v, y: orb.s.y.v, r: 6, sway: 0 };
  if (n === 40) return { mode: 'at', x: 220, y: 124, r: 31, sway: 0 };
  return { mode: 'at', x: orb.s.x.v, y: orb.s.y.v, r: 40, sway: 0 };
}
const restage = () => orb.travel(stage(cur), 'stay');

/* ---------- fitting the phone ----------
   Screens are drawn on a page 440 wide and 956 high. On a real phone the header goes right under the clock and Continue right above the home bar,
   at full width. What is between them moves up or down with the room there is, and gets smaller only on a screen that would not fit otherwise.
   ENDS: where the last line of each question is on that page, at its longest. SPAN: the other screens, as [first line, last line, end of what is above, start of what is
   below, how much its scrolling part can give]. A screen that grows past its number here has to be given a new one */
const ENDS = { 2: 424, 3: 712, 4: 571, 5: 760, 6: 549, 7: 742, 8: 607, 9: 651, 9.5: 765, 10: 539, 11: 539, 12: 666, 13: 734, 14: 632, 14.5: 542, 15: 641, 16: 585, 16.1: 807, 16.2: 701, 16.3: 701, 16.4: 726, 16.5: 789, 16.6: 721, 16.7: 615, 17: 693, 17.2: 739, 17.4: 735, 17.6: 708, 17.8: 687, 18: 475, 18.5: 816, 19: 551, 20: 659, 21: 679, 22: 575, 22.5: 729, 23: 686, 24: 543, 25: 697, 26: 680, 27: 613, 28: 685, 29: 677, 30: 599, 30.2: 551, 30.4: 763, 30.6: 648, 30.8: 654, 31: 768, 32: 560, 33: 768, 34: 705, 35: 613, 36: 625 };
const SPAN = { 1: [180, 560, 64], 1.2: [158, 740, 110, 792], 1.4: [150, 580, 110, 652], 1.6: [150, 610, 110], 37: [178, 756, 64, 906], 38: [64, 850.5, 64, 850.5, 260], 38.3: [124, 772, 110], 38.6: [166, 616, 110, 806], 40: [64, 832, 64, 850.5, 170], 41: [124, 790, 64] }, SAYS = [228, 650, 138, 870], LINKS = [1.4, 5, 38.3, 38.6, 40];
/* the page on this phone: L.k points for each unit, r how much larger the header and Continue are than that, x0 y0 w h the part of the page you see,
   hi and lo how far the header and Continue have moved, cta the middle of Continue, flex what a scrolling part has gained or given */
const L = { k: 1, r: 1, x: 0, y: 0, x0: 0, y0: 0, w: 440, h: 956, hi: 0, lo: 0, cta: 878.5, flex: 0, foot: 24 };
function room(n, [a, b, top = 138, foot = 850.5, give = 0] = SPAN[n] || [209.5, ENDS[n] || 760]) {
  const I = NATIVE.insets, W = innerWidth, H = innerHeight, K = Math.min(1.3, W / 440, H / 760), bar = I.bottom / K, keys = I.bottom > 40;          // keys: Android's three buttons, nothing may sit on them
  const hi = Math.max(I.top / K + 2, 22) - 64, lo = H / K - Math.max(20, bar + 15.5, LINKS.includes(n) ? (keys ? bar + 34 : 49.5) : 0) - 906.5;
  const all = foot + lo - top - hi, more = all - (foot - top), over = a - top, under = foot - b, part = SPAN[n] ? over / (over + under || 1) : more > 0 ? .35 : 1, flex = give ? Math.max(more, -give) : 0;
  const gap = give ? over : more > 0 ? over + Math.min(more * part, 56) : Math.max(Math.min(over, 18), over + more * part), k = K * Math.min(1, (all - gap - Math.min(under, 12)) / (b - a + flex));
  const x = (W - 440 * k) / 2, y = (top + hi + gap) * K - a * k, cta = ((878.5 + lo) * K - y) / k; return { k, r: K / k, x, y, x0: -x / k, y0: -y / k, w: W / k, h: H / k, hi: (hi * K - y) / k, lo: cta - 878.5, cta, flex, foot: keys ? bar + 10 : 24 };
}
const wear = node => { const s = node.style; s.setProperty('--r', L.r); for (const [q, v] of [['vx', L.x0], ['vy', L.y0], ['vw', L.w], ['vh', L.h], ['hi', L.hi], ['lo', L.lo], ['fx', L.flex], ['ft', L.foot]]) s.setProperty('--' + q, v.toFixed(3) + 'px'); };
/* n: the screen that comes. What is still on the phone, the one that leaves, WAVE and Continue, stays exactly where it is */
function settle(n, span) {
  const o = { ...L }; Object.assign(L, room(n, span)); scale = L.k; wear(phone); phone.style.transform = `translate(${L.x}px,${L.y}px) scale(${L.k})`; const q = o.k / L.k, dx = (o.x - L.x) / L.k, dy = (o.y - L.y) / L.k; return [q, dx, dy];
}
function turnTo(n, span) {
  const [q, dx, dy] = settle(n, span); if (Math.abs(q - 1) + Math.abs(dx) + Math.abs(dy) < 1e-4) return;
  for (const v of views.children) { const m = new DOMMatrix([q, 0, 0, q, dx, dy]); v.style.transformOrigin = '0 0'; v.style.transform = m.multiply(new DOMMatrix(v.style.transform || 'none')).toString(); }
  orb.moved(q, dx, dy); if (ctaDrop) { const s = ctaDrop; for (const [p, d] of [[s.sx, dx], [s.sy, dy], [s.sw, 0], [s.sh, 0]]) { p.v = p.v * q + d; p.d *= q; } }
}
const high = (x, y) => [220 + (x - 220) * L.r, y * L.r + L.hi];          // a point of the header, on the page

/* ---------- the liquid Continue button ---------- */
let ctaDrop = null; const PREM = n => n === 38 || n >= 40;
const ALWAYS = n => { const s = SCREENS[n]; return !s.key || n === 4 || ['slider', 'pain', 'date', 'time', 'yesno', 'ask', 'towers', 'lifts'].includes(s.kind) || n === 30.6 || n === 17.8; };
/* people type their full name; WAVE uses the first */
const first = () => (A.name.trim() || 'Alex').split(/\s+/)[0];
const ready = n => n !== 37 && n !== 1.4 && (ALWAYS(n) || answered.has(n)) && !(n === 2 && !A.name.trim()) && !(n === 20 && !A.days.length) && !(SCREENS[n].need && ![].concat(A[SCREENS[n].key]).length);
function setCta() {
  const on = !busy && ready(cur); if (!ctaDrop) { const y = L.y0 + L.h + 64; ctaDrop = liq.add({ x: 220, y, w: 200, h: 40, kind: 1, el: cta, baseY: 878.5, fromX: 220, fromY: y, wob: 0 }); }
  if (on && !ctaDrop.up) { ctaDrop.up = true; ctaDrop.sy.d -= 260; } else if (!on) ctaDrop.up = false;
  ctaDrop.fillT = PREM(cur) ? 1 : 0;
  const r = ctaDrop.zoom = L.r; Object.assign(ctaDrop, on ? { y: L.cta, w: 408 * r, h: 56 * r } : { y: L.y0 + L.h + 44 * r, w: 300 * r, h: 50 * r }); cta.classList.toggle('off', !on); cta.tabIndex = on ? 0 : -1;
}
const mark1 = n => { answered.add(n); setCta(); };

/* ---------- controls ---------- */
let lastTap = null; addEventListener('pointerdown', e => { lastTap = e; cast.tap = pt(e); }, true); addEventListener('keydown', e => { lastTap = null; if (e.key === 'Tab') document.documentElement.classList.add('kb'); }, true); addEventListener('pointerdown', () => document.documentElement.classList.remove('kb'), true);
const pt = e => { const r = phone.getBoundingClientRect(); return [(e.clientX - r.left) / scale, (e.clientY - r.top) / scale]; };
let mine = [];                                       // the drops of the question on screen
function body(node, x, y, w, h, o = {}) {            // a piece of DOM and the liquid under it
  if (node) node.style.cssText += `;left:${x - w / 2}px;top:${y - h / 2}px;width:${w}px;height:${h}px`;
  const d = liq.add({ x, y, w, h, el: node, delay: .16 + mine.length * .045, ...o }); mine.push(d);
  if (node && o.kind !== 3) { node.addEventListener('pointerdown', e => { d.press = 1; const [px, py] = pt(e); if (!d.fillT) d.touch = clamp((px - x) / (w / 2), -1, 1); orb.look(px, py, .8); const up = () => { d.press = 0; removeEventListener('pointerup', up); removeEventListener('pointercancel', up); }; addEventListener('pointerup', up); addEventListener('pointercancel', up); }); }
  return d;
}
/* how each set of answers is arranged */
const rows = (n, h = 62, g = 9) => Array.from({ length: n }, (_, i) => ({ x: 220, y: h / 2 + i * (h + g), w: 408, h }));
const grid = (n, h = 62, g = 10) => Array.from({ length: n }, (_, i) => ({ x: 220 + (i % 2 ? 104.5 : -104.5), y: h / 2 + (i >> 1) * (h + g), w: 199, h }));
function rings(lines, gap = 9) {                      // lines of round drops, each line centred
  const out = []; let y = 0;
  lines.forEach((ds, k) => { const W = ds.reduce((a, d) => a + d, 0) + gap * (ds.length - 1), H = Math.max(...ds); let x = 220 - W / 2; ds.forEach((d, i) => { out.push({ x: x + d / 2, y: y + H - d / 2 - (ds.length > 2 && lines.length > 1 ? 0 : 0), w: d, h: d }); x += d + gap; }); y += H + gap - 2; });
  return out;
}
const same = (...lines) => { const d = Math.min(116, (408 - 10 * (Math.max(...lines) - 1)) / Math.max(...lines)); return rings(lines.map(k => Array(k).fill(d)), 10); };
const tiles = (n, h) => Array.from({ length: n }, (_, i) => ({ x: 220 + (i % 3 - 1) * 139.5, y: h / 2 + (i / 3 | 0) * (h + 9), w: 130, h }));
const beside = () => Array.from({ length: 8 }, (_, i) => ({ x: 76, y: 21 + i * 49, w: 120, h: 42 }));
const SHAPE = {
  3: () => rows(5, 75, 8), 5: () => [{ x: 141, y: 25, w: 148, h: 50 }, { x: 299, y: 25, w: 148, h: 50 }], 7: () => [{ x: 118, y: 206, w: 196, h: 340 }, { x: 322, y: 206, w: 196, h: 340 }, { x: 220, y: 416, w: 178, h: 42 }], 12: () => rows(4, 74, 9), 13: () => grid(4, 54, 9), 14: () => tiles(6, 104), 15: () => rows(4, 78, 8), 16: () => [{ x: 220, y: 199, w: 120, h: 42 }, ...rows(2, 80, 9)], 17: () => grid(6, 52, 9), 19: () => grid(2, 246),
  20: () => Array.from({ length: 7 }, (_, i) => ({ x: 220 + (i - 3) * 55, y: 154, w: 54, h: 104 })), 21: () => Array.from({ length: 6 }, (_, i) => ({ x: 220 + (i % 3 - 1) * 139.5, y: 23 + (i / 3 | 0) * 55, w: 130, h: 46 })), 22: () => rows(3, 84, 9), 23: beside, 25: () => rows(5, 72, 8), 26: () => grid(8, 60, 9).slice(0, 7), 27: () => grid(6, 60, 9), 28: () => rows(4, 78, 10), 31: () => along(5), 32: () => around(), 33: () => along(4), 34: () => rows(5, 66, 8), 35: () => rows(3, 84, 9), 36: () => rows(4, 74, 8)
};
const BUILD = {
  list(s, n, y0) {
    const chips = s.kind === 'chips' || s.set, none = s.none || 'None', multi = s.multi || chips, val = multi ? [].concat(A[s.key]) : A[s.key], seen = answered.has(n) || ALWAYS(n), spots = SHAPE[n]();
    const box = el(`<fieldset class="hit"><legend>${esc(s.t)}</legend></fieldset>`), ds = [], figs = []; if (n === 32) y0 = gauge(n, y0); if (n === 31 || n === 33) y0 = horizon(n, y0); if (n === 21) y0 = timer(y0); if (n === 13) y0 = month(y0); if (n === 17) y0 = rack(y0); if (n === 20) week(y0);
    s.opts.forEach((op, i) => {
      const k = keyOf(op.label), on = seen && (multi ? val.includes(k) : val === k), q = spots[i], round = q.w === q.h, full = q.w > 300, tall = q.h > q.w * 1.2, art = ART[n]?.(i) || {}, cls = [round ? 'round' : tall ? 'tall' : full ? 'wide' : 'half', op.sub ? 'two' : '', s.kind === 'goal' ? 'goal' : '', art.fig ? 'fig' : '', art.top ? 'art-top' : '', art.side ? 'art-side' : '', art.left ? 'art-left' : '', art.free ? 'free' : '', [31, 32, 33].includes(n) ? 'lab5' : '', n === 36 ? 'quote' : '', n === 7 && i === 2 ? 'quiet' : ''].filter(Boolean).join(' ');
      const lab = el(`<label class="drop ${cls}"><input type="${multi ? 'checkbox' : 'radio'}" name="q${n}" value="${esc(k)}" ${on ? 'checked' : ''}>${s.kind === 'goal' ? icon(op.label) : ''}${art.html || ''}<span><b>${esc(op.label)}</b>${op.sub ? `<small>${esc(op.sub)}</small>` : ''}</span></label>`);
      if (round && q.w < 100) lab.classList.add('tiny'); box.append(lab); const dr = body(lab, q.x, y0 + q.y, q.w, q.h, { fillT: on ? 1 : 0, kind: art.free || cls.includes('quiet') || n === 20 || s.like === 20 || [31, 32, 33].includes(n) ? 7 : 0 }); ds.push(dr);
      if (art.fig) { const f = art.fig; cast.add({ ...f, drop: dr, i, rest: f.free ? () => ds.some(q => q !== dr && q.fillT) : null, fx: full, dx: f.dx ?? (full ? 136 : 0), dy: full ? 0 : f.whole ? -24 : -14 }); }
    });
    bottom = y0 + (n === 20 ? 354 : n === 31 || n === 33 ? 460 : n === 32 ? 254 : Math.max(...spots.map(q => q.y + q.h / 2)));
    const inputs = [...box.querySelectorAll('input')];
    if (n === 23) elsewhere(box, inputs);
    const more = s.add ? adder(box, s, n, n === 26 ? { x: 322, y: y0 + grid(8, 60, 9)[7].y, w: 196, h: 60 } : null, bottom + (n === 26 ? 12 : 14)) : null;
    if (more) more.changed = first => { const l = A.more[n]; let set = first ? [] : [].concat(A[s.key]).filter(k => k !== none); const twin = more.twin; if (twin && !set.includes(twin)) set.push(twin); if (!set.length && !l.length) set = [none]; A[s.key] = set; inputs.forEach(q => { q.checked = set.includes(q.value); }); sync(); reached = Math.max(reached, n); mark1(n); };
    const sync = () => inputs.forEach((q, i) => { ds[i].fillT = q.checked ? 1 : 0; });
    box.addEventListener('change', e => {
      if (!e.target.name) return; const inp = e.target, i = inputs.indexOf(inp), op = s.opts[i], d = ds[i]; let [x, y] = lastTap ? pt(lastTap) : [d.x, d.y]; if (Math.abs(x - d.x) > d.w / 2 || Math.abs(y - d.y) > d.h / 2) [x, y] = [d.x, d.y];
      const on = inp.checked; liq.choose(d, clamp((x - d.x) / (d.w / 2), -1, 1));
      if (chips) {
        let set = [].concat(A[s.key]); const first = !answered.has(n); if (first) set = []; const v = inp.value;
        if (v === none) { set = [none]; more?.clear(); } else { set = on ? [...set.filter(k => k !== none), v] : set.filter(k => k !== v); if (!set.length && !A.more[n]?.length) set = [none]; }
        A[s.key] = set; inputs.forEach(q => { q.checked = set.includes(q.value); }); sync();
        orb.answer(x, y, { how: v === none ? 'absorb' : on ? s.how || 'absorb' : 'release', react: n === 23 ? 'protect' : v === none ? 'nod' : on ? 'shake' : 'dip' });
      } else if (multi) {
        const base = answered.has(n) ? A[s.key] : [];
        A[s.key] = on ? s.opts.map(q => keyOf(q.label)).filter(k => base.includes(k) || k === inp.value) : base.filter(k => k !== inp.value); sync();
        orb.answer(x, y, { how: on ? 'absorb' : 'release', react: on ? op.react : 'dip' });
      } else { A[s.key] = inp.value; sync(); orb.answer(x, y, { react: op.react || op.label, arg: op.arg }); }
      reached = Math.max(reached, n); mark1(n); view.react?.(inp.value); orb.look(220, 400, .4);
    });
    return box;
  },
  ask(s, n, y0) { reads(y0); const box = el('<div class="hit"><button class="skip5">Skip</button></div>'); $('.skip5', box).addEventListener('click', () => health('Not now')); return box; },
  goal(...a) { return BUILD.list(...a); }, chips(...a) { return BUILD.list(...a); },
  text(s, n, y0) {
    const long = n === 4, at = `left:16px;width:408px;top:${y0 + (long ? 10 : 22)}px;height:${long ? 132 : 96}px`, attr = `id="f${n}" aria-label="${esc(s.label)}" placeholder="${esc(DEFAULTS[s.key])}" maxlength="${long ? 90 : 20}" autocomplete="off" spellcheck="false" enterkeyhint="done"`;
    const box = el(`<div class="hit"><div class="field hero ${long ? 'long' : ''}" style="${at}">${long ? `<textarea rows="1" ${attr}></textarea>` : `<input type="text" ${attr}>`}</div></div>`), inp = $('input,textarea', box); if (answered.has(n)) inp.value = A[s.key]; let len = inp.value.length, t = 0; bottom = y0 + (long ? 142 : 118);
    if (s.mic && NATIVE.cfg.dictation) { const b = el(`<button class="drop mic" aria-label="Speak" aria-pressed="false">${icon('mic')}</button>`); box.append(b); body(b, 220, y0 + 262, 72, 72, { delay: .3 }); }
    inp.addEventListener('input', () => {
      const d = inp.value.length - len; len = inp.value.length; A[s.key] = inp.value; view.react?.(inp.value); if (n === 2 || inp.value.trim()) answered.add(n); setCta();
      if (d) { orb.letter(d > 0); } clearTimeout(t); reached = Math.max(reached, n);
      
    });
    inp.addEventListener('keydown', e => { if (e.key === 'Enter') { inp.blur(); next(); } });
    if (s.mic && NATIVE.cfg.dictation) $('.mic', box).addEventListener('click', e => mic.toggle(e.currentTarget, inp));
    return box;
  },
  /* height: two free wheels under a small unit switch. Weight: a big number, a ruler you pull, and what it means for your day. */
  slider(s, n, y0) {
    if (n === 8) {
      const box = el('<div class="hit"><div class="spin"></div></div>'), hold = $('.spin', box), range = (a, b) => Array.from({ length: b - a + 1 }, (_, i) => a + i), inch = () => Math.round(A.height / 2.54), put = q => { A.height = clamp(Math.round(q * 2.54), s.min, s.max); };
      const fill = () => { const cm = A.heightUnit === 'cm', cols = cm ? [{ name: 'Height in cm', w: 62, align: 'right', list: range(s.min, s.max), get: () => A.height - s.min, set: i => { A.height = s.min + i; } }] : [{ name: 'Feet', list: range(3, 8).map(v => v + ' ft'), get: () => clamp(Math.floor(inch() / 12) - 3, 0, 5), set: i => put((i + 3) * 12 + inch() % 12) }, { name: 'Inches', loop: 1, list: range(0, 11).map(v => v + ' in'), get: () => inch() % 12, set: (i, was) => put((Math.floor(inch() / 12) + (was === 11 && i === 0 ? 1 : was === 0 && i === 11 ? -1 : 0)) * 12 + i) }]; hold.innerHTML = ''; hold.append(picker(s, n, y0 + 58, cols)); const w = $('.wheels', hold); if (cm) w.insertAdjacentHTML('beforeend', '<p class="uc">cm</p>'); };
      fill(); box.prepend(units(s.units, A.heightUnit, y0, u => { A.heightUnit = u; fill(); })); bottom = y0 + 322; orb.live = { kind: 'height', v: .5, vel: 0 }; return box;
    }
    const kg = n === 9 || n === 9.5, step = kg ? .1 : 1, PX = kg ? 18 : 10, tick = kg ? .5 : 1, box = el('<div class="hit"><div class="num" aria-hidden="true"></div></div>'), num = $('.num', box), y = y0 + (kg ? 54 : 16); let v = A[s.key], det = Math.round(v), t = 0, vel = 0, raf = 0;
    const lb = () => kg && A.weightUnit === 'lbs', len = (s.max - s.min) * PX, tape = el(`<div class="tape" style="top:${y + 92}px"><div class="strip" style="width:${len + 2}px;--px:${PX * tick}px;--big:${PX * tick * (kg ? 10 : 5)}px"></div><u></u><input type="range" id="r${n}" min="${s.min}" max="${s.max}" step="${step}" value="${v}" aria-label="${esc(s.label)}"></div>`), strip = $('.strip', tape), inp = $('input', tape); box.append(tape); num.style.top = y + 'px';
    if (kg) box.prepend(units(['kg', 'lbs'], A.weightUnit || 'kg', y0, u => { A.weightUnit = u; draw(); }));
    const need = n === 9.5 ? PT.road(box, y + 186) : kg ? needs(box, y + 170) : null, P = () => (v - s.min) / (s.max - s.min), snap = q => Math.round(q / step) * step;
    const draw = () => { const q = lb() ? v * 2.20462 : v, tx = kg ? (Math.abs(q - Math.round(q)) < .05 ? Math.round(q) : q.toFixed(1)) : Math.round(v), u = kg ? (lb() ? 'lbs' : 'kg') : s.unit; num.innerHTML = `<span>${tx}</span><small>${u}</small>`; inp.setAttribute('aria-valuetext', `${tx} ${u}`); strip.style.transform = `translateX(${(-(v - s.min) * PX).toFixed(1)}px)`; need?.(v); };
    const set = nv => {
      const old = v; v = clamp(nv, s.min, s.max); A[s.key] = +snap(v).toFixed(1); inp.value = v; draw(); const r = Math.round(v); reached = Math.max(reached, n); orb.slide(s.key, P(), (v - old) / (s.max - s.min), 220, y + 110);
      if (r !== det) { if (Math.floor(det / 5) !== Math.floor(r / 5)) orb.emit('detent'); det = r; }
    };
    inp.addEventListener('input', () => set(+inp.value));
    let grab = null; tape.addEventListener('pointerdown', e => { cancelAnimationFrame(raf); grab = { q: e.clientX, at: e.timeStamp }; vel = 0; tape.setPointerCapture(e.pointerId); });
    tape.addEventListener('pointermove', e => { if (!grab) return; const d = (grab.q - e.clientX) / scale / PX, dt = Math.max(4, e.timeStamp - grab.at); vel = vel * .6 + d / dt * 6.4; grab = { q: e.clientX, at: e.timeStamp }; set(v + d); });
    let rest = 0; tape.addEventListener('wheel', e => { e.preventDefault(); cancelAnimationFrame(raf); const d = Math.abs(e.deltaX) > Math.abs(e.deltaY) ? e.deltaX : e.deltaY; set(v + clamp(d * (e.deltaMode ? 30 : 1) / 60, -1, 1) * tick * 2); clearTimeout(rest); rest = setTimeout(() => { if (cur === n) set(snap(v)); }, 120); }, { passive: false });
    const let_go = () => { if (!grab) return; grab = null; const glide = () => { if (cur !== n) return; vel *= .95; if (Math.abs(vel) > .03 && !orb.reduced) { set(v + vel); raf = requestAnimationFrame(glide); } else set(snap(v)); }; glide(); }; tape.addEventListener('pointerup', let_go); tape.addEventListener('pointercancel', let_go);
    bottom = y + (kg ? 346 : 170); draw(); orb.live = { kind: s.key, v: P(), vel: 0 }; return box;
  },
  pain(s, n, y0) {
    const hurt = hurts(), box = el('<div class="hit"></div>'), pitch = Math.min(82, 390 / Math.max(1, hurt.length)); let t = 0; y0 = closeUp(hurt, y0, pitch);
    hurt.forEach((h, i) => {
      let v = A.pain[h] ?? 5; const y = y0 + i * pitch, cy = y + Math.min(48, pitch * .66), r = el(`<div><p class="lab" style="top:${y}px"><span>${esc(h)}</span><em>${v}<small>/10</small></em></p><div class="rng" style="left:16px;width:408px;top:${cy - 26}px"><input type="range" id="p${i}" min="0" max="10" value="${v}" aria-label="${esc(h)}"></div></div>`), inp = $('input', r), em = $('em', r);
      const X = q => 40 + q * 36, track = body(null, 220, cy, 386, 10, { kind: 4, fillT: v / 10 }), th = body(null, X(v), cy, 40, 28, { kind: 12 }); th.sx.w = 24; track.fill.w = 22;
      inp.addEventListener('input', () => { const o2 = v; v = +inp.value; A.pain[h] = v; em.firstChild.data = v; track.fillT = v / 10; th.x = X(v); reached = Math.max(reached, n); orb.slide('pain', Math.max(...hurt.map(q => A.pain[q] ?? 5)) / 10, (v - o2) / 10, th.x, cy); });
      box.append(r); bottom = cy + 24;
    });
    orb.live = { kind: 'pain', v: Math.max(0, ...hurt.map(q => A.pain[q] ?? 5)) / 10, vel: 0 }; return box;
  },
  date(s, n, y0) {
    const y1 = new Date().getFullYear() - 13, years = Array.from({ length: y1 - 1929 }, (_, i) => 1930 + i), days = () => new Date(A.born[0], A.born[1] + 1, 0).getDate();
    return picker(s, n, y0, [
      { name: 'Day', loop: 1, w: 44, align: 'right', list: Array.from({ length: 31 }, (_, i) => i + 1), get: () => A.born[2] - 1, set: i => { A.born[2] = Math.min(i + 1, days()); } },
      { name: 'Month', loop: 1, w: 126, align: 'left', list: MONTHS, get: () => A.born[1], set: i => { A.born[1] = i; A.born[2] = Math.min(A.born[2], days()); } },
      { name: 'Year', w: 70, list: years, get: () => A.born[0] - 1930, set: i => { A.born[0] = years[i]; A.born[2] = Math.min(A.born[2], days()); } }]);
  },
  time(s, n, y0) {
    const t = A[s.key];
    return picker(s, n, y0, [
      { name: 'Hour', loop: 1, list: Array.from({ length: 12 }, (_, i) => i + 1), get: () => (t[0] + 11) % 12, set: (i, was) => { const pm = (t[0] >= 12) !== ((i === 11 && was === 10) || (i === 10 && was === 11)); t[0] = (i + 1) % 12 + (pm ? 12 : 0); } },
      { name: 'Minute', loop: 1, list: Array.from({ length: 12 }, (_, i) => String(i * 5).padStart(2, '0')), get: () => Math.round(t[1] / 5) % 12, set: i => { t[1] = i * 5; } },
      { name: 'AM or PM', list: ['AM', 'PM'], get: () => t[0] < 12 ? 0 : 1, set: i => { t[0] = t[0] % 12 + i * 12; } }]);
  },
  yesno(s, n, y0) {
    const box = el('<div class="hit"></div>'); let y = y0;
    s.qs.forEach((q, i) => {
      const k = s.from + i, c = el(`<div class="q" role="radiogroup" aria-labelledby="hq${k}"><p id="hq${k}">${esc(q)}</p><div class="yn">${['Yes', 'No'].map((l, j) => `<label><input type="radio" name="hc${k}" value="${1 - j}" ${A.hc[k] === !j ? 'checked' : ''}>${l}</label>`).join('')}</div></div>`);
      view.append(c); const h = $('p', c).offsetHeight + 24; box.append(c); body(c, 220, y + h / 2, 408, h, { kind: 3 });
      const X = () => A.hc[k] ? 322 : 379, kn = body(null, X(), y + h / 2, 60, 34, { kind: 11 }); kn.sx.w = 19; kn.sx.z = .6;
      c.addEventListener('change', e => { A.hc[k] = e.target.value === '1'; kn.x = X(); kn.sw.d += 30; orb.answer(330, kn.y, { how: 'hush' }); }); y += h + 10;
    });
    bottom = y - 10; return box;
  }
};
/* anything that is not on the list: type it, press Enter, and it joins the answer as a chip. Then type the next one. A tap on a chip takes it away. */
function adder(box, s, n, rect, top) {
  const l = A.more[n] ||= [], max = s.max || 6, cross = '<svg viewBox="0 0 16 16" aria-hidden="true"><path d="M4.500 4.500l7 7M11.500 4.500l-7 7"/></svg>', me = { changed() {}, clear() { l.length = 0; draw(); } }, pen = document.createElement('canvas').getContext('2d');
  const flow = el(`<div class="adds" style="top:${top}px" role="group" aria-label="Added by you"></div>`), pill = el(`<div class="addp ${rect ? 'cell' : ''}">${icon('plus')}<input type="text" maxlength="20" placeholder="Other" aria-label="${s.add} Type it and press Enter" autocomplete="off" spellcheck="false" enterkeyhint="done"><button tabindex="-1" aria-label="Add">Add</button></div>`), t = $('input', pill), ok = $('button', pill);
  if (rect) { pill.style.cssText = `position:absolute;left:${rect.x - rect.w / 2}px;top:${rect.y - rect.h / 2}px;width:${rect.w}px;height:${rect.h}px`; box.append(pill); } box.append(flow);
  const size = () => { pen.font = '600 16px Hanken'; t.style.width = Math.min(rect ? 100 : 190, Math.ceil(pen.measureText(t.value || t.placeholder).width) + 6) + 'px'; pill.classList.toggle('has', !!t.value.trim()); };
  const draw = fresh => { flow.replaceChildren(...l.map((q, i) => { const b = el(`<button class="added ${fresh && i === l.length - 1 ? 'new' : ''}" aria-label="Remove ${esc(q)}"><b>${esc(q)}</b>${cross}</button>`); b.addEventListener('click', () => { l.splice(i, 1); draw(); me.twin = null; me.changed(false); orb.emit('detent'); }); return b; })); if (!rect) flow.append(pill); pill.classList.toggle('full', l.length >= max); bottom = top + flow.offsetHeight; };
  const add = () => {
    const v = t.value.replace(/[,\s]+/g, ' ').trim(); t.value = ''; size(); if (!v || l.length >= max) return; const w = v[0].toUpperCase() + v.slice(1), same = q => q.toLowerCase() === w.toLowerCase(), first = !answered.has(n);
    me.twin = s.opts.map(q => keyOf(q.label)).find(same) || null; if (!me.twin && !l.some(same)) l.push(w); const had = document.activeElement === t; pill.moving = true; draw(!me.twin); pill.moving = false; if (had) t.focus({ preventScroll: true }); me.changed(first); me.twin = null; orb.emit('detent');
  };
  t.addEventListener('focus', () => { t.placeholder = s.add; pill.classList.add('typing'); size(); }); t.addEventListener('blur', () => { if (pill.moving) return; add(); t.placeholder = 'Other'; pill.classList.remove('typing'); size(); });
  t.addEventListener('input', () => { if (/,\s*$/.test(t.value)) add(); size(); }); t.addEventListener('keydown', e => { e.stopPropagation(); if (e.key === 'Enter') { e.preventDefault(); if (t.value.trim()) add(); else t.blur(); } if (e.key === 'Escape') { t.value = ''; t.blur(); } });
  ok.addEventListener('pointerdown', e => { e.preventDefault(); add(); }); pill.addEventListener('pointerdown', e => { if (e.target !== t && e.target !== ok) { e.preventDefault(); t.focus({ preventScroll: true }); } });
  draw(); size(); requestAnimationFrame(size); return me;
}
/* other sore spots are written on a card of their own, so the list beside the body stays as it is. The button only says how many there are */
const hurts = () => [...A.injuries.filter(q => q !== 'None' && q !== 'Other'), ...(A.injuries.includes('Other') ? A.more[23] || [] : [])];
function elsewhere(box, inputs) {
  const l = A.more[23] ||= [], inp = inputs.find(q => q.value === 'Other'), lab = inp.closest('.drop'), b = $('b', lab), tag = () => { b.innerHTML = l.length && inp.checked ? `Other <i class="cnt">${l.length}</i>` : 'Other'; };
  const open = () => {
    if ($('.sheet', phone)) return; const keep = bottom, sh = el(`<div class="sheet" role="dialog" aria-modal="true" aria-label="Other sore spots"><div class="card"><h3>What else hurts?</h3><p>Type it and press Enter. Add up to 3.</p><div class="spot"></div><button class="done">Done</button></div></div>`), spot = $('.spot', sh); phone.append(sh);
    const me = adder(spot, { add: 'Hip, ankle, chest', opts: SCREENS[23].opts.filter(q => q.label !== 'Other' && q.label !== 'None'), max: 3 }, 23, null, 0); bottom = keep; me.changed = () => { if (me.twin) { const q = inputs.find(x => x.value === me.twin); if (q && !q.checked) q.click(); } tag(); };
    const t = $('input', spot); setTimeout(() => t.focus({ preventScroll: true }), 60);
    const close = () => { if (t.value.trim()) t.blur(); sh.remove(); bottom = keep; if (!l.length && inp.checked) inp.click(); tag(); inp.focus({ preventScroll: true }); };
    $('.done', sh).addEventListener('click', close); sh.addEventListener('pointerdown', e => { if (e.target === sh) { e.preventDefault(); close(); } }); sh.addEventListener('keydown', e => { if (e.key === 'Escape') close(); });
  };
  lab.addEventListener('click', e => { if (e.target === inp && !inp.checked && l.length) { e.preventDefault(); open(); } });
  box.addEventListener('change', e => { if (e.target === inp && inp.checked) open(); if (e.target.value === 'None' && e.target.checked) l.length = 0; tag(); }); tag();
}
/* a small switch between two units */
function units(list, now, y, pick) {
  const u = el(`<fieldset class="unit2" style="top:${y}px"><legend>Unit</legend>${list.map(q => `<label><input type="radio" name="unit" value="${q}" ${q === now ? 'checked' : ''}>${q}</label>`).join('')}</fieldset>`); u.dataset.k = Math.max(0, list.indexOf(now));
  u.addEventListener('change', e => { u.dataset.k = list.indexOf(e.target.value); pick(e.target.value); orb.emit('detent'); }); return u;
}
/* daily needs: Mifflin-St Jeor, times how active a day is. An estimate; the same number is used on the blueprint. */
function daily(w = A.weight) {
  const d = new Date(), age = d.getFullYear() - A.born[0], base = 10 * w + 6.25 * A.height - 5 * age + (A.sex === 'Female' ? -161 : A.sex === 'Male' ? 5 : -78), f = reached > 12 ? { 'Sedentary': 1.3, 'Lightly Active': 1.4, 'Active': 1.5, 'Very Active': 1.65 }[A.active] || 1.4 : 1.4;
  const kcal = Math.round(base * f / 10) * 10, p = Math.round(w * 1.6), fat = Math.round(kcal * .28 / 9), c = Math.max(0, Math.round((kcal - p * 4 - fat * 9) / 4)); return { kcal, p, c, fat };
}
function needs(box, y) {
  const g = el(`<div class="needs" style="top:${y}px" aria-hidden="true"><div class="top3"><svg viewBox="0 0 84 84">${['#c3ff3d', '#ffe04f', '#8ff0e4'].map(c => `<circle cx="42" cy="42" r="35" pathLength="100" stroke="${c}"/>`).join('')}</svg><div><p class="kc2">${icon('Lose Fat')}<b></b><small>kcal</small></p><p class="wh">Your daily needs, based on your weight and height</p></div></div><div class="mc">${[['Protein', '#c3ff3d'], ['Carbs', '#ffe04f'], ['Fat', '#8ff0e4']].map(([t, c]) => `<p><b style="color:${c}"></b>${t}</p>`).join('')}</div></div>`), cs = [...g.querySelectorAll('circle')], b = $('.kc2 b', g), m = [...g.querySelectorAll('.mc b')]; box.append(g);
  return w => { const d = daily(w), parts = [d.p * 4, d.c * 4, d.fat * 9], sum = parts.reduce((a, q) => a + q, 0); let o = 0; parts.forEach((q, i) => { const f = q / sum * 100; cs[i].setAttribute('stroke-dasharray', `${Math.max(0, f - 1.6)} 100`); cs[i].setAttribute('stroke-dashoffset', -o); o += f; }); b.textContent = d.kcal.toLocaleString('en-IN'); [d.p, d.c, d.fat].forEach((q, i) => { m[i].textContent = q + ' g'; }); };
}
/* wheels, like the ones on a phone: a real cylinder you drag, flick, scroll, tap or steer with the keys. Lists that go round have no end. */
function picker(s, n, y0, cols) {
  y0 += 16;
  const mine = view, H = 35.500, STEP = 20.5 / 57.2958, RAD = H / STEP, MID = 114, HALF = 4;             // a tight drum: 35 pt a line, 20 degrees each
  const box = el(`<div class="hit"><div class="pick" role="group" aria-label="${esc(s.label)}" style="top:${y0}px"><div class="wheels ${s.kind}"></div></div></div>`), wh = $('.wheels', box); bottom = y0 + MID * 2; let raf = 0, last = 0, heat = 0;
  const W = cols.map((c, q) => {
    const L = c.list, N = L.length, loop = !!c.loop, node = el(`<div class="wheel" role="spinbutton" tabindex="0" aria-label="${c.name}" style="--w:${c.w || 70}px">${'<p></p>'.repeat(HALF * 2 + 1)}</div>`), ps = [...node.children].map(p => ({ p, at: null })), org = c.align === 'right' ? '100%' : c.align === 'left' ? '0' : '50%', mod = k => ((k % N) + N) % N, lim = k => loop ? k : clamp(k, 0, N - 1); if (c.align) node.style.textAlign = c.align;
    const w = { c, node, pos: c.get(), to: c.get(), k: 9, i: c.get(), grab: null, silent: true, wait: 0, side: (q - (cols.length - 1) / 2) };
    const say = () => { node.setAttribute('aria-valuenow', mod(w.i)); node.setAttribute('aria-valuetext', L[mod(w.i)]); if (!loop) { node.setAttribute('aria-valuemin', 0); node.setAttribute('aria-valuemax', N - 1); } };
    w.draw = () => {
      const m = Math.round(w.pos);
      for (let o = -HALF; o <= HALF; o++) {
        const k = m + o, e = ps[((k % ps.length) + ps.length) % ps.length], d = k - w.pos, th = d * STEP, off = (!loop && (k < 0 || k >= N)) || Math.abs(th) > 1.45; if (e.off !== off) { e.off = off; e.p.style.visibility = off ? 'hidden' : ''; } if (off) continue; if (e.at !== k) { e.at = k; e.p.textContent = L[mod(k)]; }
        const near = Math.max(0, 1 - Math.abs(d)), cs = Math.cos(th), z = (.8 + .2 * cs) * (1 + .17 * near); e.p.style.transform = `translate(${(-w.side * (1 - cs) * 15).toFixed(1)}px,${(Math.sin(th) * RAD).toFixed(2)}px) scale(${z.toFixed(3)},${(z * cs).toFixed(3)})`; e.p.style.transformOrigin = org + ' 50%';
        e.p.style.opacity = (Math.max(0, (cs - .13) / .87) * (.56 + .44 * near)).toFixed(3); e.p.style.color = `rgb(${Math.round(206 + 10 * near)},${Math.round(210 + 45 * near)},${Math.round(198 - 70 * near)})`;
      }
    };
    /* every number that passes the middle counts, one by one, so 11 to 12 can turn AM into PM */
    w.pass = () => { const k = lim(Math.round(w.pos)); if (k === w.i) return; if (w.silent) { w.i = k; return; } const dir = Math.sign(k - w.i); while (w.i !== k) { const was = mod(w.i); w.i += dir; c.set(mod(w.i), was); } say(); orb.emit('detent'); reached = Math.max(reached, n); W.forEach(x => { if (x !== w) x.sync(); }); };
    w.go = (k, speed = 11) => { w.to = lim(k); w.k = speed; wake(); };
    w.sync = () => { if (w.grab || w.wait || Math.abs(w.to - w.pos) > .6) return; let d = c.get() - mod(Math.round(w.to)); if (!d) return; if (loop && Math.abs(d) > N / 2) d -= Math.sign(d) * N; w.silent = true; w.go(w.to + d, 12); };
    w.step = dt => {
      if (w.grab) return true; if (w.wait) { if (performance.now() < w.wait) return true; w.wait = 0; w.to = lim(Math.round(w.pos)); w.k = 13; }
      const d = w.to - w.pos; if (Math.abs(d) < .002) { w.pos = w.to; w.pass(); if (w.silent) { w.silent = false; w.i = Math.round(w.pos); say(); } const g = c.get(); if (g !== mod(w.i)) { w.sync(); return true; } if (loop && Math.abs(w.pos) > N * 40) { const t = Math.floor(w.pos / N) * N; w.pos -= t; w.to -= t; w.i -= t; } return false; }
      w.pos += d * (1 - Math.exp(-w.k * dt)); return true;
    };
    node.addEventListener('pointerdown', e => { if (e.button) return; node.setPointerCapture(e.pointerId); w.silent = false; w.wait = 0; w.i = lim(Math.round(w.pos)); w.grab = { y0: e.clientY, y: e.clientY, t: e.timeStamp, v: 0, moved: false, spinning: Math.abs(w.to - w.pos) > .3 }; node.classList.add('held'); wake(); });
    node.addEventListener('pointermove', e => {
      const g = w.grab; if (!g) return; const dy = (e.clientY - g.y) / scale, dt = Math.max(1, e.timeStamp - g.t); if (Math.abs(e.clientY - g.y0) > 5) g.moved = true; if (!g.moved) return;
      let d = -dy / H; if (!loop && ((w.pos < 0 && d < 0) || (w.pos > N - 1 && d > 0))) d *= .3; w.pos += d; g.v = g.v * .55 + d / dt * 1000 * .45; g.y = e.clientY; g.t = e.timeStamp; wake();
    });
    const drop = e => {
      const g = w.grab; if (!g) return; w.grab = null; node.classList.remove('held');
      if (!g.moved) { const r = node.getBoundingClientRect(), y = clamp(((e.clientY - r.top) / scale - MID) / RAD, -.98, .98), o = Math.round(Math.asin(y) / STEP); w.go(Math.round(w.pos) + (g.spinning || e.type === 'pointercancel' ? 0 : o), 10); return; }
      const v = e.timeStamp - g.t > 90 ? 0 : clamp(g.v, -70, 70), to = lim(Math.round(w.pos + v * .34)), d = to - w.pos; w.go(to, Math.abs(d) > .4 && d * v > 0 ? clamp(v / d, 2.6, 12) : 12);
    }; node.addEventListener('pointerup', drop); node.addEventListener('pointercancel', drop);
    node.addEventListener('wheel', e => { e.preventDefault(); w.silent = false; const d = clamp(e.deltaY * (e.deltaMode ? 30 : 1) / 56, -1, 1); w.pos = loop ? w.pos + d : clamp(w.pos + d, -.4, N - .6); w.wait = performance.now() + 90; wake(); }, { passive: false });
    let typed = '', clear = 0; node.addEventListener('keydown', e => {
      const d = { ArrowUp: -1, ArrowDown: 1, PageUp: -5, PageDown: 5 }[e.key]; if (d) { e.preventDefault(); w.silent = false; w.go(Math.round(w.to) + d, 16); return; }
      if (!loop && (e.key === 'Home' || e.key === 'End')) { e.preventDefault(); w.silent = false; w.go(e.key === 'Home' ? 0 : N - 1, 9); return; }
      if (/^[a-z0-9]$/i.test(e.key)) { clearTimeout(clear); typed += e.key.toLowerCase(); clear = setTimeout(() => { typed = ''; }, 900); const f = L.findIndex(x => String(x).toLowerCase().replace(/^0(?=\d)/, '').startsWith(typed.replace(/^0(?=\d)/, ''))); if (f < 0) return; let o = f - mod(Math.round(w.to)); if (loop && Math.abs(o) > N / 2) o -= Math.sign(o) * N; w.silent = false; w.go(Math.round(w.to) + o, 10); }
    });
    wh.append(node); say(); w.draw(); return w;           // it opens already standing on its value and moves only when you move it
  });
  const tick = now => {
    raf = 0; if (view !== mine && view) { if (!box.isConnected) return; } const dt = Math.min(.04, (now - last) / 1000 || .016); last = now; let on = false, sp = 0; for (const w of W) { const p = w.pos; if (w.step(dt)) on = true; w.pass(); w.draw(); sp = Math.max(sp, Math.abs(w.pos - p) / dt); }
    heat += (Math.min(1, sp / 16) - heat) * Math.min(1, dt * 9); wh.style.setProperty('--heat', heat.toFixed(3)); if (on || heat > .01) raf = requestAnimationFrame(tick);
  };
  function wake() { if (!raf) { last = performance.now(); raf = requestAnimationFrame(tick); } }
  setTimeout(wake, 60); return box;
}

/* the microphone: the app listens (speech to text) and sends the words back. Without that the button is not shown */
const mic = {
  stream: null,
  async toggle(btn, inp) {
    if (this.stream) { NATIVE.tell('dictateStop'); return; } this.stream = this.btn = btn; btn.classList.add('on'); btn.setAttribute('aria-pressed', 'true');
    const r = await NATIVE.ask('dictate'); const mine = this.btn === btn; this.done(); if (!mine || !btn.isConnected) return; if (r.ok && r.text) { inp.value = [inp.value.trim(), r.text.trim()].filter(Boolean).join(' ').slice(0, inp.maxLength > 0 ? inp.maxLength : 90); inp.dispatchEvent(new Event('input', { bubbles: true })); } else if (!r.ok && !r.cancelled) inp.focus();
  },
  level() { return this.stream ? .22 + .16 * Math.abs(Math.sin(performance.now() / 170)) + .10 * Math.abs(Math.sin(performance.now() / 61)) : 0; },
  done() { this.btn?.classList.remove('on'); this.btn?.setAttribute('aria-pressed', 'false'); this.stream = this.btn = null; },
  stop() { if (!this.stream) return; NATIVE.tell('dictateStop'); this.done(); }
};

/* ---------- the pictures around the questions ---------- */
/* sore spots, in the resting body's own coordinates */
const spotsOf = (name, sex) => { const j = k => J(sex, k), m = v => [-v[0], v[1], v[2]], two = (v, r) => [{ p: v, r }, { p: m(v), r }]; return { Knee: () => two(V3.a(j('shinL'), [0, -.25, .55]), 1.05), Back: () => [{ p: [0, j('chest')[1] - .5, -1.1], r: 1.7 }], Shoulder: () => two(V3.a(j('armL'), [.3, .15, .15]), 1.15), Elbow: () => two(j('foreL'), .9), Wrist: () => two(j('handL'), .75), Neck: () => [{ p: [0, j('neck')[1] + .3, -.25], r: .95 }] }[name]?.() || []; };
const HURT_BONE = { Knee: ['shinL', 'shinR'], Back: ['chest'], Shoulder: ['armL', 'armR'], Elbow: ['foreL', 'foreR'], Wrist: ['handL', 'handR'], Neck: ['neck'] };
const onScreen = (f, sol, p) => { const yaw = (f.yaw || 0) + f.turn, c = Math.cos(yaw), s = Math.sin(yaw); return [f.x + (c * p[0] + s * p[2]) * f.s, f.y - (p[1] - (f.cy || 0)) * f.s]; };
const lum = html => { const e = el(html); view.append(e); return e; };

/* 031, 032: one arc you slide along. The five answers sit around it; energy warms up, stress runs from lime to red. */
const ARC = { x: 220, y: 209, r: 138 }, arcAt = (i, r) => { const a = (198 + i * 36) / 57.2958; return [ARC.x + Math.cos(a) * r, ARC.y + Math.sin(a) * r]; };
const along = N => Array.from({ length: N }, (_, i) => ({ x: 16 + 408 / N * (i + .5), y: 408, w: 408 / N - 4, h: 56 }));
const around = () => [0, 1, 2, 3, 4].map(i => { const [x, y] = arcAt(i, i === 2 ? 174 : 183); return { x: clamp(x, 48, 392), y: y - (i % 4 ? 0 : 24), w: 96, h: 46 }; });
/* 031: a sunrise. Drawn as light, not paint: brightness falls off with distance, then an exposure curve turns it white, gold, amber and dark.
   The sun comes up over the ends of the arc as energy goes up */
const SUN_GL = `precision highp float;uniform vec2 uR;uniform float uE,uY,uT,uX,uS,uG;
float h(vec2 p){p=fract(p*vec2(123.34,456.21));p+=dot(p,p+45.32);return fract(p.x*p.y);}
float n(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y);}
const float HY=178.;                                                                                      /* the same sea, and the same horizon, as under the moon */
void main(){
  vec2 p=vec2(gl_FragCoord.x,uR.y-gl_FragCoord.y)*440./uR.x,v=p-vec2(uX,uY);float E=min(uE,1.),No=clamp(uS,0.,1.),R=54.*uG,d=length(v)/R,dy=p.y-HY;
  vec3 top=mix(vec3(.90,.055,.045),vec3(1.,.300,.050),E),low=mix(vec3(1.,.210,.030),vec3(1.,.690,.190),E),c=vec3(0.);
  top=mix(top,vec3(1.,.735,.090),No);low=mix(low,vec3(1.,.930,.420),No);                                    /* uS: how much noon there is, from orange to yellow and shining */
  if(dy<0.){
    float foot=min(uY+R,HY),t=clamp((p.y-uY+R)/max(foot-uY+R,1.),0.,1.),q=max(0.,d-1.)*R;                  /* red at the crown, gold where it meets the water */
    c=mix(top,low,.35)*(.26*exp(-q/(7.*uG))+.13*exp(-q/(26.*uG)))*(.75+.5*E)*(1.-.10*No);c+=vec3(1.,.64,.15)*No*(.32*exp(-q/11.)+.20*exp(-q*q/900.)+.150*exp(-q*q/4200.))*smoothstep(0.,40.,p.y)*smoothstep(0.,60.,p.x)*smoothstep(440.,380.,p.x);
    vec3 s=mix(top,low,smoothstep(0.,1.,t));s+=vec3(.55,.34,.26)*pow(min(d,1.),10.)*.55*(1.-.5*t)*(1.-.85*No);
    s=mix(s,vec3(1.,.985,.80),No*.62*(1.-smoothstep(.0,.92,d)));c=mix(c,s,smoothstep(1.+.8/R,1.-.8/R,d));
  }else{
    float up=clamp((HY-uY)/R,-1.,1.),W=R*(up<0.?sqrt(max(0.,1.-up*up)):mix(1.,.86,up)),gap=max(0.,HY-uY-R);       /* as wide as the sun is where it touches */
    float w=4.6*log(1.+dy/6.5),wob=n(vec2(p.x*.017+uT*.10,w*.85-uT*.34))*1.05+n(vec2(p.x*.041-uT*.13,w*1.7-uT*.5))*.42;
    float b=sin(w*2.35+wob*5.2-uT*.85),lit=smoothstep(.62-1.5*exp(-dy/11.),1.02-1.1*exp(-dy/16.),b+.30);                     /* long soft bands: packed near the horizon, wide and broken closer to you */
    float e=W*(1.+.10*sin(w*3.1+uT*.4))+(n(vec2(w*2.1,uT*.22+step(uX,p.x)*7.))-.5)*(10.+dy*.36)-dy*.10,x=abs(p.x-uX-(n(vec2(w*1.1,uT*.16))-.5)*dy*.30);
    float col=smoothstep(e+3.+dy*.12,e-6.-dy*.22*uG,x),fade=exp(-dy/(40.+26.*E))*smoothstep(gap*.5-3.,gap*.5+7.,dy+4.);
    c=mix(low,top,smoothstep(0.,46.,dy))*lit*col*fade*1.06;
    c+=vec3(1.,.70,.16)*No*.115*exp(-dy/26.)*exp(-pow((p.x-uX)/78.,2.));c+=mix(top,low,.5)*.11*exp(-dy/9.)*exp(-pow((p.x-uX)/120.,2.));
  }
  c*=1.+(h(gl_FragCoord.xy+fract(uT)*61.)-.5)*.13;                                                           /* a little film grain */
  c*=1.-smoothstep(HY+56.,HY+96.,p.y);c=max(c,0.);float al=clamp(max(c.r,max(c.g,c.b)),0.,1.);gl_FragColor=vec4(min(c,1.),al);}`;
/* 032: one smooth wave of light. More stress: taller, tighter, redder, with two softer echoes */
const NERVE_GL = `precision highp float;uniform vec2 uR;uniform float uE,uY,uT;
float h(vec2 p){p=fract(p*vec2(123.34,456.21));p+=dot(p,p+45.32);return fract(p.x*p.y);}
float n(float x){float i=floor(x),f=fract(x);f=f*f*(3.-2.*f);return mix(h(vec2(i,3.)),h(vec2(i+1.,3.)),f)*2.-1.;}
vec3 hue(float e){vec3 c=mix(vec3(.40,.86,.20),vec3(.72,1.,.20),smoothstep(0.,.25,e));c=mix(c,vec3(1.,.76,.16),smoothstep(.25,.5,e));c=mix(c,vec3(1.,.42,.12),smoothstep(.5,.75,e));return mix(c,vec3(1.,.13,.10),smoothstep(.75,1.,e));}
float wave(float x,float k,float E){                                                                  /* pure rolling curves, never a jagged step */
  float f=.030+.034*E;return (sin(x*f-uT*(.55+.5*E)+k*(.9+.5*E))*.80+sin(x*f*.52+uT*.38+k*1.7)*.32)*(5.+37.*E)*(1.-.22*abs(k));}
void main(){
  vec2 p=vec2(gl_FragCoord.x,uR.y-gl_FragCoord.y)*440./uR.x;float E=uE,HY=249.,x=p.x-220.,y=p.y-uY,ax=length(p-vec2(220.,HY));
  float r=clamp(1.-x*x/(114.*114.),0.,1.),env=r*r;vec3 C=hue(E),col=vec3(0.);
  for(int i=0;i<3;i++){float k=float(i)-1.,on=i==1?1.:smoothstep(.02,.5,E)*.62,f=wave(x,k,E)*env,g=wave(x+1.,k,E)*env,sl=g-f,d=abs(y-f)/sqrt(1.+sl*sl);
    float w=i==1?1.5:1.1,core=exp(-d*d/(w*w)),halo=.42*exp(-d/(4.+3.*E)-abs(y-f)/(16.+8.*E));vec3 tint=mix(C,hue(clamp(E+k*.10-.04,0.,1.)),.8);
    float in_=smoothstep(-1.,1.,(f-y)*sign(f))*smoothstep(-1.,1.,y*sign(f)),veil=in_*pow(clamp(abs(y)/(abs(f)+3.),0.,1.),1.4)*(.10+.24*E);      /* a soft veil hangs from each curve */
    col+=(mix(tint,vec3(1.),i==1?.6:.18)*core*1.2+tint*halo*smoothstep(0.,.55,r)+tint*veil)*on*smoothstep(0.,.16,r);}
  float q=length(vec2(x*.66,y*1.08)),body=exp(-abs(y)/(11.+17.*E))*smoothstep(0.,1.,r);col+=C*(.10+.30*E)*body;float pulse=.92+.08*sin(uT*(1.1+1.2*E));col+=C*(.05+.27*E)*exp(-q/(34.+20.*E))*pulse+C*(.03+.13*E)*exp(-q/90.)*pulse;
  col*=mix(1.,exp(-max(0.,ax-149.)/(12.+22.*E)),step(149.,ax))*exp(-max(0.,p.y-HY)/(26.+34.*E));
  col=1.-exp(-col*1.7);float al=max(col.r,max(col.g,col.b));col=max(vec3(0.),col+(h(gl_FragCoord.xy+fract(uT))-.5)/255.);al=max(al,max(col.r,max(col.g,col.b)));gl_FragColor=vec4(col,al);}`;
/* 033: a moon over water. The better the sleep, the higher and fuller the moon and the stiller the sea, until it is a mirror */
const MOON_GL = `precision highp float;uniform vec2 uR;uniform float uE,uY,uT,uX,uS,uG;uniform sampler2D uMap;
float h(vec2 p){p=fract(p*vec2(123.34,456.21));p+=dot(p,p+45.32);return fract(p.x*p.y);}
float n(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y);}
float fbm(vec2 p){float v=0.,a=.5;for(int i=0;i<4;i++){v+=a*n(p);p=mat2(1.6,1.2,-1.2,1.6)*p+7.;a*=.5;}return v;}
const float HY=178.;
/* the moon and its light, as seen from any point: the sky asks once, the water asks again for its reflection */
vec4 moon(vec2 p){
  float E=uE,R=(48.+3.*E)*uG;vec2 v=p-vec2(uX,uY);float d=length(v),q=max(0.,d-R)/uG,a=mix(2.28,0.,pow(E,.92));vec3 l=normalize(vec3(-sin(a),-sin(a)*.26,cos(a)));          /* Poor is a thin crescent, Excellent is full */
  float side=mix(clamp(.5+.62*dot(v,l.xy)/(d+.01),0.,1.),1.,E),glow=(.17+.38*E)*side*(.60/(1.+pow(q/(8.+4.*E),1.6))+.28*exp(-q/(20.+22.*E)));glow*=pow(max(0.,1.-q/104.),1.6);vec3 col=glow*mix(vec3(.62,.74,1.),vec3(.86,.91,1.),exp(-q/16.));
  float disc=smoothstep(R+.8,R-.8,d);
  if(disc>0.){float m=min(1.,d/R),z=sqrt(1.-m*m);vec3 N=vec3(v/R,z);vec2 s=v/R*.5+.5;float o=1./200.,t=texture2D(uMap,s).r*.4+(texture2D(uMap,s+vec2(.004,0.)).r+texture2D(uMap,s-vec2(.004,0.)).r+texture2D(uMap,s+vec2(0.,.004)).r+texture2D(uMap,s-vec2(0.,.004)).r)*.15;
    vec2 b=vec2(texture2D(uMap,s+vec2(o,0.)).r-texture2D(uMap,s-vec2(o,0.)).r,texture2D(uMap,s+vec2(0.,o)).r-texture2D(uMap,s-vec2(0.,o)).r);N=normalize(N+vec3(b*.9,0.));      /* craters catch the light along the shadow line */
    float day=mix(smoothstep(-.02,.42,dot(N,l)),1.,pow(E,5.)*.92);vec3 face=mix(vec3(.93,.95,1.),vec3(1.,.97,.91),t)*pow(t,1.5);
    vec3 g=face*(day*mix(1.9,1.22,smoothstep(0.,.7,E))+.012)*(.88+.14*z)+face*vec3(.30,.40,.62)*.045*(1.-day);col=mix(col,g,disc);}
  return vec4(col,disc);}
void main(){
  vec2 p=vec2(gl_FragCoord.x,uR.y-gl_FragCoord.y)*440./uR.x;float E=uE,rough=pow(1.-E,1.25),dy=p.y-HY,solid=0.;vec3 col;
  if(dy<0.){
    vec4 M=moon(p);col=M.rgb;solid=M.a;vec2 g=p/17.,id=floor(g);float r=h(id),on=step(r,.10+.34*E)*mix(1.,smoothstep(212.,262.,p.x),uS);vec2 o=fract(g)-.5-(vec2(h(id+3.1),h(id+7.7))-.5)*.7;float tw=.55+.45*sin(uT*(.6+r*9.)+r*40.);
    col+=on*(1.-M.a)*exp(-dot(o,o)*(170.+500.*h(id+1.7)))*tw*(.25+.9*E)*vec3(.9,.95,1.)*smoothstep(34.*uG+14.*(1.-uG),78.*uG,length(p-vec2(uX,uY)))*smoothstep(44.,78.,p.y);
    col+=vec3(.42,.56,.95)*(.05+.10*E)*exp(dy/16.)*exp(-pow((p.x-uX)/130.,2.));
  }else{
    float z=26./(dy+7.),A=.013+rough;vec2 w=vec2((p.x-uX)*.034*z,dy*.62*z);                                   /* waves shrink toward the horizon */
    float n1=fbm(w*vec2(1.,3.2)+vec2(uT*(.10+.35*rough),-uT*(.22+.55*rough))),n2=fbm(w*vec2(2.1,5.)+vec2(-uT*(.12+.3*rough),uT*.2)+9.);
    vec2 q=vec2(p.x+(n1-.47)*A*(16.+dy*2.5),HY-dy*1.02+(n2-.47)*A*(30.+dy*1.6));q.y=min(q.y,HY-.5);vec4 M=moon(q);
    float crest=smoothstep(.40,.72,n1*.55+n2*.45);col=M.rgb*mix(.80,.30+1.05*crest,clamp(rough*1.15,0.,1.))*vec3(.80,.89,1.)*exp(-dy/(92.+60.*E));
    col+=vec3(.40,.54,.95)*(.035+.06*E)*exp(-dy/26.)*exp(-pow((p.x-uX)/140.,2.));
    col+=vec3(.85,.92,1.)*pow(crest,3.)*rough*.10*exp(-pow((p.x-uX)/110.,2.))*exp(-dy/50.);}
  float side=1.-smoothstep(70.,212.,abs(p.x-uX)),foot=1.-smoothstep(HY+22.,HY+92.,p.y);col*=(dy<0.?mix(1.,side,.55)*(1.-smoothstep(188.,218.,abs(p.x-220.))):side*foot)*smoothstep(0.,26.,p.y);
  col=1.-exp(-max(col,0.)*1.9);col=max(vec3(0.),col+(h(gl_FragCoord.xy+fract(uT))-.5)/255.);float al=max(col.r,max(col.g,col.b));gl_FragColor=vec4(col,al);}`;
/* everything that is drawn as light runs here. y: where it stands per answer, e: how strong, first in both is "nothing chosen yet" */
const LIGHTS = {
  sun: { src: SUN_GL, h: 276, y: [176, 216, 200, 178, 152, 118], e: [.35, 0, .25, .5, .76, 1], every: 14 },
  nerve: { src: NERVE_GL, h: 420, y: [196, 196, 196, 195, 194, 193], e: [.12, 0, .25, .5, .75, 1], every: 14 },
  moon: { src: MOON_GL, h: 276, map: () => MOON_MAP, y: [122, 124, 121, 117, 112], e: [.35, 0, .38, .72, 1], every: 14 }
};
function light(cv, mine, kind) {
  const K = LIGHTS[kind], k = clamp(scale * (devicePixelRatio || 1) * (cv.parentNode.classList.contains('hzn') ? 1.25 : 1), 1, 2.500); cv.width = 440 * k; cv.height = K.h * k; const gl = cv.getContext('webgl', { alpha: true, premultipliedAlpha: true, antialias: false }); if (!gl) { cv.classList.add('plain'); return i => { cv.style.opacity = .3 + .7 * K.e[i + 1]; }; }
  const sh = (type, src) => { const q = gl.createShader(type); gl.shaderSource(q, src); gl.compileShader(q); return q; }, pr = gl.createProgram(); gl.attachShader(pr, sh(gl.VERTEX_SHADER, 'attribute vec2 a;void main(){gl_Position=vec4(a,0.,1.);}')); gl.attachShader(pr, sh(gl.FRAGMENT_SHADER, K.src)); gl.linkProgram(pr); if (!gl.getProgramParameter(pr, gl.LINK_STATUS)) console.error(kind, gl.getProgramInfoLog(pr)); gl.useProgram(pr);
  gl.bindBuffer(gl.ARRAY_BUFFER, gl.createBuffer()); gl.bufferData(gl.ARRAY_BUFFER, new Float32Array([-1, -1, 3, -1, -1, 3]), gl.STATIC_DRAW); const at = gl.getAttribLocation(pr, 'a'); gl.enableVertexAttribArray(at); gl.vertexAttribPointer(at, 2, gl.FLOAT, false, 0, 0); gl.viewport(0, 0, cv.width, cv.height);
  if (K.map) { const pic = K.map(), load = () => { gl.bindTexture(gl.TEXTURE_2D, gl.createTexture()); gl.texImage2D(gl.TEXTURE_2D, 0, gl.LUMINANCE, gl.LUMINANCE, gl.UNSIGNED_BYTE, pic); for (const [p, v] of [[gl.TEXTURE_WRAP_S, gl.CLAMP_TO_EDGE], [gl.TEXTURE_WRAP_T, gl.CLAMP_TO_EDGE], [gl.TEXTURE_MIN_FILTER, gl.LINEAR], [gl.TEXTURE_MAG_FILTER, gl.LINEAR]]) gl.texParameteri(gl.TEXTURE_2D, p, v); }; pic.complete ? load() : pic.addEventListener('load', load); }
  const U = q => gl.getUniformLocation(pr, q), uE = U('uE'), uY = U('uY'), uT = U('uT'), uX = U('uX'), uS = U('uS'), uG = U('uG'); let x = 220, solid = 0, size = 1; gl.uniform2f(U('uR'), cv.width, cv.height); let y = K.y[1] + (kind === 'nerve' ? 0 : 8), e = K.e[1], ty = y, te = e, t = 0, was = 0;
  const run = now => {
    if (view !== mine) { setTimeout(() => gl.getExtension('WEBGL_lose_context')?.loseContext(), 900); return; } requestAnimationFrame(run); const far = Math.abs(ty - y) + Math.abs(te - e) * 40 > .4; if (!far && now - was < (orb.reduced ? 1e9 : K.every) && was) return;
    const dt = was ? Math.min(.1, (now - was) / 1000) : 1 / 60; was = now; t += dt; const z = orb.reduced ? 1 : 1 - Math.exp(-dt * (K.ease || (kind === 'moon' ? 3 : 5.5))); y += (ty - y) * z; e += (te - e) * z; gl.uniform1f(uE, e); gl.uniform1f(uY, y); gl.uniform1f(uT, t); gl.uniform1f(uX, x); gl.uniform1f(uS, solid); gl.uniform1f(uG, size); gl.drawArrays(gl.TRIANGLES, 0, 3);
  };
  requestAnimationFrame(run); return i => { if (i.now) { x = i.x; y = ty = i.y; e = te = i.e; solid = i.solid || 0; size = i.size || 1; was = 0; return; } [ty, te] = i.y ? [i.y, i.e] : [K.y[i + 1], K.e[i + 1]]; };
}
function gauge(n, y0) {
  y0 += 34;
  const mine = view, st = n === 32, vals = SCREENS[n].opts.map(q => keyOf(q.label)), N = vals.length, STOP = N === 4 ? [0, 37.5, 62.5, 100] : [0, 30, 50, 70, 100], COL = st ? ['#8fe03a', '#c3ff3d', '#ffd84a', '#ff8a3d', '#ff4433'] : ['#ff4433', '#ff8a3d', '#ffd84a', '#c3ff3d', '#6fe03a'], d = `M${ARC.x - ARC.r} ${ARC.y}A${ARC.r} ${ARC.r} 0 0 1 ${ARC.x + ARC.r} ${ARC.y}`;
  const g = lum(`<div class="arc5 ghost" style="top:${y0}px" aria-hidden="true"><canvas class="rise"></canvas><svg viewBox="0 0 440 248"><defs><linearGradient id="a5${n}" gradientUnits="userSpaceOnUse" x1="${ARC.x - ARC.r}" x2="${ARC.x + ARC.r}" y1="0" y2="0">${COL.map((c, i) => `<stop offset="${i / (N - 1)}" stop-color="${c}"/>`).join('')}</linearGradient></defs><path class="rail" d="${d}"/><path class="run" d="${d}" pathLength="100" stroke="url(#a5${n})"/>${COL.slice(1).map((_, k) => { const a = (180 + (k + 1) * 180 / N) / 57.2958, p = r => `${(ARC.x + Math.cos(a) * r).toFixed(1)} ${(ARC.y + Math.sin(a) * r).toFixed(1)}`; return `<path class="cut" d="M${p(ARC.r - 11)}L${p(ARC.r + 11)}"/>`; }).join('')}<g class="knob"><circle cx="${ARC.x - ARC.r}" cy="${ARC.y}" r="16"/><circle class="in" cx="${ARC.x - ARC.r}" cy="${ARC.y}" r="6"/></g></svg></div>`);
  const react = v => { const i = vals.indexOf(v), k = i < 0 ? 2 : i; g.classList.toggle('ghost', i < 0); g.style.setProperty('--a5', i < 0 ? 50 : STOP[k]); g.style.setProperty('--c5', COL[k]); g.style.setProperty('--p', i < 0 ? .3 : i / (N - 1)); mine.style.setProperty('--c5', COL[k]); };
  const lift = light($('.rise', g), mine, 'nerve'); view.react = v => { react(v); lift(vals.indexOf(v)); }; view.react(answered.has(n) ? A[SCREENS[n].key] : null); let on = false;
  const slide = e => { const [x, y] = pt(e), a = Math.atan2(y - y0 - ARC.y, x - ARC.x) * 57.2958, q = a > 0 ? (a > 90 ? 0 : 179) : a + 180, i = clamp(Math.floor(q / 180 * N), 0, N - 1), inp = mine.querySelectorAll('.drop input')[i]; if (!inp.checked) { lastTap = null; inp.click(); orb.emit('detent'); } g.style.setProperty('--a5', clamp(q / 1.8, 0, 100)); };
  g.addEventListener('pointerdown', e => { on = true; g.setPointerCapture(e.pointerId); slide(e); }); g.addEventListener('pointermove', e => { if (on) { g.classList.add('held'); slide(e); } }); for (const x of ['pointerup', 'pointercancel']) g.addEventListener(x, () => { if (!on) return; on = false; g.classList.remove('held'); mine.react(A[SCREENS[n].key]); }); return y0;
}
/* 031 and 033 are a pair: the same sea, the sun over it for your mornings and the moon for your nights, each inside its dial. The better you sleep, the fuller the moon */
/* 031 and 033: the whole width is sea and sky, and a slider lies under it. The sun or the moon follows your thumb all the way, not only at the stops;
   you can also take hold of the sky itself and lift */
function horizon(n, y0) {
  y0 = Math.max(y0, 314); const mine = view, sun = n === 31, S = SCREENS[n], vals = S.opts.map(q => keyOf(q.label)), N = vals.length, L = LIGHTS[sun ? 'sun' : 'moon'], X0 = 44, W = 352, Z = 560 / 440;
  const g = lum(`<div class="hzn ${sun ? 'sn' : 'mn6'} ghost" style="top:${y0 - 66}px" aria-hidden="true"><canvas></canvas><h3></h3><p></p><canvas class="bars"></canvas><small>${S.opts[0].label}</small><small class="r">${S.opts[N - 1].label}</small></div>`), lift = light($('canvas', g), mine, sun ? 'sun' : 'moon'), slide = comb($('.bars', g), mine, N, X0, W, sun ? [[194, 26, 20], [246, 78, 26], [255, 142, 44], [255, 208, 96]] : [[62, 80, 214], [118, 146, 255], [178, 202, 255], [240, 245, 255]]), word = $('h3', g), sub = $('p', g);
  const move = p => { const j = clamp(p, 0, 1) * (N - 1), a = Math.min(N - 2, Math.floor(j)), f = j - a, mix = q => q[a + 1] + (q[a + 2] - q[a + 1]) * f; slide(clamp(p, 0, 1), !!on, 1); lift({ y: mix(L.y), e: mix(L.e) }); };
  view.react = v => { const i = vals.indexOf(v); g.classList.toggle('ghost', i < 0); if (i < 0) { slide(.5, false, .32); lift(-1); return; } blend(word, S.opts[i].label); if (S.opts[i].sub) blend(sub, S.opts[i].sub); if (!on) move(i / (N - 1)); }; let on = null; view.react(answered.has(n) ? A[S.key] : null);
  const drag = e => { const [x, y] = pt(e), p = on === 'sky' ? (214 - (y - y0 + 66) / Z) / 100 : (x - X0) / W, i = clamp(Math.round(p * (N - 1)), 0, N - 1), inp = mine.querySelectorAll('.drop input')[i]; if (!inp.checked) { lastTap = null; inp.click(); orb.emit('detent'); } move(p); };
  g.addEventListener('pointerdown', e => { on = pt(e)[1] < y0 + 300 ? 'sky' : 'bar'; g.setPointerCapture(e.pointerId); drag(e); g.classList.add('held'); }); g.addEventListener('pointermove', e => { if (on) drag(e); }); for (const x of ['pointerup', 'pointercancel']) g.addEventListener(x, () => { if (!on) return; on = null; g.classList.remove('held'); mine.react(A[S.key]); }); return y0;
}
/* the slider itself: a comb of fine bars. They light up behind the handle, swell around it like grass around a finger, and each stop stands a little taller */
function comb(c, mine, N, X0, W, COL) {
  const K = clamp(scale * (devicePixelRatio || 1), 1, 3), b = c.getContext('2d'), M = N === 4 ? 39 : 40, STEP = M / (N - 1), H = 76; c.width = 440 * K; c.height = H * K; let p = .5, to = .5, v = 0, held = 0, hot = false, on = 0, want = .32, last = 0, busy = false;
  const bar = (x, w, h) => { b.beginPath(); b.roundRect(x - w / 2, H / 2 - h / 2, w, h, w / 2); b.fill(); }, tint = q => { const j = clamp(q, 0, 1) * (COL.length - 1), a = Math.min(COL.length - 2, Math.floor(j)), f = j - a; return `rgb(${COL[a].map((k, i) => Math.round(k + (COL[a + 1][i] - k) * f)).join()})`; };
  const draw = () => {
    b.setTransform(K, 0, 0, K, 0, 0); b.clearRect(0, 0, 440, H);
    for (let i = 0; i <= M; i++) { const q = i / M, x = X0 + W * q, d = x - (X0 + W * p), near = Math.exp(-d * d / (420 + 380 * held)); if (Math.abs(d) < 6.5) continue; const lit = d < 0; b.globalAlpha = lit ? (.82 + .18 * near) * on : (.19 + .24 * near) * (.4 + .6 * on); b.fillStyle = lit ? tint(q) : '#fff'; bar(x, 3.4 + near * 1.2, 16 + (i % STEP ? 0 : 8) + near * (16 + 7 * held)); }
    const x = X0 + W * p; b.globalAlpha = .35 + .65 * on; b.shadowColor = tint(p); b.shadowBlur = 14 * K * on; b.fillStyle = '#fff'; bar(x, 6.5, 48 + 8 * held); b.shadowBlur = 0; b.globalAlpha = 1;
  };
  const run = now => {
    if (view !== mine) { busy = false; return; } const dt = Math.min(.033, (now - last) / 1000 || .016); last = now;
    if (orb.reduced) { p = to; on = want; held = 0; } else { v += ((to - p) * (hot ? 900 : 210) - v * (hot ? 58 : 25)) * dt; p += v * dt; held += ((hot ? 1 : 0) - held) * Math.min(1, dt * 12); on += (want - on) * Math.min(1, dt * 7); }
    draw(); if (Math.abs(to - p) + Math.abs(v) * .02 + Math.abs(held - (hot ? 1 : 0)) + Math.abs(on - want) > .002) requestAnimationFrame(run); else busy = false;
  };
  return (q, h, a) => { to = q; hot = h; want = a; if (!busy) { busy = true; last = performance.now(); requestAnimationFrame(run); } };
}
/* 013: the last 28 days, with their real dates, ending today. An answer lights up an example month in order; tapping days picks the answer the other way round */
/* four weeks on one calendar, weekdays but no dates. An answer below fills it in; or tap the days yourself and it picks the answer. */
function month(y0) {
  const vals = SCREENS[13].opts.map(q => keyOf(q.label)), PAT = ['', '0000000001000000000000100100', '0100100001000010100100110010', '1101100101011011011001110110'], mine = view;
  const g = lum(`<div class="cal" style="top:${y0 - 2}px" aria-hidden="true"><svg width="0" height="0" style="position:absolute"><defs><linearGradient id="flA" x1=".3" y1="0" x2=".6" y2="1"><stop stop-color="#ff5a36"/><stop offset=".5" stop-color="#ff7a1f"/><stop offset="1" stop-color="#ffa51f"/></linearGradient><linearGradient id="flB" x1=".5" y1="0" x2=".5" y2="1"><stop stop-color="#ffa62b"/><stop offset="1" stop-color="#ffd84a"/></linearGradient><path id="fl0" d="M16.700 1.800c.9 4.100-1.300 6.300-3.700 8.900-1.100 1.200-2.100 2.400-2.700 3.700-.9-1-1.300-2.200-1.300-3.700C6 13.300 4.200 16.400 4.200 20c0 6.200 5.100 10.300 11.800 10.300S27.800 26 27.800 19.600c0-7.400-6.400-10.300-11.100-17.800z"/><g id="fl1"><path d="M16.700 1.800c.9 4.100-1.300 6.300-3.700 8.900-1.100 1.200-2.100 2.400-2.700 3.700-.9-1-1.300-2.200-1.300-3.700C6 13.300 4.200 16.400 4.200 20c0 6.200 5.100 10.300 11.800 10.300S27.800 26 27.800 19.600c0-7.400-6.400-10.300-11.100-17.800z" fill="url(#flA)"/><path d="M16.500 11.600c.4 3-1.100 4.500-2.700 6.300-.7.8-1.300 1.500-1.700 2.400-.6-.6-.9-1.300-1-2.200-1.300 1.400-2.100 3-2.100 4.900 0 3.900 3 6.500 7 6.500s7-2.700 7-6.600c0-4.700-3.700-6.800-6.500-11.300z" fill="url(#flB)"/><path d="M16.300 19.300c.2 1.800-.8 2.700-1.800 3.800-.8.9-1.400 1.800-1.400 3 0 1.900 1.300 3.100 3 3.100s3-1.300 3-3.100c0-2.700-1.700-4-2.800-6.800z" fill="#fff6cf"/><path d="M7.200 17.200c.4-1.300 1-2.300 1.700-3.200" stroke="#ffd0a8" stroke-width="1.100" stroke-linecap="round" fill="none" opacity=".8"/></g></defs></svg><p><b>Last 4 weeks</b><span>Tap the days you trained</span></p><div class="gd">${[...'MTWTFSS'].map(q => `<small>${q}</small>`).join('')}${Array.from({ length: 28 }, (_, i) => `<i style="--d:${(i % 7) * 18 + (i / 7 | 0) * 45}ms"><svg viewBox="0 0 32 32"><use href="#fl0"/></svg><u><svg viewBox="0 0 32 32"><use href="#fl1"/></svg></u></i>`).join('')}</div></div>`), cells = [...g.querySelectorAll('i')], on = Array(28).fill(false); let own = false, paint = null;
  const draw = () => cells.forEach((q, i) => q.classList.toggle('lit', on[i]));
  const put = k => { g.classList.remove('hand'); const p = PAT[Math.max(0, k)] || ''; on.forEach((_, i) => { on[i] = p[i] === '1'; }); draw(); };
  view.react = v => { if (!own) put(vals.indexOf(v)); };
  const mark = e => { const [x, y] = pt(e), col = Math.floor((x - 32) / (376 / 7)), row = Math.floor((y - y0 + 2 - 72) / 43.5), i = row * 7 + col; if (col < 0 || col > 6 || row < 0 || row > 3) return; if (paint === null) paint = !on[i]; if (on[i] === paint) return;
    on[i] = paint; g.classList.add('hand'); draw(); orb.emit('detent'); const n = on.filter(Boolean).length, inp = mine.querySelectorAll('.drop input')[n > 12 ? 3 : n > 4 ? 2 : n ? 1 : 0]; if (!inp.checked) { own = true; lastTap = null; inp.click(); own = false; } };
  const gd = $('.gd', g); gd.addEventListener('pointerdown', e => { gd.setPointerCapture(e.pointerId); paint = null; mark(e); }); gd.addEventListener('pointermove', e => { if (paint !== null) mark(e); }); for (const x of ['pointerup', 'pointercancel']) gd.addEventListener(x, () => { paint = null; });
  if (answered.has(13)) requestAnimationFrame(() => requestAnimationFrame(() => put(vals.indexOf(A.recent)))); return y0 + 274;
}
/* 020: how many workouts, on which days, and what that makes of the first year. The three are one thing: pick a number and good days are chosen for you; change a day and the number follows */
function week(y0) {
  const mine = view, GOOD = [[], [2], [0, 3], [0, 2, 4], [0, 1, 3, 4], [0, 1, 2, 4, 5], [0, 1, 2, 3, 4, 5], [0, 1, 2, 3, 4, 5, 6]], PX = 7.1, now = new Date(), mon = new Date(now.getFullYear(), now.getMonth(), now.getDate() - (now.getDay() + 6) % 7), inputs = () => [...mine.querySelectorAll('.drop input')];
  const per = lum(`<div class="per" style="top:${y0 - 2}px" role="group" aria-label="Workouts a week"><p>Workouts a week</p><div><u></u>${[1, 2, 3, 4, 5, 6, 7].map(q => `<button data-q="${q}" aria-pressed="false">${q}</button>`).join('')}</div></div>`);
  body(null, 220, y0 + 154, 408, 112, { kind: 3, delay: .14 });
  let marks = '', last = -1; for (let w = 0; w < 52; w++) { const d = new Date(mon.getFullYear(), mon.getMonth(), mon.getDate() + w * 7 + 6); if (d.getMonth() !== last) { if (w < 50) marks += `<text x="${(w * PX).toFixed(1)}" y="68">${MONTHS[d.getMonth()].slice(0, 3)}</text>`; last = d.getMonth(); } }
  const yr = lum(`<div class="yr" style="top:${y0 + 222}px"><p><b>Your first year</b><span aria-live="polite"></span></p><svg viewBox="0 0 369 72" aria-hidden="true">${Array.from({ length: 7 }, (_, d) => `<g>${Array.from({ length: 52 }, (_, w) => `<rect x="${(w * PX).toFixed(1)}" y="${(d * 7.6).toFixed(1)}" width="5.400" height="5.400" rx="1.700" style="--d:${w * 9}ms;--o:${(.42 + .58 * w / 51).toFixed(2)}"/>`).join('')}</g>`).join('')}${marks}</svg></div>`), rows = [...yr.querySelectorAll('g')], sum = $('span', yr), bs = [...per.querySelectorAll('button')]; let shown = 0, raf = 0;
  const put = () => {
    const on = inputs().map(q => q.checked && answered.has(20)), k = on.filter(Boolean).length; per.style.setProperty('--q', Math.max(1, k)); per.classList.toggle('on', k > 0); bs.forEach((b, i) => b.setAttribute('aria-pressed', i + 1 === k)); rows.forEach((g, i) => g.classList.toggle('lit', on[i]));
    cancelAnimationFrame(raf); const from = shown, to = k * 52, t0 = performance.now(), go = t => { const p = orb.reduced ? 1 : clamp((t - t0) / 520, 0, 1); shown = Math.round(from + (to - from) * (1 - (1 - p) ** 3)); sum.innerHTML = shown ? `<b>${shown}</b> workouts` : ''; if (p < 1) raf = requestAnimationFrame(go); }; go(t0);
  };
  per.addEventListener('click', e => { const b = e.target.closest('button'); if (!b) return; const want = GOOD[+b.dataset.q], fresh = !answered.has(20); lastTap = null; inputs().forEach((q, i) => { if ((fresh ? false : q.checked) !== want.includes(i)) q.click(); }); orb.emit('detent'); });
  view.react = () => requestAnimationFrame(put); requestAnimationFrame(put);
}
/* 017: one barbell, seen a little from the side. The longer you have trained, the more it carries */
function rack(y0) {
  const LOAD = [[0, 0, 0, 0], [.5, 0, 0, 0], [.74, 0, 0, 0], [1, 0, 0, 0], [1, .82, 0, 0], [1, 1, .78, .54]], vals = SCREENS[17].opts.map(q => keyOf(q.label)), R = 66, K = 20, T = 13;
  const C = [['#dcff7a', '#a6e22e', '#5c9412', '#7fbf1d', '#e9ffb0'], ['#50564a', '#2b2f27', '#121410', '#1d201a', '#a6e22e'], ['#f7f9f2', '#c3c9ba', '#757c6c', '#9aa190', '#ffffff'], ['#dcff7a', '#a6e22e', '#5c9412', '#7fbf1d', '#e9ffb0']];
  const defs = C.map((q, i) => `<linearGradient id="fa${i}" x1=".2" y1="0" x2=".7" y2="1"><stop stop-color="${q[0]}"/><stop offset=".5" stop-color="${q[1]}"/><stop offset="1" stop-color="${q[2]}"/></linearGradient><linearGradient id="fs${i}" x1="0" y1="0" x2="0" y2="1"><stop stop-color="${q[1]}"/><stop offset=".22" stop-color="${q[4]}"/><stop offset=".5" stop-color="${q[3]}"/><stop offset="1" stop-color="${q[2]}"/></linearGradient>`).join('') + '<linearGradient id="fm" x1="0" y1="0" x2="0" y2="1"><stop stop-color="#8d9385"/><stop offset=".25" stop-color="#fdfef9"/><stop offset=".55" stop-color="#a3a998"/><stop offset="1" stop-color="#43473c"/></linearGradient><radialGradient id="fg"><stop stop-color="#000" stop-opacity=".6"/><stop offset="1" stop-color="#000" stop-opacity="0"/></radialGradient>';
  const e = (k, f, x = 0) => `<ellipse cx="${x}" rx="${(K * k).toFixed(1)}" ry="${(R * k).toFixed(1)}" ${f}/>`;
  const plate = (x, i, s) => `<g transform="translate(${x} 0)"><g class="plt" data-i="${i}" style="--s:${s};--d:${i * 60}ms"><g class="sz">${e(1, `fill="url(#fs${i})"`, -T)}<rect x="${-T}" y="${-R}" width="${T}" height="${R * 2}" fill="url(#fs${i})"/>${e(1, `fill="url(#fa${i})"`)}${e(.965, `fill="none" stroke="${C[i][4]}" stroke-width="1" opacity=".55"`)}${e(.8, `fill="${C[i][2]}" opacity=".55"`)}${e(.78, `fill="url(#fa${i})"`, .8)}${e(.46, `fill="${C[i][2]}" opacity=".6"`)}${e(.44, `fill="url(#fa${i})"`, .7)}${e(.24, 'fill="url(#fm)"')}<path d="M${-K * .62} ${-R * .62}A${K * .88} ${R * .88} 0 0 1 ${K * .3} ${-R * .83}" fill="none" stroke="#fff" stroke-width="2.200" stroke-linecap="round" opacity=".5"/></g><rect x="0" y="-7" width="24" height="14" fill="url(#fm)"/></g></g>`;
  const X = [120, 138, 156, 172], cuff = x => `<g transform="translate(${x} 0)"><ellipse cx="-6" rx="4.500" ry="14" fill="#4b5044"/><rect x="-6" y="-14" width="6" height="28" fill="url(#fm)"/><ellipse rx="4.500" ry="14" fill="#c9cebf"/><ellipse rx="2.600" ry="8" fill="#8b9181"/></g>`;
  const g = lum(`<div class="rack" style="top:${y0 - 6}px" aria-hidden="true"><svg viewBox="-220 -85 440 170"><defs>${defs}</defs><ellipse cy="76" rx="200" ry="9" fill="url(#fg)"/><g><rect x="-208" y="-7" width="100" height="14" rx="3" fill="url(#fm)"/>${[3, 2, 1, 0].map(i => plate(-X[i], i, -1)).join('')}<rect x="-106" y="-4.600" width="212" height="9.200" fill="url(#fm)"/>${[-78, 34].map(x => `<rect x="${x}" y="-4.600" width="44" height="9.200" fill="url(#kn)"/>`).join('')}${cuff(-102)}<rect x="-102" y="-4.600" width="9" height="9.200" fill="url(#fm)"/>${cuff(104)}<rect x="104" y="-7" width="104" height="14" fill="url(#fm)"/><ellipse cx="208" rx="2.600" ry="7" fill="#dfe3d6"/>${[0, 1, 2, 3].map(i => plate(X[i], i, 1)).join('')}</g><pattern id="kn" width="3" height="3" patternUnits="userSpaceOnUse" patternTransform="rotate(45)"><path d="M0 0h3M0 0v3" stroke="#23261e" stroke-width=".9" opacity=".6"/></pattern></svg></div>`), ps = [...g.querySelectorAll('.plt')];
  const put = k => ps.forEach(p => { const H = LOAD[k][p.dataset.i]; p.classList.toggle('on', !!H); if (H) p.style.setProperty('--h', H); });
  view.react = v => put(vals.indexOf(v)); put(answered.has(17) ? vals.indexOf(A.history) : 0); return y0 + 176;
}
/* 005: one thing to decide, so one button: Connect sits where Continue always is, Skip is a quiet line under it.
   Above it, what would be read, as four small square scenes: a night, a scale, a week on foot, a heart. They are pictures, so they carry no numbers */
function reads(y0) {
  const cap = t => `<h3>${t}</h3>`;
  /* the week, in capsules */
  const H = [26, 40, 33, 52, 45, 65, 84], bx = k => 18 + k * 24.4, by = k => 114 - H[k], bars = H.map((q, k) => `<g class="pl" style="--i:${k}"><g class="ps"><rect x="${bx(k)}" y="${by(k)}" width="17" height="${q}" rx="8.500" fill="url(#gst)" opacity="${[.3, .38, .46, .56, .66, .8, 1][k]}"/></g></g>`).join('');
  const hop = H.map((q, k) => [bx(k) + 8.5, by(k)]);
  /* one walk: in from the left, over all seven, a rest on today, and out to the right. Each bar gives a little when the shoe lands */
  const WALK = 6200, land = k => (.36 + k * .42) * 1000 / WALK, kf = [{ offset: 0, transform: `translate(-26px,${by(0) + 14}px) rotate(-6deg)`, easing: 'cubic-bezier(.2,.6,.5,1)' }];
  hop.forEach(([x, y], k) => { const [u, w] = k ? hop[k - 1] : [-26, by(0) + 14], a = k ? land(k - 1) : 0, b = land(k); if (k) kf.push({ offset: a + (b - a) * .22, transform: `translate(${u}px,${w}px) rotate(0deg)`, easing: 'cubic-bezier(.2,.6,.5,1)' }); kf.push({ offset: a + (b - a) * .62, transform: `translate(${(x + u) / 2 + 2}px,${Math.min(y, w) - 19}px) rotate(-13deg)`, easing: 'cubic-bezier(.5,0,.85,.6)' }, { offset: b, transform: `translate(${x}px,${y}px) rotate(0deg)`, easing: 'ease-out' }); });
  const [ex, ey] = hop[6]; kf.push({ offset: .86, transform: `translate(${ex}px,${ey}px) rotate(0deg)`, easing: 'cubic-bezier(.2,.6,.5,1)' }, { offset: .91, transform: `translate(${ex + 20}px,${ey - 20}px) rotate(-10deg)`, easing: 'cubic-bezier(.5,0,.85,.6)' }, { offset: .97, transform: `translate(${ex + 52}px,${ey + 22}px) rotate(10deg)` }, { offset: 1, transform: `translate(${ex + 52}px,${ey + 22}px)` });
  const MO = 'M101 61A46 46 0 1 0 134 127A38 38 0 0 1 101 61Z';
  const HB = 'M0 27C-5 23 -31 7 -31 -10C-31 -21 -24 -28 -15.500 -28C-9 -28 -3 -24.500 0 -20C3 -24.500 9 -28 15.500 -28C24 -28 31 -21 31 -10C31 7 5 23 0 27Z';
  const g = lum(`<div class="reads" style="top:${y0 + 5}px" aria-hidden="true">
    <section class="rd slp" style="--i:0"><svg viewBox="0 0 199 199"><defs>
      <linearGradient id="gmo" x1=".05" y1=".15" x2=".85" y2=".95"><stop stop-color="#fffbe6"/><stop offset=".38" stop-color="#ffe493"/><stop offset=".75" stop-color="#ffc04d"/><stop offset="1" stop-color="#ee8f2c"/></linearGradient><clipPath id="cmo"><path d="${MO}"/></clipPath><filter id="bl4" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="5"/></filter></defs>
      ${[[34, 76, 3.2], [60, 158, 2.6], [172, 120, 3], [146, 152, 2.2], [26, 128, 2]].map(([x, y, r], k) => `<path class="st5" style="--k:${k}" transform="translate(${x} ${y}) scale(${r})" d="M0 -1.700Q.180 -.180 1.700 0Q.180 .180 0 1.700Q-.180 .180 -1.700 0Q-.180 -.180 0 -1.700Z"/>`).join('')}
      <g class="mo"><path class="ha" d="${MO}"/><path d="${MO}" fill="url(#gmo)"/><g clip-path="url(#cmo)"><path d="${MO}" transform="translate(9 7)" fill="none" stroke="#c9661a" stroke-width="13" opacity=".34" filter="url(#bl4)"/><path d="M57 80A46 46 0 0 0 78 147" fill="none" stroke="#fff" stroke-width="7" stroke-linecap="round" opacity=".75" filter="url(#bl4)"/><g fill="#d98a35" opacity=".28"><circle cx="66" cy="93" r="6"/><circle cx="75" cy="121" r="8.500"/><circle cx="97" cy="137" r="5"/><circle cx="59" cy="112" r="3.200"/></g></g></g>
      ${[0, 1, 2].map(k => `<path class="zz" style="--k:${k}" d="M-9 -10H9L-9 10H9"/>`).join('')}</svg>${cap('Sleep')}</section>
    <section class="rd wgt" style="--i:1"><canvas></canvas>${cap('Weight')}</section>
    <section class="rd stp" style="--i:2"><svg viewBox="0 0 199 156"><defs><linearGradient id="gst" gradientUnits="userSpaceOnUse" x1="0" x2="0" y1="30" y2="116"><stop stop-color="#ffe2ae"/><stop offset=".4" stop-color="#ffab4d"/><stop offset="1" stop-color="#f2701d"/></linearGradient></defs><g>${bars}</g></svg><div class="sh">${icon('shoe')}</div>${cap('Steps')}</section>
    <section class="rd hrt" style="--i:3"><svg viewBox="-99.500 -108 199 199"><defs><radialGradient id="ghe" gradientUnits="userSpaceOnUse" cx="0" cy="-12" r="34"><stop stop-color="#ff7d97"/><stop offset=".30" stop-color="#f83c63"/><stop offset="1" stop-color="#e32a54"/></radialGradient></defs><g class="hb"><path class="h0" d="${HB}"/><path class="h1" d="${HB}"/></g></svg>${cap('Heart')}</section></div>`);
  dials(g);
  const sh = $('.sh', g); sh.style.transform = `translate(${ex}px,${ey}px)`;
  if (!orb.reduced) { const T = { duration: WALK, delay: 1300, iterations: Infinity, fill: 'backwards' }; sh.animate(kf, T); g.querySelectorAll('.ps').forEach((q, k) => { const a = land(k); q.animate([{ offset: 0, transform: 'none' }, { offset: a - .004, transform: 'none', easing: 'ease-out' }, { offset: a + .016, transform: 'translateY(4px)', easing: 'cubic-bezier(.3,0,.3,1)' }, { offset: a + .075, transform: 'none' }, { offset: 1, transform: 'none' }], T); }); }
  view.react = () => {}; return y0;
}
/* the scale: its marks swing past a fixed pointer. Whatever stands under the pointer is the brightest and the largest */
function dials(g) {
  const mine = view, K = clamp(scale * (devicePixelRatio || 1), 1, 3), c = $('.wgt canvas', g), b = c.getContext('2d'); c.width = c.height = 199 * K; let t = 0, last = 0;
  const run = now => {
    if (view !== mine) return; requestAnimationFrame(run); if (last && (orb.reduced || document.hidden)) return; t += Math.min(.05, (now - last) / 1000 || .016); last = now; b.setTransform(K, 0, 0, K, 0, 0); b.clearRect(0, 0, 199, 199); b.fillStyle = '#fff';
    const turn = 1.9 * Math.sin(t * .55) + .8 * Math.sin(t * .93 + 1), STEP = .265, m = Math.round(turn);
    for (let i = m - 6; i <= m + 6; i++) { const u = i - turn, th = u * STEP, f = Math.abs(u); if (Math.abs(th) > 1.42) continue; const L = 9 + 13 * Math.exp(-f * f / 3.2), w = 1.7 + 3.2 * Math.exp(-f * f / 2.6); b.save(); b.translate(99.5, 164); b.rotate(th); b.globalAlpha = clamp(.15 + .85 * Math.exp(-f * f / 3.4), 0, 1); const G = b.createLinearGradient(0, -74 - L, 0, -74 + L); G.addColorStop(0, '#f0ffbe'); G.addColorStop(.45, '#c3ff3d'); G.addColorStop(1, '#6fc21a'); b.fillStyle = G; b.beginPath(); b.ellipse(0, -74, w, L, 0, 0, TAU); b.fill(); b.restore(); }
    b.globalAlpha = 1; b.fillStyle = '#fff'; b.font = '700 21px Jakarta, sans-serif'; b.textAlign = 'center'; b.fillText('kg', 99.5, 147); b.fillStyle = '#fff'; b.beginPath(); b.moveTo(93.500, 52); b.lineTo(105.500, 52); b.lineTo(99.5, 60.500); b.closePath(); b.fill();
  }; requestAnimationFrame(run);
}
/* the answer to 005: the app shows the real permission sheet. What it finds is filled in on the next screens, to be confirmed */
async function health(v) {
  if (view.sent) return; const mine = view; mine.sent = 1; reached = Math.max(reached, 5); if (v === 'Allow') { view.dataset.lines = '1'; blend($('span', cta), 'Connecting'); orb.emit('detent'); }
  const r = v === 'Allow' ? await NATIVE.ask('health') : { ok: false }; if (view !== mine) return; A.health = r.ok ? 'Allow' : 'Not now'; mark1(5); if (!r.ok) { show(6, 1); return; }
  if (r.weightKg > 0) A.weight = clamp(r.weightKg, 30, 240); if (r.heightCm > 0) A.height = clamp(Math.round(r.heightCm), 100, 250); if (/^\d{4}-\d\d-\d\d/.test(r.born || '')) { const q = r.born.slice(0, 10).split('-').map(Number); A.born = [q[0], q[1] - 1, q[2]]; }
  mine.react('Allow'); blend($('span', cta), 'Connected'); orb.emit('detent'); setTimeout(() => { if (view === mine) show(6, 1); }, orb.reduced ? 600 : 1000);
}
/* 021: one timer you can turn; the pills below are the same six stops */
function timer(y0) {
  const M = [30, 45, 60, 75, 90, 105], mine = view, vals = SCREENS[21].opts.map(q => keyOf(q.label));
  const g = lum(`<div class="timer" style="top:${y0 - 4}px" aria-hidden="true"><div class="arc"></div><svg viewBox="0 0 260 260">${Array.from({ length: 60 }, (_, i) => `<path d="M130 3v${i % 5 ? 5 : 9}" transform="rotate(${i * 6} 130 130)" class="${i % 5 ? '' : 'big'}"/>`).join('')}<circle class="cap" cx="130" cy="24" r="6.500"/><g class="knob"><circle cx="130" cy="24" r="12.500"/><circle class="in" cx="130" cy="24" r="4.500"/></g></svg><p><b></b><small>min</small></p></div>`), num = $('b', g), tk = [...g.querySelectorAll('path')]; let shown = 0, raf = 0;
  const put = (i, ghost) => { const m = M[i]; g.style.setProperty('--m', m); g.classList.toggle('ghost', ghost); g.classList.toggle('three', i === 5); tk.forEach((q, k) => q.classList.toggle('lit', !ghost && k <= m / 2)); cancelAnimationFrame(raf); const a = shown || m, t0 = performance.now(), go = now => { const p = orb.reduced ? 1 : clamp((now - t0) / 320, 0, 1), v = Math.round(a + (m - a) * (1 - (1 - p) ** 3)); shown = v; num.innerHTML = v + (i === 5 ? '<sup>+</sup>' : ''); if (p < 1) raf = requestAnimationFrame(go); }; go(t0); };
  view.react = v => put(vals.indexOf(v), false); if (answered.has(21)) put(vals.indexOf(A.session), false); else put(2, true);
  let on = false; const turn = e => { const r = g.getBoundingClientRect(), a = Math.atan2(e.clientX - r.left - r.width / 2, -(e.clientY - r.top - r.height / 2)), m = ((a / TAU + 1) % 1) * 120; let i = 0; M.forEach((q, k) => { if (Math.abs(q - m) < Math.abs(M[i] - m)) i = k; }); if (m < 8) i = A.session === '105+ min' ? 5 : 0; const inp = mine.querySelectorAll('.drop input')[i]; if (!inp.checked) { lastTap = null; inp.click(); orb.emit('detent'); } };
  g.addEventListener('pointerdown', e => { on = true; g.setPointerCapture(e.pointerId); turn(e); }); g.addEventListener('pointermove', e => { if (on) turn(e); }); for (const x of ['pointerup', 'pointercancel']) g.addEventListener(x, () => { on = false; });
  return y0 + 272;
}
/* 024: the sore spot up close; its glow follows the slider */
function closeUp(hurt, y0, pitch) {
  const H = 668 - y0 - hurt.length * pitch, sex = mySex(), known = hurt.filter(h => HURT_BONE[h]); if (H < 140 || !known.length) return y0;
  const sol = posed('stand', .8, sex), at = known.flatMap(h => HURT_BONE[h].map(b => V3.a(sol.P[BONE[b]], h === 'Knee' ? [0, -.25, 0] : h === 'Neck' ? [0, .3, 0] : [0, 0, 0]))), y1 = Math.max(...at.map(p => p[1])), yb = Math.min(...at.map(p => p[1])), xw = Math.max(...at.map(p => Math.abs(p[0]))), s = clamp(Math.min((H - 20) / (y1 - yb + 4.4), 175 / (xw + 1.3)), 8, 52), back = known.every(h => h === 'Back');
  const box = { x: 220, y: y0 + (H - 14) / 2, w: 408, h: H - 14, r: 26 }; body(null, box.x, box.y, box.w, box.h, { kind: 3, delay: .05 });
  const f = cast.add({ pose: 'stand', s, cy: (y1 + yb) / 2, x: 220, y: box.y, yaw: back ? Math.PI : 0, sex, clip: box, sway: .16, delay: .2, rate: .8, pitch: 0 }); f.step = (q, dt) => { q.spots = known.flatMap(h => spotsOf(h, sex).map(o => ({ ...o, i: 0 + (q['i' + h] = (q['i' + h] ?? 0) + (.22 + .078 * (A.pain[h] ?? 5) - (q['i' + h] ?? 0)) * Math.min(1, dt * 6)) }))); };
  return y0 + H;
}
/* 002, 004: the same line of light, under your words. Every letter sends a ripple along it, and it moves with your voice. */
function ribbon(top, live) {
  const mine = view, c = lum(`<canvas class="ribbon" style="top:${top}px" aria-hidden="true"></canvas>`), g = c.getContext('2d'); let t = 0, last = 0, on = 0, v = 0;
  const yAt = x => { const e = Math.sin(clamp((x - 60) / 320, 0, 1) * Math.PI); return 45 + e * (Math.sin(x * .02 - t * .7) * 2.2 + Math.sin(x * .07 - t * 5) * v * 14); };
  const draw = now => {
    if (view !== mine) return; requestAnimationFrame(draw); const dt = Math.min(.05, (now - last) / 1000 || .016); last = now; if (stopped || document.hidden) return; if (!orb.reduced) t += dt; on += ((live() ? 1 : 0) - on) * Math.min(1, dt * 4); v += (mic.level() - v) * .3;
    const K = Math.min(3, scale * (devicePixelRatio || 1)), w = Math.round(440 * K), h = Math.round(90 * K); if (c.width !== w || c.height !== h) { c.width = w; c.height = h; } g.setTransform(K, 0, 0, K, 0, 0); g.clearRect(0, 0, 440, 90); g.lineCap = g.lineJoin = 'round';
    const q = g.createLinearGradient(60, 0, 380, 0); q.addColorStop(0, '#c3ff3d00'); q.addColorStop(.5, '#c3ff3d'); q.addColorStop(1, '#c3ff3d00'); g.beginPath(); for (let x = 60; x <= 380; x += 4) x === 60 ? g.moveTo(x, yAt(x)) : g.lineTo(x, yAt(x));
    g.strokeStyle = q; g.globalAlpha = .8 * on;                        // only there while the microphone listens
    g.lineWidth = 1.4; g.stroke(); g.globalAlpha = 1;
  }; requestAnimationFrame(draw); return () => {};
}

/* 001: WAVE lights up in place, then its greeting fades in once. Nothing else moves but its breath */
function greet() {
  const [hi, h, sub] = view.children, EASE = 'cubic-bezier(.16,.8,.24,1)'; sub.style.opacity = 1; if (orb.reduced) return;
  const cut = e => { e.setAttribute('aria-label', e.textContent); e.innerHTML = e.textContent.split(' ').map(w => `<span aria-hidden="true">${esc(w)}</span>`).join(' '); return [...e.children]; };
  hi.animate([{ opacity: 0, letterSpacing: '9px' }, { opacity: 1, letterSpacing: '0px' }], { duration: 900, easing: EASE, fill: 'backwards' });
  cut(h).forEach((w, i) => w.animate([{ opacity: 0, transform: 'translateY(22px) scale(.96)', filter: 'blur(10px)' }, { opacity: 1, transform: 'none', filter: 'blur(0)' }], { duration: 820, delay: 160 + i * 130, easing: EASE, fill: 'backwards' }));
  cut(sub).forEach((w, i) => w.animate([{ opacity: 0, transform: 'translateY(8px)' }, { opacity: 1, transform: 'none' }], { duration: 520, delay: 620 + i * 24, easing: EASE, fill: 'backwards' }));
}

/* runs right after a question is built */
const PT = paths({ light, el, $, esc, icon, lum, body, cast, orb, liq, phone, BUILD, SHAPE, keyOf, MONTHS, hurts, picker, mark1, daily, sex: mySex, get A() { return A; }, get view() { return view; }, get answered() { return answered; }, get scale() { return scale; }, set bottom(v) { bottom = v; } });
const EN = ends({ finish: q => finish(q), promo: () => { const d = A.promo && PR.deal(A.bought, A.promo); return d ? d.was ? `WAVE is fully unlocked. ${A.promo} saved you ${money(d.saved)}.` : `WAVE is fully unlocked. ${CODES[A.promo].t} with ${A.promo}.` : ''; }, el, $, esc, icon, orb, phone, cta, setCta, blend, show, MONTHS, scene: backdrop, head: t => { chapter.textContent = t; }, get A() { return A; }, get view() { return view; }, get scale() { return scale; } }, PT);
const SCENE = {
  2(v, y) { const inp = $('.field input', v), size = () => { const L = (inp.value || inp.placeholder).length; inp.style.fontSize = (L < 11 ? 46 : L < 15 ? 38 : 29) + 'px'; }; size(); view.react = size; bottom = y + 130; },
  4(v, y) { const inp = $('textarea', v), size = () => { inp.style.fontSize = (inp.value || inp.placeholder).length > 52 ? '27px' : '34px'; inp.style.height = 'auto'; inp.style.height = Math.min(132, inp.scrollHeight) + 'px'; }; ribbon(y - 4, () => mic.stream); requestAnimationFrame(size); view.react = size; bottom = y + 160; },
  7(v, y) { backdrop.innerHTML = [118, 322].map(x => `<i class="aura" style="left:${x}px;top:${y - 249}px"></i><i class="pad" style="left:${x}px;top:${y - 111}px;--w:140px"></i>`).join(''); const q = [...backdrop.children]; view.react = k => q.forEach((e, i) => e.classList.toggle('on', k === (i < 2 ? 'Male' : 'Female'))); if (answered.has(7)) view.react(A.sex); },
  23(v, y) {
    const sex = mySex(), f = cast.add({ pose: 'stand', cy: .7, x: 292, y: y - 206, s: sex === 'f' ? 22.4 : 21, yaw: 0, sex, sway: .13, delay: .15, rate: .8, lit: {} }); backdrop.innerHTML = `<i class="beam" style="left:292px;top:${y - 210}px"></i><i class="pad" style="left:292px;top:${y - 20}px;--w:170px"></i>`; let face = 0; const lv = {};
    f.step = (q, dt) => { const has = answered.has(23) ? A.injuries : []; q.spots = []; for (const h in HURT_BONE) { lv[h] = (lv[h] || 0) + ((has.includes(h) ? .78 + .16 * Math.sin(cast.t * 2.4) : 0) - (lv[h] || 0)) * Math.min(1, dt * 6); if (lv[h] > .01) q.spots.push(...spotsOf(h, sex).map(o => ({ ...o, i: lv[h] }))); } q.turn += (face - q.turn) * Math.min(1, dt * 4.5); };
    view.react = k => { const h = A.injuries; face = k === 'Back' && h.includes('Back') ? Math.PI : k === 'None' || (h.includes('Back') && h.length === 1) === false ? 0 : face; };
    const pad = lum(`<div class="touch" style="left:180px;top:${y - 384}px;width:232px;height:384px" aria-hidden="true"></div>`); pad.addEventListener('click', e => { const [px, py] = pt(e), sol = posed('stand', f.t, sex); let best = null, bd = 40; for (const h in HURT_BONE) for (const b of HURT_BONE[h]) { const [x, yy] = onScreen(f, sol, sol.P[BONE[b]]), d = Math.hypot(x - px, yy - py); if (d < bd) { bd = d; best = h; } } if (best) view.querySelector(`input[value="${best}"]`)?.click(); });
  }
};
/* which muscles this plan leans on */
const focus = () => { const by = { 'Lose Fat': { quads: 1, glutes: 1, abs: 1, lats: .45, hams: .4 }, 'Gain Muscle': { chest: 1, shoulders: 1, lats: 1, quads: .5, biceps: .5, glutes: .4 }, 'Recomposition': { chest: 1, lats: 1, quads: 1, abs: .4, shoulders: .4, glutes: .4 }, 'Lifestyle': { abs: .8, glutes: .8, lats: .4 }, 'Maintain': { chest: .6, lats: .6, quads: .6 } }; return by[A.goal] || by.Recomposition; };
const soreSpots = i => A.injuries.flatMap(h => spotsOf(h, mySex()).map(o => ({ ...o, i }))).slice(0, 10);
const asleep = () => { let m = (A.wake[0] * 60 + A.wake[1]) - (A.bed[0] * 60 + A.bed[1]); m = (m + 1440) % 1440; return [Math.floor(m / 60), m % 60]; };
const dots7 = () => ORDER.day.map(d => `<i class="${A.days.includes(d) ? 'on' : ''}">${d[0]}</i>`).join('');

/* 040: the paywall. Name, prices and trial as on the shipped offer screen. Nothing here takes a payment. */
/* filled from the store, see NATIVE.priced. The paywall waits for it */
const PLANS = { product: 'FLOWW Premium', year: 0, month: 0, trialDays: 0, code: 'USD', locale: 'en-US' };
const money = (v, dec = v % 1 !== 0) => { try { return new Intl.NumberFormat(PLANS.locale, { style: 'currency', currency: PLANS.code, currencyDisplay: 'narrowSymbol', minimumFractionDigits: dec ? 2 : 0, maximumFractionDigits: dec ? 2 : 0 }).format(v); } catch { return PLANS.code + ' ' + (dec ? v.toFixed(2) : v); } }, save = () => { const s = Math.floor((1 - PLANS.year / (PLANS.month * 12)) * 100); return s > 0 ? s : 0; }, badge = () => save() ? `Save ${save()}%` : '', trial = () => PLANS.trialDays > 0 ? `${PLANS.trialDays} days free` : '';
const perYear = () => `${trial() ? trial() + ', then ' : ''}${money(PLANS.year)} a year. Cancel anytime.`, perMonth = () => `${trial() ? trial() + ', then ' : ''}${money(PLANS.month)} a month. Cancel anytime.`;
const PERKS = [
  ['gym', 'Gym days that add up', 'Sets and loads picked for you'], ['snap', 'Snap it. Logged.', 'AI food logging, calories and macros'], ['gymrings', 'Calisthenics, skill by skill', 'From one strict push-up to the next'], ['week', 'A plan with your name on it', 'Your goal, your days, your gear'],
  ['lotus', 'Yoga that undoes the day', 'Short flows for stiff, slow mornings'], ['chat', 'A coach that answers back', 'Swap a move, cut a session, just ask'], ['moon', 'Bad night? Lighter day.', 'Sleep and stress shape your session'], ['shield', 'Sore spot rests. You don\u2019t.', 'Injuries protected, the rest still trains'],
  ['bowl', 'Food you would actually eat', 'Your diet, your allergies, your taste'], ['plane', 'Travelling? Still training.', 'No-equipment sessions for the road'], ['muscle', 'See every muscle you worked', 'Front, back and what comes next'], ['chart', 'Watch your line climb', 'Strength, weight and sleep in one place']];
/* one line turns into another: old words lift away, new ones settle in, and digits roll up one after the other */
function blend(node, text) {
  const old = node.querySelector('.gone') ? node.dataset.t : node.textContent; if (old === text) return; node.dataset.t = text; if (!old || orb.reduced || view.dataset.lines !== '1') { node.textContent = text; return; }
  const E = 'cubic-bezier(.2,.75,.25,1)', gh = document.createElement('i'); gh.className = 'gone'; gh.textContent = old; gh.setAttribute('aria-hidden', 'true'); let d = 0;
  node.innerHTML = text.split(/(\s+)/).map(w => /\d/.test(w) ? `<b class="roll">${[...w].map(q => /\d/.test(q) ? `<u>${q}</u>` : esc(q)).join('')}</b>` : w.trim() ? `<s>${esc(w)}</s>` : ' ').join(''); node.append(gh);
  gh.animate([{ opacity: 1, transform: 'translate(-50%,0)', filter: 'blur(0)' }, { opacity: 0, transform: 'translate(-50%,-7px)', filter: 'blur(5px)' }], { duration: 340, easing: 'ease-in-out', fill: 'forwards' });
  node.querySelectorAll('s').forEach((w, i) => w.animate([{ opacity: 0, transform: 'translateY(7px)', filter: 'blur(5px)' }, { opacity: 1, transform: 'none', filter: 'blur(0)' }], { duration: 480, delay: 70 + i * 28, easing: E, fill: 'backwards' }));
  node.querySelectorAll('.roll').forEach(w => { w.animate([{ opacity: 0 }, { opacity: 1 }], { duration: 300, delay: 70, fill: 'backwards' }); w.querySelectorAll('u').forEach(q => q.animate([{ transform: 'translateY(105%)', opacity: 0 }, { transform: 'none', opacity: 1 }], { duration: 560, delay: 70 + d++ * 55, easing: E, fill: 'backwards' })); });
  clearTimeout(node.blendT); node.blendT = setTimeout(() => { if (node.dataset.t === text && node.contains(gh)) node.textContent = text; }, 1100);
}
const PR = promos({ el, $, esc, orb, phone, get view() { return view; }, get scale() { return scale; } }, PLANS, money);
function paywall(v) {
  v.innerHTML = `<button class="glass x" aria-label="Close"><svg viewBox="0 0 24 24"><path d="M7 7l10 10M17 7 7 17"/></svg></button><div class="pcode"><button class="glass pc1">${PR.TK}<span>Promo code</span></button><button class="pc2" aria-label="Remove code"><svg viewBox="0 0 16 16"><path d="M4.500 4.500l7 7M11.500 4.500l-7 7"/></svg></button></div>
  <h2>Start week 1 today</h2><p class="sub">${esc(PLANS.product)} keeps your plan moving with your body, your food and your week.</p>
  <div class="perks" tabindex="0" aria-label="What you get">${[0, 1].map(k => `<ul ${k ? 'aria-hidden="true"' : ''}>${PERKS.map(([i, t, d]) => `<li><i class="tl">${icon(i)}</i><div><b>${t}</b><p>${d}</p></div></li>`).join('')}</ul>`).join('')}</div>
  <fieldset class="hit plans"><legend>Choose a plan</legend></fieldset><p class="bill" aria-live="polite"></p><p class="legal"><button>Terms</button><button>Privacy</button><button class="re">Restore purchases</button></p>`;
  const box = $('.plans', v), P = [['year', 'Annual', `${trial() ? trial() + ' · that is' : 'that is just'}<br>${money(PLANS.code === 'INR' || PLANS.year / 12 > 100 ? Math.floor(PLANS.year / 12) : Math.floor(PLANS.year / 12 * 100) / 100)}/month`, money(PLANS.year)], ['month', 'Monthly', `${trial() ? trial() + ', then' : 'billed'}<br>month to month`, money(PLANS.month)]], ds = []; let pick = 'year';
  P.forEach(([k, t, d, p], i) => { const l = el(`<label class="drop plan"><input type="radio" name="plan" value="${k}" ${k === pick ? 'checked' : ''}><b>${t}</b><small>${d}</small><strong><span>${p}</span><del></del></strong><em>${i ? '' : badge()}</em></label>`); box.append(l); ds.push(body(l, i ? 324.5 : 115.5, 721 + L.flex, 199, 148, { kind: 6, fillT: k === pick ? 1 : 0, delay: .3 + i * .07 })); });
  v.refit = () => ds.forEach((q, i) => { q.y = 721 + L.flex; labs[i].style.top = q.y - 74 + 'px'; });
  const labs = [...box.querySelectorAll('.plan')], got = k => PR.deal(k, A.promo), bill = $('.bill', v), pc = $('.pcode', v), pt1 = $('.pc1 span', pc);
  const sync = () => { const d = got(pick); ds.forEach((q, i) => { q.fillT = P[i][0] === pick ? 1 : 0; }); blend(bill, d ? d.bill : pick === 'year' ? perYear() : perMonth()); blend($('span', cta), d?.cta || (trial() ? `Try for ${money(0, true)}` : 'Subscribe')); chip(); };
  /* top right: an invitation, or the code you are using */
  const chip = () => { const on = !!A.promo, t = on ? A.promo : 'Promo code'; pc.classList.toggle('on', on); pc.classList.toggle('off', on && !got(pick)); if (pt1.textContent !== t) { pt1.textContent = t; if (!orb.reduced && v.dataset.lines) pt1.animate([{ opacity: 0, transform: 'translateY(6px)' }, { opacity: 1, transform: 'none' }], { duration: 380, easing: 'cubic-bezier(.2,.9,.3,1)' }); } };
  /* each plan wears its own price: the new one rolls in, the old one stays beside it, crossed out */
  const wear = pop => labs.forEach((l, i) => { const d = got(P[i][0]), s = $('small', l), h = d ? d.sub : P[i][2]; if (s.dataset.h !== h) { if (s.dataset.h && !orb.reduced) s.animate([{ opacity: 0 }, { opacity: 1 }], { duration: 400 }); s.dataset.h = h; s.innerHTML = h; } blend($('strong span', l), d ? money(d.now) : P[i][3]); $('del', l).textContent = d?.was ? money(d.was) : ''; const e = $('em', l), t = d ? d.tag : i ? '' : badge(); if (e.textContent !== t) { e.textContent = t; if (pop && t && !orb.reduced) e.animate([{ transform: 'scale(.3)', opacity: 0 }, { transform: 'scale(1.14)', opacity: 1, offset: .55 }, { transform: 'none' }], { duration: 480, easing: 'ease-out' }); } l.classList.toggle('deal', !!d); });
  const mark2 = k => { pick = k; labs.forEach((l, i) => { $('input', l).checked = P[i][0] === k; }); };
  $('.pc1', pc).addEventListener('click', () => { if (A.promo && !got(pick)) { mark2(CODES[A.promo].plan); sync(); return; } if (!A.promo && NATIVE.cfg.promo === 'store') { v.buyCode(); return; } if (!A.promo) PR.open(v, { pick: () => pick, at: k => [k === 'year' ? 115.5 : 324.5, 721 + L.flex], land: k => { if (k !== pick) { mark2(k); ds.forEach((q, i) => { q.fillT = P[i][0] === k ? 1 : 0; }); } }, price: (c, k) => { A.promo = c; mark2(k); wear(true); sync(); liq.shine(ds[P.findIndex(q => q[0] === k)]); orb.emit('reveal'); } }); });
  $('.pc2', pc).addEventListener('click', () => { A.promo = null; wear(true); sync(); orb.emit('detent'); }); wear();
  box.addEventListener('change', e => { pick = e.target.value; const i = P.findIndex(q => q[0] === pick); ds[1 - i].fill.w = 6.5; ds[i].fill.w = 26; liq.shine(ds[i]); sync(); orb.play('nod', .05); orb.emit('detent'); }); box.querySelectorAll('.plan').forEach((q, i) => q.addEventListener('pointerdown', () => { if (P[i][0] === pick && ds[i].beam == null) liq.shine(ds[i], true); })); liq.shine(ds[0]); setTimeout(() => { sync(); v.dataset.lines = '1'; }, 0);
  if (NATIVE.cfg.promo === 'off') pc.remove();
  /* iPhone: the App Store's own code sheet (promo: 'store') */
  v.buyCode = async () => { if (v.wait) return; v.wait = 1; const r = await NATIVE.ask('redeem'); if (view !== v) return; v.wait = 0; if (r.ok) won(r.plan); else if (!r.cancelled && r.message) note(r.message); };
  /* the store's own sheet does the buying. Only a real yes opens the member card */
  const won = k => { A.bought = k === 'month' ? 'month' : 'year'; orb.play('proud'); orb.emit('reveal'); show(41, 1); }, note = t => { v.dataset.lines = '1'; blend(bill, t); };
  v.buy = async () => { if (v.wait) return; v.wait = 1; v.classList.add('wait'); const was = $('span', cta).textContent; blend($('span', cta), 'One moment'); const r = await NATIVE.ask('purchase', { plan: pick, promo: A.promo && got(pick) ? A.promo : null }); if (view !== v) return; v.wait = 0; v.classList.remove('wait'); if (r.ok) { won(r.plan || pick); return; } blend($('span', cta), was); if (!r.cancelled) note(r.message || 'The payment did not go through. Please try again.'); };
  if (NATIVE.cfg.paywallClose === false) $('.x', v).remove(); else $('.x', v).addEventListener('click', () => { if (!v.wait) finish(false); });
  $('.re', v).addEventListener('click', async () => { if (v.wait) return; v.wait = 1; note('Looking for your purchase'); const r = await NATIVE.ask('restore'); if (view !== v) return; v.wait = 0; if (r.ok) { won(r.plan); return; } note(r.cancelled ? (pick === 'year' ? perYear() : perMonth()) : r.message || 'There is no purchase to restore on this account.'); });
  v.querySelectorAll('.legal button:not(.re)').forEach(b => b.addEventListener('click', () => NATIVE.tell('link', { to: b.textContent.toLowerCase() })));
  /* the list never ends. It rolls by itself; drag, flick or wheel it up or down whenever you like */
  const list = $('.perks', v), rail = el('<div class="rail2"></div>'); rail.append(...list.children); list.append(rail); let y = 0, vel = 0, hold = null, rest = 0, was = performance.now();
  list.addEventListener('pointerdown', e => { hold = { y: e.clientY, at: e.timeStamp }; vel = 0; list.setPointerCapture(e.pointerId); });
  list.addEventListener('pointermove', e => { if (!hold) return; const d = (hold.y - e.clientY) / scale, dt = Math.max(4, e.timeStamp - hold.at) / 1000; y += d; vel = vel * .5 + d / dt * .5; hold = { y: e.clientY, at: e.timeStamp }; });
  const free = e => { if (!hold) return; if (e.timeStamp - hold.at > 90) vel = 0; vel = clamp(vel, -2600, 2600); hold = null; rest = performance.now() + 900; }; for (const e of ['pointerup', 'pointercancel']) list.addEventListener(e, free);
  list.addEventListener('wheel', e => { e.preventDefault(); y += e.deltaY / scale; vel = 0; rest = performance.now() + 900; }, { passive: false });
  list.addEventListener('keydown', e => { const d = { ArrowDown: 78, ArrowUp: -78, PageDown: 234, PageUp: -234 }[e.key]; if (d) { e.preventDefault(); vel = d * 3.4; rest = performance.now() + 1400; } });
  const roll = now => { if (view !== v) return; const dt = Math.min(.05, (now - was) / 1000), h = rail.firstElementChild.offsetHeight; was = now; if (!hold) { y += vel * dt; vel *= Math.exp(-dt * 3.4); if (now > rest && !orb.reduced) y += dt * 34 * clamp((now - rest) / 500, 0, 1); } if (h) { y = ((y % h) + h) % h; rail.style.transform = `translate3d(0,${(-y).toFixed(2)}px,0)`; } requestAnimationFrame(roll); }; requestAnimationFrame(roll);
}

/* ---------- views ---------- */
/* one height for every question, so the title stays exactly where it is from screen to screen */
const LOW = 44;
const talk = (t, i0 = 0) => t.split(' ').map((w, i) => `<span class="w" style="--i:${i + i0}">${esc(w)}</span>`).join(' ');
function build(n) {
  PT.dress(n); const s = SCREENS[n], v = el(`<section class="view v${String(n).replace('.', '_')} ${s.like ? 'v' + s.like : ''}"></section>`); view = v; wear(v); views.append(v); mine = []; backdrop.innerHTML = '';
  if (n === 1) v.innerHTML = `<p class="hi">WELCOME TO FLOWW</p><h2>Hi, I'm WAVE</h2><p class="bubble1">Your AI coach. I'll guide you from here and build a plan around your body, your training and your food.</p>`;
  else if (n === 37) v.innerHTML = `<h2>WAVE is thinking...</h2><ul>${s.lines.map(l => `<li><i><svg viewBox="0 0 12 12"><path d="M1.800 6.400 4.700 9.100 10.200 3.200"/></svg></i>${l}</li>`).join('')}</ul>`;
  else if (n === 38) {
    const nm = esc(first()), P = PT.plan(), d = P.days, tick = '<svg viewBox="0 0 24 24"><path pathLength="1" d="M6.600 12.700l3.700 3.700 7.300-8.300"/></svg>', trains = [].concat(A.days).map(q => q.slice(0, 3)), plays = PT.sports().length ? A.sportDays.map(q => q.slice(0, 3)) : []; v.plan = P;
    /* Copy comes from the shipped screen, one version for each path */
    v.innerHTML = `<p class="eye">YOUR FLOWW BLUEPRINT</p><h2>${nm}'s Blueprint</h2><p class="sub">${nm.length > 14 ? 'Your' : nm + ', your'} starting point is set</p>
    <div class="cards hit" tabindex="0" aria-label="Your blueprint">
    <section class="card prog3"><h3>Your program</h3><dl><div><dt>Training</dt><dd class="${P.name.length > 20 ? 'sm' : ''}">${esc(P.name)}</dd></div>${P.own ? '<div><dt>Logging mode</dt><dd class="sm">You lead, WAVE tracks and fuels you</dd></div>' : `<div><dt>A week</dt><dd>${d} day${d === 1 ? '' : 's'}${P.extra ? ` <small>+${P.extra} optional</small>` : ''}</dd></div><div><dt>Per session</dt><dd>${esc(A.session)}</dd></div>`}${A.train === 'Calisthenics' ? `<div><dt>First skill</dt><dd class="sm">${esc(A.skill1)}</dd></div>` : `<div><dt>${hurts().length ? '<i class="sore"></i>' : ''}To protect</dt><dd>${guard()}</dd></div>`}</dl></section>
    <section class="card wk3" aria-label="Your week">${DAY3.map((q, i) => `<div class="${trains.includes(q) ? 'on' : plays.includes(q) ? 'pl' : ''}" style="--i:${i}"><b>${q}</b><i>${tick}</i></div>`).join('')}${plays.length ? '<p><u></u>Match days count as conditioning</p>' : ''}</section>
    <section class="card main"><div class="ring"><svg viewBox="0 0 100 100"><defs><linearGradient id="rg3" x1="0" y1="1" x2="1" y2="0"><stop stop-color="#5f9a1a"/><stop offset=".6" stop-color="#b4ee35"/><stop offset="1" stop-color="#eaffb0"/></linearGradient></defs><circle cx="50" cy="50" r="42"/><circle class="bar" cx="50" cy="50" r="42" pathLength="100"/></svg><output>${P.score}</output></div><h3>Your starting point</h3><p>WAVE is learning you · day 1 of 14</p><p>${esc(P.say)}</p><dl><div><dt>Week 1</dt><dd>${esc(P.week1)}</dd></div><div><dt>Workout split</dt><dd>${esc(P.split)}</dd></div></dl></section>
    <section class="card mode"><i class="tl">${icon('target')}</i><div><h3>Today's mode</h3><p>Placement &amp; calibration session</p><p>Today I'm learning your numbers.</p></div></section>
    <section class="card tgt"><h3>Daily targets</h3>${P.tg.map(([t, , , , s], i) => `<div data-i="${i}"><i class="tl">${icon(['Lose Fat', 'muscle', 'bottle', 'moon', 'shoe'][i])}</i><p><b>${t} <output></output></b><small>${esc(s)}</small></p><button class="mn2" aria-label="Less ${t.toLowerCase()}"></button><button class="pl2" aria-label="More ${t.toLowerCase()}"></button></div>`).join('')}</section>
    <section class="card frm"><h3>From WAVE</h3></section>${P.note ? `<p class="doc">${icon('info')}${esc(P.note)}</p>` : ''}</div>`;
    targets(v, P);
  } else if (n === 40) paywall(v);
  else if (s.kind === 'raw') EN[s.raw](v);
  else {
    v.append(el(`<h2>${talk(s.t)}</h2>`)); if (s.s) v.append(el(`<p class="sub">${esc(s.s)}</p>`));
    const h = $('h2', v), sub = $('.sub', v), low = LOW; h.style.top = 165.5 + low + 'px'; let y = 165.5 + low + h.offsetHeight; if (sub) { sub.style.top = y + 8 + 'px'; y += 8 + sub.offsetHeight; }
    v.append(BUILD[s.kind](s, n, Math.round(y) + (n === 29 ? 22 : n === 23 ? 24 : 28)));
    SCENE[n]?.(v, bottom);
    if (n % 1) PT.scene(n, Math.round(y) + 28);
  }

  return v;
}
/* leaving is arriving in reverse. The glass and the figures are drawn on shared canvases, so each button first gets a picture of itself;
   then everything lifts away in the order it came, softly and as whole pieces. Going back, it all sinks instead */
function depart(old, dir, fast, done) {
  old.classList.remove('live'); old.inert = true; const list = mine, still = orb.reduced || fast || document.hidden;
  if (still || paint.dead) { liq.release(list); cast.clear(); old.animate([{ opacity: 1 }, { opacity: 0 }], { duration: fast ? 60 : 140, easing: 'ease-out', fill: 'forwards' }).onfinish = done; return; }
  render(); const src = $('#orb'), fig = $('#body'), k = paint.k, kb = bodies.k, loose = !bodies.dead && cast.now.some(f => !f.drop), held = !bodies.dead && cast.now.some(f => f.drop), P = 12, parts = new Set();
  const shot = (x, y, w, h, both) => { const c = document.createElement('canvas'); c.width = Math.ceil(w * k); c.height = Math.ceil(h * k); const g = c.getContext('2d'); if (both !== 2) g.drawImage(src, (x - L.x0) * k, (y - L.y0) * k, w * k, h * k, 0, 0, c.width, c.height); if (both) g.drawImage(fig, (x - L.x0) * kb, (y - L.y0) * kb, w * kb, h * kb, 0, 0, c.width, c.height); c.className = 'shot'; c.style.cssText = `width:${w}px;height:${h}px`; return c; };
  for (const d of list) { if (!d.el || d.hidden || !old.contains(d.el)) continue; parts.add(d.el); if (d.kind === 7 && !held) continue; const c = shot(d.x - d.w / 2 - P, d.y - d.h / 2 - P, d.w + P * 2, d.h + P * 2, held && !loose ? 1 : 0); c.style.left = c.style.top = -P + 'px'; d.el.style.opacity = 1; d.el.prepend(c); }
  if (loose) { const c = shot(L.x0, L.y0, L.w, L.h, 2); c.style.left = L.x0 + 'px'; c.style.top = L.y0 + 'px'; old.prepend(c); parts.add(c); }
  if (backdrop.children.length) { const b = el('<div class="shot scn"></div>'); b.append(...backdrop.children); old.prepend(b); parts.add(b); }
  for (const d of list) { d.el = null; d.follow = null; } liq.drops = liq.drops.filter(d => !list.includes(d)); cast.now = [];
  const walk = (n, deep) => { for (const c of n.children) { if (parts.has(c) || c.tagName === 'LEGEND') continue; if (deep < 3 && [...parts].some(p => c.contains(p))) walk(c, deep + 1); else parts.add(c); } }; walk(old, 0);
  const T = phone.getBoundingClientRect(), all = [...parts].map(p => { const r = p.getBoundingClientRect(); return [p, r.height > 700 * scale ? 380 : clamp((r.top + r.height / 2 - T.top) / scale, 120, 900)]; }); let end = 0;
  for (const [p, y] of all) { const q = (y - 120) / 780, wait = (dir < 0 ? 1 - q : q) * 95, how = { delay: wait, fill: 'both' }; end = Math.max(end, wait + 270); p.animate([{ transform: 'translateY(0) scale(1)' }, { transform: `translateY(${dir < 0 ? 26 : -30}px) scale(.955)` }], { duration: 270, easing: 'cubic-bezier(.45,0,.85,.55)', composite: 'add', ...how }); p.animate({ opacity: 0 }, { duration: 230, easing: 'cubic-bezier(.4,0,.6,1)', delay: wait, fill: 'forwards' }); }
  setTimeout(done, end + 20);
}
const SPRING = 'linear(0,.045 4%,.16 8%,.44 16%,.71 24%,.91 33%,1.02 43%,1.045 52%,1.03 64%,1.005 80%,1)';
/* no price, no paywall: wait for the store a little, and if it cannot be reached let the person into the app */
let waiting = false;
function waitPrices(dir, quick) {
  if (waiting) return; waiting = true; if (view) { view.dataset.lines = '1'; blend($('span', cta), 'One moment'); }
  Promise.race([NATIVE.priced, new Promise(r => setTimeout(r, 15000))]).then(() => setTimeout(() => { waiting = false; if (PLANS.year) show(40, dir, quick); else finish(false); }, 0));
}
function show(n, dir = 1, quick = false) {
  if (n === 39) n = 40;                               // 039 was a showcase and is gone: the plan leads straight to the paywall
  if (n === 40 && !PLANS.year) { waitPrices(dir, quick); return; }
  if (n === cur && view) return; mic.stop(); thinkTimers.forEach(clearTimeout); thinkTimers = [];
  const old = view, from = cur; cur = n; reached = Math.max(reached, n - (n < 37 ? 1 : 0));
  views.querySelectorAll('.view').forEach(x => { if (x !== old) x.remove(); });
  if (old) depart(old, dir, quick, () => old.remove()); else { liq.release(mine); cast.clear(); }
  turnTo(n);
  const was = orb.away; orb.part = null; busy = 0; orb.away = quietScreen(n) || n === 39 || n === 37; orb.s.birth.w = orb.away ? 34 : 16; if (n === 37) orb.s.birth.v = 0; else if (n === 39) orb.s.birth.v *= .3; if (was && n === 1) { orb.s.x.v = orb.cx = 220; orb.s.y.v = orb.cy = 280; orb.s.r.v = 30; } orb.live = {}; $('#back').style.opacity = ''; build(n); view.classList.add('live'); if (old && !quick && !orb.reduced) { for (const d of mine) d.delay += .13; for (const f of cast.now) if (!f.drop) f.delay = (f.delay || 0) + .13; view.animate([{ opacity: 0 }, { opacity: 1 }], { duration: 180, delay: 130, easing: 'ease-out', fill: 'backwards' }); } const live = orb.live;
  phone.classList.remove('part'); views.querySelectorAll('.moment').forEach(q => q.remove()); phone.querySelectorAll('.sheet,.promo').forEach(q => q.remove()); phone.classList.toggle('front', n === 38 || n === 39); phone.classList.toggle('pay', n > 39); phone.classList.toggle('prem', PREM(n)); if (n !== 1.2) orb.mode = 0; phone.classList.toggle('hello', n === 1);
  if (n > 36) [...view.children].forEach((p, i) => { if (p.classList.contains('cards')) return; p.animate([{ opacity: 0, transform: 'translateY(-16px)' }, { opacity: 1, transform: 'none' }], { duration: 420, delay: 160 + i * 40, easing: SPRING, fill: 'backwards' }); });
  const P = stage(n); orb.go(n, P, !old || n === 39 ? 'stay' : quietScreen(n) ? 'stay' : 'calm'); orb.live = live;
  setCta(); chrome(n, dir, from);
  NATIVE.dress(view); progress();
  if (n === 37) think(); if (n === 38) blueprint(); if (n === 1 && from !== 1) { $('#bgIntro').style.opacity = 1; hello(); }
}
const hello = () => { bottom = 580; greet(); };
const chapterOf = n => n >= 37 ? 5 : n < 2 ? 0 : SCREENS[n].ch;
const progEls = CHAPTERS.map(() => { const i = el('<i><u></u></i>'); prog.append(i); return i.firstElementChild; });
function chrome(n, dir, from) {
  const q = n >= 2 && n <= 36, name = q ? CHAPTERS[SCREENS[n].ch] : SCREENS[n].head || '';
  $('#back').style.display = n === 1 || n === 1.2 || (n >= 37 && !(n > 38 && n < 39)) ? 'none' : ''; prog.style.opacity = q ? 1 : 0; prog.style.visibility = q ? '' : 'hidden';
  if (chapter.textContent !== name) { chapter.style.opacity = 0; clearTimeout(chrome.t); chrome.t = setTimeout(() => { chapter.textContent = name; chapter.style.opacity = 1; }, from === 1 ? 60 : 150); }
  if (q) {
    const c = SCREENS[n].ch, set = () => progEls.forEach((u, i) => { const w = i < c ? 100 : i > c ? 0 : PT.part(n) * 100; u.style.setProperty('--w', w + '%'); u.classList.toggle('tip', i === c); });
    const w = PT.part(n), tx = 16 + c * 68.67 + w * 64.67;
    if (dir > 0 && from > 0 && !orb.reduced && from !== n && !orb.away && !orb.calm) { orb.spark(...high(tx, 136), false, 9, .2, .2, set); clearTimeout(chrome.p); chrome.p = setTimeout(set, 460); } else set();
    prog.setAttribute('aria-valuenow', Math.round((c + w) / 6 * 100)); prog.setAttribute('aria-valuetext', `${name}, ${Math.round(w * 100)} percent`);
    if (!orb.away && !orb.calm && dir > 0 && from >= 2 && SCREENS[from]?.ch < c && n === hop(from, 1)) { orb.spark(...high(16 + (c - 1) * 68.67 + 60, 136), true, 15, .26, .05, () => { orb.impulse(-Math.PI / 2, .11); orb.s.light.d += 4; orb.spinV += 3; orb.emit('chapter'); }); }
  }
  const lab = n === 1 ? "Let's begin" : n === 5 ? NATIVE.words('Connect Apple Health') : n === 41 ? 'Start my plan' : n === 38 ? 'Save my plan' : 'Continue'; $('#bgPay').style.opacity = n > 39 ? 1 : 0;
  if (n !== 37) $('span', cta).innerHTML = lab + (n === 38 ? '<svg viewBox="0 0 18 18"><path d="M2.500 9h12.500M10 4l5 5-5 5"/></svg>' : '');
  $('#bgIntro').style.opacity = n === 37 || (n === 1 && orb.lit) ? 1 : 0; $('#bgDone').style.opacity = n === 38 ? 1 : 0;
}

/* what the app gets at the end: only answers this person really gave, in their own order of questions */
function given() {
  const L = PT.flow(), out = {}, saw = n => answered.has(n) || (ALWAYS(n) && reached >= n && ![4, 17.8, 18.5, 30.6].includes(n)); for (const n of L) { const s = SCREENS[n]; if (!s?.key || !saw(n)) continue; const own = A.more?.[n]; out[s.key] = structuredClone(A[s.key]); if (own?.length) out[s.key] = [].concat(out[s.key]).filter(q => q !== 'None' && q !== 'No' && q !== 'Other').concat(own); }
  if (L.includes(17.8)) out.skill2 = A.skill2; if (L.includes(18.5)) out.lifts = structuredClone(A.lifts); if (L.includes(30.6)) out.conds = [].concat(A.conds, A.more?.[30.6] || []); if (out.pain) out.pain = Object.fromEntries(hurts().map(q => [q, A.pain[q] ?? 5])); out.healthChecks = SCREENS[29].qs.concat(SCREENS[30].qs).map((q, i) => ({ question: q, yes: !!A.hc[i] })); out.heightUnit = A.heightUnit || 'cm'; out.weightUnit = A.weightUnit || 'kg'; const z = q => String(q).padStart(2, '0'); if (out.born) out.born = `${A.born[0]}-${z(A.born[1] + 1)}-${z(A.born[2])}`; for (const q of ['bed', 'wake']) if (out[q]) out[q] = A[q].map(z).join(':'); if (out.days) out.trainEveryDay = !!A.every;
  return out;
}
function result(subscribed) {
  const P = PT.plan(), of = f => Object.fromEntries(P.tg.flatMap((t, i) => f(t, A.tg[i]))), tg = of((t, q) => [[t[0].toLowerCase(), q ?? t[1]]]), edits = of((t, q) => q == null || q === t[1] ? [] : [[t[0].toLowerCase(), q]]);
  return { answers: given(), plan: { name: P.name, split: P.split, daysPerWeek: P.days, optionalDays: P.extra, week1Volume: P.vol, score: P.score, targets: tg, edits, note: P.note }, subscribed, planId: subscribed ? A.bought : null, promo: subscribed ? A.promo || null : null, wearable: A.wear == null ? null : EN.wearName(A.wear), health: A.health === 'Allow' || !!A.wearOk, notifications: !!A.bell };
}
let over_ = false; function finish(subscribed) { if (over_) return; over_ = true; NATIVE.tell('finish', result(subscribed)); }
const progress = () => { if (cur > 1.6 && cur < 41) NATIVE.tell('progress', { v: RUN, n: cur, reached, A, done: [...answered] }); };

/* None means there is no area to rate, so 024 has nothing to show and is passed over. */
const hop = (n, d) => PT.hop(n, d);
function next() {
  if (busy) { moment.leave(); return; } if (cur === 37 || !ready(cur)) return; if (ctaDrop) { ctaDrop.sh.d -= 60; } if (cur === 40) { view.buy(); return; } if (view.step?.()) return; if (cur === 5) { health('Allow'); return; } if (cur === 38) orb.emit('reveal'); if (PT.guardNext(cur, onward)) return; onward();
}
function onward() {
  if (cur === 1) orb.skipIntro(); orb.lead(220, L.cta - 16, false); const to = hop(cur, 1); if (quietScreen(cur) && (to === 37 || SCREENS[to].ch !== SCREENS[cur].ch)) moment(to); else show(to, 1);
}
/* what WAVE says after a section: two or three sentences made from your own answers. *Stars* mark the words that came from you */
function say(ch) {
  const arr = q => [].concat(q || []).filter(x => x !== 'None'), list = l => l.length < 2 ? l.join('') : l.slice(0, -1).join(', ') + ' and ' + l[l.length - 1], low = q => String(q).toLowerCase(), n = (k, w) => `${k} ${w}${k === 1 ? '' : 's'}`, inch = Math.round(A.height / 2.54), now = new Date(), [y, mo, d] = A.born;
  if (ch === 0) return [`Good to meet you, *${first()}*.`, { 'Lose Fat': 'We will *lose fat* slowly and keep the muscle you have.', 'Gain Muscle': 'We will *gain muscle* step by step, one honest week at a time.', Recomposition: '*Losing fat and gaining muscle* together takes patience, and we have time.', Lifestyle: 'We will keep it light enough to *last for years*.', Maintain: 'We will *hold what you have* and make it feel easier.' }[A.goal], answered.has(4) && A.why ? 'On the hard days I will remind you why you started.' : ''];
  if (ch === 1) {
    const age = now.getFullYear() - y - (now.getMonth() < mo || (now.getMonth() === mo && now.getDate() < d) ? 1 : 0), tall = A.heightUnit === 'cm' ? `${A.height} cm` : `${Math.floor(inch / 12)} ft ${inch % 12} in`, heavy = A.weightUnit === 'lbs' ? `${Math.round(A.weight * 2.20462)} lbs` : `${A.weight} kg`;
    return [`*${age}* years, *${tall}*, *${heavy}*. Got it.`, `Your body uses about *${daily().kcal.toLocaleString('en-US')} kcal* a day, so that is where your food plan starts.`, PT.flow().includes(9.5) && answered.has(9.5) | reached > 9.5 ? `Next stop, *${heavy.endsWith('lbs') ? Math.round(A.target * 2.20462) + ' lbs' : +A.target.toFixed(1) + ' kg'}*.` : ''];
  }
  if (ch === 2) {
    const rest = ((A.wake[0] * 60 + A.wake[1] - A.bed[0] * 60 - A.bed[1] + 1440) % 1440) / 60, hrs = `*${+rest.toFixed(1)} hours*`, sp = [...[].concat(A.sport).filter(q => q !== 'No'), ...(A.more[14] || [])].map(low);
    return [rest >= 7 ? `${hrs} in bed gives you room to recover.` : `Only ${hrs} in bed, so I will keep an eye on your hard days.`, { '0 days': 'You are coming back from a break, so week 1 starts *gently*.', '1-4 days': 'You trained a little this month, so we *build up* from there.', '5-12 days': 'You already have a *rhythm*, so week 1 can use it.', '13+ days': 'You have been training *a lot*, so week 1 will not feel slow.' }[A.recent], !sp.length ? '' : sp.length > 3 ? `And your *${sp.length} sports* count as conditioning.` : `And *${list(sp)}* count${sp.length > 1 ? '' : 's'} as conditioning.`];
  }
  if (ch === 3) {
    const k = [].concat(A.days).length, hurt = hurts(), named = hurt.map(low), bad = hurt.some(q => (A.pain[q] ?? 5) >= 7), own = !['Gym', 'Calisthenics', 'Yoga'].includes(A.train);
    return [own ? `*${n(k, 'day')}* a week on *your own program*. I will log it and keep count.` : A.train === 'Calisthenics' ? `*${n(k, 'day')}* of *calisthenics* a week, and your *${A.skill1.replace(/ [–(].*/, '')}* gets two of the skill slots.` : A.train === 'Yoga' ? `*${n(k, 'day')}* of *${A.yStyle} yoga* a week, *${A.session}* each${A.yMind === 'Yes' ? ', with *meditation* in your flows' : ''}.` : `*${n(k, 'day')}* of *${low(A.train)}* a week, *${A.session}* each${A.second && A.second !== 'None' ? `, with some *${low(A.second)}* on the side` : ''}.`,
      !hurt.length ? 'No sore spots to work around, so we can use everything.' : hurt.length > 3 ? `You marked *${hurt.length} sore spots*, so I will protect them and pick kinder moves.` : `I will protect your *${list(named.length ? named : ['sore spot'])}* and train the rest.`, bad ? 'That pain sounds strong, so please have it checked too.' : ''];
  }
  if (ch === 4) {
    const no = [...new Set([...arr(A.allergies), ...(A.more[26] || [])])].map(low), yes = A.hc.filter(Boolean).length, skip = /skip/i.test(A.eating), diet = A.diet === 'Flexible' ? 'Food stays *flexible*' : `Your meals stay *${low(A.diet)}*`;
    return [`${diet}${no.length ? `, and *${list(no)}* never show${no.length > 1 || /s$/.test(no[0]) ? '' : 's'} up` : ''}.`, skip ? 'First we get you eating *enough*. No cutting for two weeks.' : '', yes ? `You said yes to *${n(yes, 'health question')}*, so please talk to a doctor before week 1.` : 'You said no to every health question, so we can start as planned.'];
  }
  const tired = /Low/.test(A.energy), tense = /High/.test(A.stress);
  return [tired && tense ? '*Low energy* and *high stress* is a lot, so some days I will ask for less.' : tense ? 'Stress is *high* right now, so some days I will ask for less.' : tired ? 'Mornings are *slow* for you, so I will not count on them.' : 'Your energy and stress look *steady*, which is a good place to start.', { Gentle: 'I will go *gently* with you.', Balanced: 'I will push on the *heavy weeks* only.', 'Push Me': 'You asked for a *push*, and you will get it when it is safe.' }[A.push], 'That is everything I need. Now let me build your plan.'];
}
/* where WAVE comes from, one place per section: [start x, start y, bend, start size], measured from where it stops.
   Never across the clock, the back button or the progress bar */
/* a section is finished: WAVE comes in, comes to rest, says its piece and moves you on */
function moment(to) {
  const ch = SCREENS[cur].ch, old = view, s = orb.s, R = 50, oy = 308; depart(old, 1, false, () => { old.style.visibility = 'hidden'; });
  turnTo(0, SAYS); busy = to; mine = []; setCta(); progEls[ch].style.setProperty('--w', '100%'); progEls[ch].classList.remove('tip'); chapter.style.opacity = 0;
  let hot = false, k = 0; const words = say(ch).filter(Boolean).join(' ').split(' ').map(w => { if (w.startsWith('*')) hot = true; const on = hot; if (/\*\W*$/.test(w.slice(1))) hot = false; return `<span class="${on ? 'you' : ''}" style="--i:${k++}">${esc(w.replace(/\*/g, ''))}</span>`; });
  const m = el(`<div class="moment"><p class="reply" role="status">${words.join(' ')}</p><p class="tap">Tap to continue</p></div>`), K = ARRIVE[ch], start = orb.reduced ? 200 : K.say, step = 68, end = start + k * step; views.append(m);
  const dy = K.dy || 0, still = orb.reduced; m.style.setProperty('--say', start / 1000 + 's');
  orb.away = false; s.birth.w = 6; s.birth.v = s.birth.d = 0; s.birth.t = 1; orb.P = { mode: 'at', x: 220, y: oy, r: R, sway: 0 }; orb.part = { t: still ? 9 : -(K.wait ?? K.on), x: 220, y: oy, r: R, dx: 0, dy, w: 0, z: 1 }; orb.form = still ? null : { t: 0, ...K, r: R };
  s.r.v = R * (still ? 1 : K.from); s.x.v = s.x.t = orb.cx = 220; s.y.v = orb.cy = oy + (still ? 0 : dy); s.x.d = s.y.d = s.r.d = 0; orb.emit('chapter'); if (!still) arrive(ch, m, orb, first());
  if (!orb.reduced) for (let i = 0; i < k; i += 2) thinkTimers.push(setTimeout(() => { s.light.d += .55; }, start + i * step));
  moment.leave = () => {                               // the whole picture fades at once, so WAVE goes as softly as it came
    if (m.gone) return; m.gone = true; const f = [{ opacity: 1 }, { opacity: 0 }], how = { duration: 420, easing: 'ease-in-out', fill: 'forwards' }; m.animate(f, how); const cv = $('#orb').animate(f, how);
    thinkTimers.push(setTimeout(() => { orb.away = true; s.birth.v = s.birth.t = s.birth.d = 0; show(to, 1); }, 430)); setTimeout(() => cv.cancel(), 500);
  };
  moment.back = () => { const q = cur; busy = 0; view = null; old.remove(); cur = 0; show(q, -1); };
  m.addEventListener('click', moment.leave); thinkTimers.push(setTimeout(moment.leave, end + 1200 + k * 42));
}
function back() { if (busy) { moment.back(); return; } if (view?.entering || cur === 1 || (cur > 36 && !(cur > 38 && cur < 39))) return; if (view.stepBack?.()) return; orb.lead(36, 90, true); show(hop(cur, -1), -1); }
cta.addEventListener('click', next); $('#back').addEventListener('click', back);

/* 037: what it learned flies up into the ball */

/* 037: an empty glass ball fills with what WAVE has learned, 0 to 100. When it is full, WAVE wakes up inside it. */
function streams(n) { if (orb.reduced) return; for (let i = 0; i < n; i++) { const a = i / n * TAU + Math.random(); orb.beads.push({ x0: 220 + Math.cos(a) * (180 + Math.random() * 120), y0: 640 + Math.sin(a) * 260, mode: 'feed', t: -Math.random() * .5, dur: .5 + Math.random() * .3, size: 12 + Math.random() * 12, trail: [], bend: (i % 2 ? 1 : -1) * 150, keep: true, hit: () => { orb.impulse(Math.random() * TAU, .02); } }); } }
function askPlan(mine) {
  const ask = () => NATIVE.ask('plan', { answers: given() }).then(r => { if (view !== mine) return; if (r.ok) { A.real = r.plan; A.tg = {}; mine.planned = true; } else PT.again(r.message || 'I could not reach the server. Check your connection and try again.', ask); }); ask();
}
function think() {
  const li = [...view.querySelectorAll('li')], mine = view, R = 92, S = 440, c = lum(`<canvas class="vessel" aria-hidden="true"></canvas>`), g = c.getContext('2d'), pc = lum('<p class="pct" aria-hidden="true"><b>0</b><small>%</small></p>'), num = $('b', pc), s = orb.s, wait = (ms, f) => thinkTimers.push(setTimeout(f, ms));
  s.r.v = R; s.x.v = orb.cx = 220; s.y.v = orb.cy = 330;
  let t = 0, tp = 0, last = 0, lv = 0, slosh = 0, sv = 0, done = 0, step = 0, gone = 0; const FULL = 4.6, HOLD = .5 + FULL * .94, bub = Array.from({ length: 22 }, (_, i) => ({ x: Math.sin(i * 7.3) * .72, p: (i * .37) % 1, r: .9 + (i % 5) * .62, v: .22 + (i % 5) * .06 }));
  orb.beads.length = 0;
  streams(7); askPlan(mine);
  const draw = now => {
    if (view !== mine) return; requestAnimationFrame(draw); const dt = Math.min(.05, (now - last) / 1000 || .016); last = now; if (stopped || document.hidden) return; t += dt; tp += dt * (mine.planned ? 1 : clamp((HOLD - tp) / .6, 0, 1));
    /* it pours in four gulps, one for each line */
    const q = clamp((tp - .5) / FULL, 0, 1) * 4, k = Math.floor(q), e = q - k, goal = Math.min(1, (k + (e * e * (3 - 2 * e))) / 4), before = lv; lv = goal; sv += (-slosh * 60 - sv * 2.6) * dt + (lv - before) * 26 * (k % 2 ? 1 : -1); slosh += sv * dt; num.textContent = Math.round(lv * 100);
    if (li[k]) li[k].style.setProperty('--p', (e * 100).toFixed(1));
    while (step < 4 && lv >= (step + 1) / 4 - .001) { li[step].classList.add('ok'); step++; orb.emit('tick'); sv += step % 2 ? 1.6 : -1.6; if (step < 4) streams(5); }
    if (step === 4 && !done) { done = t; wait(200, () => { orb.cut = null; s.light.v = Math.max(s.light.v, 1.65); s.halo.v = Math.max(s.halo.v, 1.9); orb.emit('reveal'); pc.classList.add('off'); }); wait(1700, () => show(38, 1)); }
    if (done && t - done > .26) gone = Math.min(1, gone + dt * 3.2);
    const K = Math.min(3, scale * (devicePixelRatio || 1)), w = Math.round(S * K); if (c.width !== w) { c.width = c.height = w; } g.setTransform(K, 0, 0, K, 0, 0); g.clearRect(0, 0, S, S); if (gone >= 1) return; g.globalAlpha = 1 - gone; const m = S / 2, still = orb.reduced ? 0 : 1;
    let z = g.createRadialGradient(m, m, 0, m, m, R * 1.75); z.addColorStop(0, `rgba(160,234,47,${.02 + lv * .05})`); z.addColorStop(.57, `rgba(160,234,47,${.07 + lv * .22})`); z.addColorStop(.72, `rgba(160,234,47,${.03 + lv * .10})`); z.addColorStop(1, 'rgba(160,234,47,0)'); g.fillStyle = z; g.fillRect(0, 0, S, S);      // the glow runs on behind the glass, so the empty part is see-through, never a dark hole
    g.save(); g.beginPath(); g.arc(m, m, R, 0, TAU); g.clip(); /* clear glass: you see straight through it, and only the edge catches light */ z = g.createRadialGradient(m, m, R * .3, m, m, R); z.addColorStop(0, 'rgba(226,255,176,.015)'); z.addColorStop(.6, 'rgba(226,255,176,.035)'); z.addColorStop(.86, 'rgba(196,250,110,.08)'); z.addColorStop(.97, 'rgba(188,248,92,.26)'); z.addColorStop(1, 'rgba(200,255,110,.55)'); g.fillStyle = z; g.fillRect(0, 0, S, S);
    const top = m + R + 8 - lv * (R * 2 + 18), surf = (x, a, b) => top + still * (slosh * (x - m) * .34 + Math.sin(x * .042 + t * a + b) * 5.5 + Math.sin(x * .085 - t * a * .8 + b) * 2.4), pool = (a, b, f) => { g.beginPath(); g.moveTo(m - R - 2, S); for (let x = m - R - 2; x <= m + R + 2; x += 3) g.lineTo(x, surf(x, a, b)); g.lineTo(m + R + 2, S); g.closePath(); g.fillStyle = f; g.fill(); };
    /* the liquid is WAVE: the higher it stands, the more of the living surface shows through */
    if (!done || t - done < .2) { orb.away = false; s.birth.v = s.birth.t = 1; s.birth.d = 0; orb.cut = { y: 110 + top, s: slosh * still, t: t * still, k: lv }; }
    const thin = 1 - .88 * a01(.04, .85, lv), base = g.globalAlpha;
    if (lv > .004) {
      /* the green of the chosen plan: deep where it starts, glowing lime at the bottom, light only on the rim */
      g.globalAlpha = base * thin; const deep = Math.min(top - 6, m + R - 74); pool(2.1, 2.2, 'rgba(70,122,18,.50)'); z = g.createLinearGradient(0, deep, 0, m + R); for (const [p, q] of [[0, '22,44,6,.80'], [.30, '38,76,9,.86'], [.55, '66,122,16,.92'], [.78, '112,184,32,.96'], [1, '172,238,64,1']]) z.addColorStop(p, `rgba(${q})`); pool(2.9, 0, z);
      g.globalAlpha = base * (.45 + .55 * thin); z = g.createRadialGradient(m, m, R * .80, m, m, R); z.addColorStop(0, 'rgba(176,244,66,0)'); z.addColorStop(.62, 'rgba(176,244,66,.13)'); z.addColorStop(.93, 'rgba(188,252,82,.62)'); z.addColorStop(1, 'rgba(212,255,124,.95)'); pool(2.9, 0, z);
      g.globalAlpha = base; const line = () => { g.beginPath(); for (let x = m - R; x <= m + R; x += 3) g.lineTo(x, surf(x, 2.9, 0)); g.stroke(); }; g.strokeStyle = 'rgba(168,236,60,.20)'; g.lineWidth = 9; line(); g.strokeStyle = 'rgba(178,244,72,.30)'; g.lineWidth = 4.5; line(); g.strokeStyle = '#c9ff66'; g.lineWidth = 1.5; line();
      if (still) for (const b of bub) { b.p += dt * b.v; if (b.p > 1) b.p -= 1; const x = m + b.x * R + Math.sin(t * 2 + b.x * 9) * 3, y = m + R - b.p * (m + R - top); if (y > surf(x, 2.9, 0) + 4) { g.beginPath(); g.arc(x, y, b.r, 0, TAU); const o = Math.sin(b.p * Math.PI); g.fillStyle = `rgba(246,255,214,${.26 * o})`; g.fill(); g.beginPath(); g.arc(x - b.r * .3, y - b.r * .3, Math.max(.5, b.r * .36), 0, TAU); g.fillStyle = `rgba(255,255,255,${.85 * o})`; g.fill(); } }
    }
    /* reflections: a soft window at the top left, a thin return of light at the bottom right */
    g.save(); g.translate(m, m); g.rotate(-.72); g.scale(1, .52); z = g.createRadialGradient(0, -R * 1.18, 0, 0, -R * 1.18, R * .62); z.addColorStop(0, 'rgba(244,255,222,.46)'); z.addColorStop(.35, 'rgba(236,255,204,.17)'); z.addColorStop(1, 'rgba(255,255,255,0)'); g.fillStyle = z; g.fillRect(-R, -R * 2, R * 2, R * 2); g.restore();
    z = g.createRadialGradient(m - R * .16, m - R * .16, R * .98, m - R * .16, m - R * .16, R * 1.25); z.addColorStop(0, 'rgba(240,255,206,0)'); z.addColorStop(1, 'rgba(206,255,120,.30)'); g.fillStyle = z; g.fillRect(0, 0, S, S);
    g.restore(); g.globalAlpha = 1;
  }; requestAnimationFrame(draw);
}

/* 038: one ring of light, and everything arrives as it passes */
const BP_CY = 0, DAY3 = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const guard = () => { const l = hurts().map((q, i) => esc(i ? q.toLowerCase() : q)); return !l.length ? 'No sore spots' : l.length < 3 ? l.join(' and ') : `${l[0]}, ${l[1]} +${l.length - 2}`; };
/* the five daily numbers. Each can be moved, and what WAVE says underneath follows */
function targets(v, P) {
  const val = P.tg.map((t, i) => A.tg[i] ?? t[1]), f = (i, q) => i < 2 || i === 4 ? Math.round(q).toLocaleString('en-US') : +q.toFixed(1), frm = $('.frm', v), base = frm.innerHTML, why = answered.has(4) ? A.why.trim() : '';
  const put = () => { v.querySelectorAll('.tgt>div').forEach((d, i) => { $('output', d).textContent = `${f(i, val[i])} ${P.tg[i][3]}`; }); frm.innerHTML = base + `<dl>${why ? `<div><dt>Your reason</dt><dd>You said "${esc(why)}". Every week of this plan is built to get you there.</dd></div>` : ''}<div><dt>Fuel the goal</dt><dd>Hit ${f(1, val[1])} g of protein across your meals, and keep calories close to ${f(0, val[0])} kcal.</dd></div><div><dt>Recover to progress</dt><dd>Drink about ${f(2, val[2])} L of water daily and protect ${f(3, val[3])} hours of sleep. Consistent recovery is what turns effort into results.</dd></div></dl>`; }; put();
  $('.tgt', v).addEventListener('click', e => { const b = e.target.closest('button'); if (!b) return; const d = b.parentNode, i = +d.dataset.i, t = P.tg[i]; val[i] = clamp(+(val[i] + (b.className === 'pl2' ? 1 : -1) * t[2]).toFixed(2), t[5], t[6]); A.tg[i] = val[i]; put(); orb.emit('detent'); });
}
function blueprint() {
  const ti = $('h2', view); for (let f = 35; f > 20 && ti.scrollHeight > 50; f--) ti.style.fontSize = f + 'px';          // a long name gets smaller, never a second line
  const SC = view.plan.score, cards = [...view.querySelectorAll('.card')], out = $('.ring output', view), bar = $('.bar', view), rm = orb.reduced; orb.emit('reveal');
  cards.forEach((c, i) => c.animate(rm ? [{ opacity: 0 }, { opacity: 1 }] : [{ opacity: 0, transform: 'translateY(26px) scale(.97)' }, { opacity: 1, offset: .45 }, { opacity: 1, transform: 'none' }], { duration: 620, delay: 360 + i * 95, easing: rm ? 'ease' : SPRING, fill: 'backwards' }));
  const wrap = $('.cards', view), card = $('.prog3', view); let sy = 0; wrap.addEventListener('scroll', () => { sy = wrap.scrollTop; wrap.style.setProperty('--tilt', sy * .22 + 'deg'); }, { passive: true }); const base = wrap.offsetTop + card.offsetTop, clip = { x: 220, y: 0, w: 408, h: 0, r: 0 };
  let turn = 0, was = performance.now(); cast.add({ pose: 'stand', s: mySex() === 'f' ? 12.1 : 11.5, cy: BP_CY, x: 116, y: 0, yaw: 0, sway: 0, sex: mySex(), delay: .75, clip, lit: focus(), spots: soreSpots(.7), step: q => { q.y = base - sy + 163; const a = 296, b = 792 + L.flex; clip.y = (a + b) / 2; clip.h = b - a; const now = performance.now(); if (!rm) turn += Math.min(.05, (now - was) / 1000) * TAU / 9; was = now; q.yaw = turn; } });          // one body, one slow full turn every nine seconds
  const t0 = performance.now() + 560, mine = view; out.textContent = 0; bar.style.setProperty('--w', 0);
  const run = now => { if (view !== mine) return; const p = clamp((now - t0) / 1150, 0, 1), e = 1 - (1 - p) ** 3; out.textContent = Math.round(SC * e); bar.style.setProperty('--w', SC * e); if (p < 1) requestAnimationFrame(run); }; requestAnimationFrame(run); if (rm) { out.textContent = SC; bar.style.setProperty('--w', SC); }
}

/* WAVE does not react to being touched: it only answers the controls. A tap can still skip the 001 intro. */
phone.addEventListener('pointerdown', () => { if (cur === 1) orb.skipIntro(); });
addEventListener('deviceorientation', e => { if (e.gamma == null) return; orb.tilt = [clamp(e.gamma / 45, -1, 1), clamp((e.beta - 45) / 60, -1, 1)]; });   // used only if already permitted

const rmq = matchMedia('(prefers-reduced-motion: reduce)'), setRM = v => { orb.reduced = v; cast.still = v; };

/* ---------- frame loop ---------- */
/* the phone was turned, unfolded or its bars changed */
let lifted = 0;
function fit() {
  settle(busy ? 0 : cur, busy ? SAYS : undefined); if (view) { wear(view); view.refit?.(); } if (ctaDrop) { setCta(); const s = ctaDrop; s.sx.v = s.x; s.sy.v = s.y; s.sw.v = s.w / 2; s.sh.v = s.h / 2; }
  lifted = lift(); $('#slot').style.transform = lifted ? `translateY(${-lifted}px)` : '';
}
/* Android: the field you type in stays above the keyboard. The iPhone does this by itself */
function lift() { const f = document.activeElement; if (NATIVE.os !== 'android' || NATIVE.kb < 80 || !f || !/INPUT|TEXTAREA/.test(f.tagName) || /range|radio|checkbox/.test(f.type)) return 0; const r = (f.closest('.ef,.field,.addp') || f).getBoundingClientRect(); return Math.max(0, r.bottom + lifted + 22 - (innerHeight - NATIVE.kb)); }
NATIVE.onInsets = fit; const typing = () => /INPUT|TEXTAREA/.test(document.activeElement?.tagName || ''); addEventListener('resize', () => { if (!typing()) fit(); }); addEventListener('focusin', () => { if (NATIVE.kb) fit(); }); addEventListener('focusout', () => setTimeout(() => { fit(); if (NATIVE.os !== 'android' && !/INPUT|TEXTAREA/.test(document.activeElement?.tagName || '')) scrollTo(0, 0); }, 60));
NATIVE.onPause = v => { stopped = v; }; NATIVE.onBack = () => { const sh = phone.querySelector('.sheet2 .xx,.promo .x,.sheet .done'); if (sh) { sh.click(); return true; } if (!busy && (cur === 1 || cur >= 37 && !(cur > 38 && cur < 39))) return false; back(); return true; };
addEventListener('contextmenu', e => { if (!/INPUT|TEXTAREA/.test(e.target.tagName)) e.preventDefault(); });
let last = 0, slow = 0, fast = 0, stopped = false;
function render() {
  if (paint.dead) return stillOrb();
  paint.resize(L.w, L.h, scale, L.x0, L.y0); const f = orb.frame(); f.boxes = liq.frame(); paint.draw([f]); flying(f.over); if (!bodies.dead) { bodies.resize(L.w, L.h, scale, bodies.q || 1, L.x0, L.y0); bodies.draw(cast.frame(), cast.t); }
  if (orb.P.num) { const num = $('.num', view); if (num) num.style.transform = `translate(${(orb.s.x.v - 220).toFixed(1)}px,${(orb.s.y.v - 36).toFixed(1)}px)`; }
  shoving();
}
function loop(now) {
  requestAnimationFrame(loop); if (document.hidden || stopped) { last = now; return; }
  const dt = Math.min(.05, (now - last) / 1000 || .016); last = now;
  if (dt > .0225) slow++; else slow = Math.max(0, slow - .5); if (slow > 45 && paint.quality > 1) { paint.quality = Math.max(1, paint.quality - .35); bodies.q = Math.max(.6, (bodies.q || 1) - .2); slow = 0; }
  orb.level += (mic.level() - orb.level) * .35; orb.tick(dt); liq.step(dt); cast.step(dt); render();
}
/* beads fly over the interface, on their own light layer */
const og = over.getContext('2d'); let glow = null, wet = false;
function flying(d) {
  if (!og || (!d.length && !wet)) return; const k = paint.k, W = Math.round(L.w * k), H = Math.round(L.h * k); if (over.width !== W || over.height !== H) { over.width = W; over.height = H; } else og.clearRect(0, 0, W, H); wet = d.length > 0;
  if (!glow) { glow = document.createElement('canvas'); glow.width = glow.height = 64; const g = glow.getContext('2d'), q = g.createRadialGradient(32, 32, 0, 32, 32, 32); q.addColorStop(0, '#f6ffd8'); q.addColorStop(.16, '#dcff8e'); q.addColorStop(.3, '#a6f03a88'); q.addColorStop(1, '#6fc01000'); g.fillStyle = q; g.fillRect(0, 0, 64, 64); }
  og.globalCompositeOperation = 'lighter';
  for (let i = 0; i < d.length; i += 8) { const z = d[i + 2] * k * 1.15; og.globalAlpha = clamp(d[i + 5], 0, 1); og.drawImage(glow, (d[i] - L.x0) * k - z / 2, (d[i + 1] - L.y0) * k - z / 2, z, z); } og.globalAlpha = 1;
}
/* the interface has a little mass too: landings push it, and it springs back */
const mass = { x: 0, y: 0, vx: 0, vy: 0, on: false };
function shoving() {
  if (orb.shove) { if (!orb.reduced && !orb.quiet) { mass.vy += orb.shove.y * 26; mass.vx += orb.shove.x * 30; mass.on = true; } orb.shove = null; }
  if (!mass.on) return; const h = 1 / 60; for (let i = 0; i < 2; i++) { mass.vx += (-mass.x * 620 - mass.vx * 24) * h / 2; mass.vy += (-mass.y * 620 - mass.vy * 24) * h / 2; mass.x += mass.vx * h / 2; mass.y += mass.vy * h / 2; }
  if (Math.abs(mass.x) + Math.abs(mass.y) < .06 && Math.abs(mass.vx) + Math.abs(mass.vy) < 2) { mass.on = false; views.style.transform = ''; return; }
  views.style.transform = `translate(${mass.x.toFixed(2)}px,${mass.y.toFixed(2)}px)`;
}
/* no WebGL: one still orb, painted once per position */
function stillOrb() {
  const c = $('#orb'), P = orb.P, key = [cur, orb.mode, P.x, P.y, P.r, L.w, L.y0].join(); if (c.dataset.k === key) return; c.dataset.k = key; c.width = L.w * 2; c.height = L.h * 2; const g = c.getContext('2d'); if (!g) return; g.setTransform(2, 0, 0, 2, -L.x0 * 2, -L.y0 * 2); const [x, y] = orb.place(), r = P.r;
  const ink = (i, al = 1) => `rgba(${PALETTES[orb.mode].slice(i * 3, i * 3 + 3).map(v => Math.round(v * 255))},${al})`, h = g.createRadialGradient(x, y, r * .23, x, y, r * 2.65); h.addColorStop(0, ink(7, .4)); h.addColorStop(1, ink(7, 0)); g.fillStyle = h; g.fillRect(L.x0, L.y0, L.w, L.h);
  const b = g.createRadialGradient(x - r * .3, y - r * .35, 0, x - r * .3, y - r * .35, r * 1.4); b.addColorStop(0, ink(2)); b.addColorStop(.5, ink(1)); b.addColorStop(1, ink(0)); g.fillStyle = b; g.beginPath(); g.arc(x, y, r, 0, 7); g.fill();
}

/* ---------- start ---------- */
function start(late) {
  if (late !== true && (innerWidth < 99 || innerHeight < 99)) { let on = false; const go = () => { if (!on) { on = true; start(true); } }; addEventListener('resize', go, { once: true }); setTimeout(go, 1500); return; }          /* loaded ahead of time the page has no size yet: it begins when it is on the screen */
  fit(); setRM(rmq.matches); rmq.addEventListener?.('change', e => setRM(e.matches));
  const c = NATIVE.cfg; NATIVE.priced.then(p => { if (p) Object.assign(PLANS, p); else PLANS.none = true; }); if (c.reducedMotion) setRM(true); if (NATIVE.os === 'android') { const s = SCREENS[5]; s.t = NATIVE.words(s.t); s.s = NATIVE.words(s.s); ENDS[5] += 38; }          // there its title takes two lines
  const saved = c.progress && SCREENS[c.progress.n] && c.progress.v === RUN ? c.progress : c.signedIn ? { A: {}, n: 2 } : null; if (saved && saved.n >= 37 && !saved.A?.real) saved.n = 37;
  if (saved?.A) A = { ...A, ...saved.A }; if (saved?.done) answered = new Set(saved.done); if (saved?.reached) reached = saved.reached;
  if (saved?.n > 1) { reached = Math.max(reached, saved.n); orb.lit = true; orb.s.birth.v = quietScreen(saved.n) ? 0 : 1; cur = 0; show(saved.n, 1, true); const [hx, hy] = orb.place(), s = orb.s; s.level.v = s.level.t; s.pool.v = s.pool.t; s.x.v = orb.cx = hx; s.y.v = orb.cy = orb.place()[1]; s.r.v = orb.P.r; }
  else intro();
  requestAnimationFrame(loop);
}
/* 001: black. One point of light, dead centre. A slow disc of light winds into it, it draws a breath, WAVE lights up, then the words. Tap to skip. */
function dawn(take) {
  const c = document.createElement('canvas'), k = Math.min(2, Math.max(1, scale * (devicePixelRatio || 1))), g = c.getContext('2d'); if (!g) return; const { x0, y0, w, h } = L; c.className = 'dawn'; c.width = w * k; c.height = h * k; c.style.cssText = `left:${x0}px;top:${y0}px;width:${w}px;height:${h}px`; c.setAttribute('aria-hidden', 'true'); phone.querySelectorAll('.dawn').forEach(q => q.remove()); phone.insertBefore(c, views);
  const puff = (stops, S = 256) => { const d = document.createElement('canvas'); d.width = d.height = S; const q = d.getContext('2d'), r = q.createRadialGradient(S / 2, S / 2, 0, S / 2, S / 2, S / 2); stops.forEach(([p, v]) => r.addColorStop(p, v)); q.fillStyle = r; q.fillRect(0, 0, S, S); return d; };
  const fall = (rgb, w, top) => Array.from({ length: 17 }, (_, i) => { const p = i / 16, v = (Math.exp(-p * w) - Math.exp(-w)) / (1 - Math.exp(-w)) * (1 - p) * top; return [p, `rgba(${rgb},${v.toFixed(4)})`]; });      // fades to nothing, so no edge shows
  const core = puff([[0, '#ffffff'], [.1, '#f4ffd2'], [.2, '#d2ff70d8'], [.34, '#a4e83270'], [.55, '#7fc91f26'], [.78, '#6fae1a0a'], [1, '#5f9a1500']]), bloom = puff(fall('176,240,60', 4.2, 1), 512);
  const R = Math.random, SM = (p, q, v) => { v = clamp((v - p) / (q - p), 0, 1); return v * v * (3 - 2 * v); }, CX = 220, CY = 280, ct = Math.cos(-.38), st = Math.sin(-.38), INK = ['#c3ff3d', '#d9ff8a', '#8fd625', '#f6ffe0'];
  const bits = Array.from({ length: 250 }, (_, i) => { const arm = i % 3; return { r0: 90 + R() ** .7 * 330, a: arm * 2.094 + (R() + R()) * .95, b: R() * .75, e: IGN - .02 - R() ** 2 * .5, w: .7 + R() ** 3 * 1.9, al: .35 + R() * .65, ink: INK[R() * 4 | 0], y: (R() - .5) * 16 }; });
  const sparks = Array.from({ length: 34 }, () => ({ a: R() * 6.283, d: 60 + R() ** 1.6 * 170, l: .9 + R() * .9, w: .8 + R() ** 2 * 1.5, s: (R() - .5) * .9 }));
  const at = (p, t) => { const u = clamp((t - p.b) / (p.e - p.b), 0, 1), e = u ** 2.3, r = p.r0 * (1 - e) + 1.5, a = p.a + 1.2 * Math.log(p.r0 / (r + 9)) + t * .22, x = Math.cos(a) * r, y = Math.sin(a) * r * .46 + p.y * (1 - e); return [CX + x * ct - y * st, CY + x * st + y * ct, u, Math.sin(a), r]; };
  const glow = (img, r, al) => { if (al <= .003 || r <= 0) return; g.globalAlpha = Math.min(1, al); g.drawImage(img, CX - r, CY - r, r * 2, r * 2); };
  const draw = () => {
    const t = orb.intro; if (t === null || cur !== 1 || take !== takes) { c.remove(); return; }
    g.setTransform(k, 0, 0, k, -x0 * k, -y0 * k); g.globalCompositeOperation = 'source-over'; g.clearRect(x0, y0, w, h); g.globalCompositeOperation = 'lighter'; g.lineCap = 'round';
    if (t < IGN) {
      for (const p of bits) {
        const n = at(p, t); if (n[2] <= 0 || n[2] >= 1) continue; const al = p.al * SM(0, .22, n[2]) * (.62 + .38 * n[3]) * (n[4] < 16 ? n[4] / 16 : 1); g.strokeStyle = p.ink; let q = n;
        for (let j = 1; j <= 4; j++) { const m = at(p, t - j * .016); g.globalAlpha = al * (1 - (j - 1) / 4); g.lineWidth = p.w * (1 - (j - 1) * .19) * (1 + .5 * n[2]); g.beginPath(); g.moveTo(q[0], q[1]); g.lineTo(m[0], m[1]); g.stroke(); q = m; }
      }
      const c1 = SM(.05, IGN, t), hush = SM(IGN - .24, IGN, t), beat = 1 + .1 * Math.sin(t * 9) * (1 - hush);
      glow(bloom, (30 + 150 * c1 ** 2) * (1 - hush * .55), (.1 + .55 * c1) * (1 - hush * .3)); glow(core, (5 + 30 * c1 ** 1.6) * beat * (1 - hush * .5), SM(0, .35, t));
    } else {
      const q = t - IGN; glow(bloom, 60 + 330 * (1 - Math.exp(-q * 3.6)), .95 * Math.exp(-q * 2.9)); glow(core, 24 + 120 * (1 - Math.exp(-q * 7)), 1.1 * Math.exp(-q * 6.5));
      for (const p of sparks) { if (q > p.l) continue; const f = v => { const e = 1 - Math.exp(-v * 3.4), r = 14 + p.d * e, a = p.a + p.s * e; return [CX + Math.cos(a) * r, CY + Math.sin(a) * r]; }, n = f(q), m = f(Math.max(0, q - .022)); g.strokeStyle = '#d2ff70'; g.globalAlpha = .75 * SM(.02, .2, q) * (1 - q / p.l) ** 1.5; g.lineWidth = p.w; g.beginPath(); g.moveTo(...m); g.lineTo(n[0] + .01, n[1]); g.stroke(); }
    }
    requestAnimationFrame(draw);
  }; draw();
}
let takes = 0;
function intro() {
  const take = ++takes;
  build(1); phone.classList.add('hello'); view.classList.add('live'); chrome(1, 1, 1);
  if (orb.reduced) { orb.lit = true; orb.P = stage(1); orb.s.birth.t = 1; orb.s.r.v = 60; $('#bgIntro').style.opacity = 1; hello(); setCta(); return; }
  orb.P = stage(1); orb.ignite(); dawn(take); const els = [...view.children]; els.forEach(e => { e.style.opacity = 0; }); $('#bgIntro').style.transition = 'opacity 1.6s cubic-bezier(.2,.7,.3,1)';
  const wait = () => {
    if (cur !== 1 || take !== takes) return;
    if (orb.intro === null || orb.intro > IGN + .62) { els.forEach(e => { e.style.opacity = ''; }); hello(); setTimeout(() => { if (cur === 1 && take === takes) setCta(); }, 760); setTimeout(() => { $('#bgIntro').style.transition = ''; }, 1200); }
    else setTimeout(wait, 30);
  }; wait();
}
/* text is measured to size the buttons, so the fonts come first (or 1.2 s, whichever is sooner) */
Promise.race([Promise.all(['600 32px Jakarta', '500 14px Hanken'].map(f => document.fonts.load(f))), new Promise(r => setTimeout(r, 1200))]).catch(() => {}).then(() => { NATIVE.tell('ready'); return NATIVE.ready; }).then(() => { start(); document.documentElement.classList.add('go'); });
}

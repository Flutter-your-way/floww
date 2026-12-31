/* The five paths: Gym, Gym beginner, Calisthenics, Yoga and My own program.
   Copy comes character for character from the shipped screens. Numbers between two whole ones are the
   questions that only some people see; flow() decides who sees what. */
const S_ = (n, q) => { SCREENS[n] = q; };
const DAYS7 = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
S_(9.5, { ch: 1, t: 'Target weight', s: 'Where are you headed?', kind: 'slider', key: 'target', min: 30, max: 240, unit: 'kg', label: 'Target weight' });
S_(14.5, { ch: 2, t: 'Which days do you play?', kind: 'list', key: 'sportDays', multi: true, need: 1, like: 20, opts: DAYS7.map(l => o(l, '', 'tick')) });
SCREENS[15].opts[3].sub ||= 'I have a coach or my own plan. Just log it';

S_(16.1, { ch: 3, t: 'Experience Level', s: 'How familiar are you with yoga asanas?', kind: 'list', key: 'yLevel', opts: [o('Beginner', 'New to yoga'), o('Intermediate', 'Familiar with basic flows'), o('Advanced', 'Comfortable with advanced inversions')] });
S_(16.2, { ch: 3, t: 'Preferred Yoga Style', s: 'Which style resonates with you?', kind: 'list', key: 'yStyle', opts: [o('Hatha', 'Slow-paced and grounding'), o('Vinyasa', 'Breath-synchronized movement'), o('Ashtanga', 'Rigorous and structured'), o('Yin', 'Deep, long-held passive stretches'), o('Power', 'Fitness-based and intense')] });
S_(16.3, { ch: 3, t: 'Primary Goal', s: 'What brings you to the mat?', kind: 'list', key: 'yGoal', like: 34, opts: [o('Flexibility', 'Increase range of motion'), o('Mobility', 'Better joint health'), o('Stress Relief', 'Calm the nervous system'), o('Balance', 'Improve physical stability'), o('Strength', 'Build functional strength')] });
S_(16.4, { ch: 3, t: 'Meditation Interest', s: 'Do you want meditation included in your flows?', kind: 'duo', key: 'yMind', opts: [o('Yes'), o('No')] });
S_(16.5, { ch: 3, t: 'Flexibility Level', s: 'How flexible are you currently?', kind: 'list', key: 'yFlex', opts: [o('Low', 'Can barely touch knees'), o('Moderate', 'Can touch shins/toes'), o('High', 'Palms flat on the floor')] });
S_(16.6, { ch: 3, t: 'Preferred Practice Time', s: 'When is your ideal time to practice?', kind: 'list', key: 'yTime', opts: [o('Morning', 'Start the day right'), o('Afternoon', 'Midday reset'), o('Evening', 'Wind down for sleep'), o('Flexible')] });
S_(16.7, { ch: 3, t: 'Equipment', s: 'What props do you have?', kind: 'list', key: 'yGear', multi: true, need: 1, opts: [o('Yoga Mat'), o('Blocks'), o('Strap'), o('Bolster')] });

S_(17.2, { ch: 3, t: 'Your max, strict reps', s: 'One clean set each, full range, no kipping. 0 is fine.', kind: 'towers', key: 'reps' });
S_(17.4, { ch: 3, t: 'How long can you hold these?', s: 'This only picks which tests day 1 shows. It never sets your level.', kind: 'holds', key: 'holds' });
S_(17.6, { ch: 3, t: 'Primary Skill', s: 'Pick ONE skill to prioritise: it gets two skill slots a week. Locked or not-yet-ready skills wait on the safe default.', kind: 'skill', key: 'skill1' });
S_(17.8, { ch: 3, t: 'Secondary Skill', s: 'Optional: one more skill for one slot a week.', kind: 'skill', key: 'skill2' });
S_(18.5, { ch: 3, t: 'Recent lifts?', s: 'Optional. A set of 3–8 reps you did lately. These only set your day-1 warm-ups, never your level.', kind: 'lifts', key: 'lifts' });
S_(22.5, { ch: 3, t: 'Where do you train?', s: 'Pick what you can use. A wall, floor, mat and a sturdy bench are assumed. Park bars count as a pull-up bar and dip bars.', kind: 'list', key: 'calGear', multi: true, need: 1, opts: ['Pull-up Bar', 'Rings', 'Bands', 'Parallettes', 'Dip Bars', 'Low Bar', 'Weight Vest / Belt'].map(l => o(l)) });

S_(30.2, { ch: 4, t: 'Which one was it?', s: "This decides whether you need a doctor's go-ahead first.", kind: 'list', key: 'heart', like: 34, opts: [o('Heart condition'), o('High blood pressure'), o('Both')] });
S_(30.4, { ch: 4, t: 'Is your blood pressure controlled?', s: 'Controlled means readings usually under 160/90.', kind: 'list', key: 'bp', opts: [o('Yes', 'Readings are usually under 160/90'), o('No', 'Readings are often higher'), o('Not sure', "I haven't checked recently")] });
S_(30.6, { ch: 4, t: 'Which conditions?', s: 'Optional. Pick any that apply so WAVE can adjust your plan.', kind: 'list', key: 'conds', multi: true, more: true, set: true, add: 'Which condition?', opts: ['Diabetes', 'Thyroid', 'PCOS', 'Asthma', 'Osteoporosis / low bone density', 'Kidney disease'].map(l => o(l)) });
S_(30.8, { ch: 4, t: 'Any of these?', s: 'Some calisthenics skills put you upside down or load your neck. WAVE locks those tracks if one of these applies.', kind: 'list', key: 'calRisk', set: true, none: 'None', like: 34, opts: ['None', 'Glaucoma or retinal problems', 'A recent head injury', 'Neck pain, nerve symptoms or a past neck injury'].map(l => o(l)) });

Object.assign(DEFAULTS, { pace: 0, target: 0, sportDays: [], yLevel: 'Beginner', yStyle: 'Vinyasa', yGoal: 'Flexibility', yMind: 'No', yFlex: 'Moderate', yTime: 'Morning', yGear: [], reps: { 'Push-ups': 0, 'Pull-ups': 0, Dips: 0 }, holds: {}, skill1: 'Inverted Hang', skill2: 'None', lifts: { Squat: 0, 'Bench press': 0, Deadlift: 0, 'Overhead press': 0, reps: 3 }, calGear: [], heart: '', bp: '', conds: [], calRisk: [], every: false, tg: {} });

/* name, tier, the levels it runs through, the shape the body takes, and what works hardest */
const SKILLS = [
  ['Inverted Hang', 1, 'Ultra Beginner → Beginner → Intermediate', 'invhang', 'lats abs shoulders'], ['Rolls (Front / Back)', 1, 'Ultra Beginner → Beginner → Intermediate', 'roll', 'abs obliques'], ['Basic Bar Swings', 2, 'Ultra Beginner → Beginner → Intermediate', 'swing', 'lats forearms abs'],
  ['Frogstand', 2, 'Ultra Beginner → Beginner → Intermediate', 'frog', 'shoulders triceps abs'], ['Crow Pose', 3, 'Ultra Beginner → Intermediate → Advanced', 'crow', 'shoulders triceps abs'], ['Handstand 1 – Foundation', 2, 'Ultra Beginner', 'dog', 'shoulders traps'],
  ['Handstand 2 – Wall Line', 3, 'Beginner', 'wall', 'shoulders traps abs'], ['Handstand 3 – Kick-up & Balance', 4, 'Beginner → Intermediate', 'kick', 'shoulders glutes abs'], ['Handstand 4 – Freestanding Mastery', 6, 'Intermediate → Advanced → Advanced', 'hs', 'shoulders traps abs forearms'],
  ['Elbow Lever', 5, 'Beginner → Intermediate → Advanced', 'elbow', 'lowback glutes forearms'], ['Back Lever', 6, 'Beginner → Intermediate → Advanced', 'back', 'lats lowback chest'], ['Front Lever', 8, 'Beginner → Advanced', 'front', 'lats abs triceps'], ['Planche', 9, 'Beginner → Intermediate → Advanced', 'planche', 'shoulders chest abs'],
  ['Planche Push-up', 10, 'Intermediate → Advanced → Advanced', 'planchepu', 'shoulders chest triceps'], ['Muscle-Up', 8, 'Intermediate → Advanced', 'muscleup', 'lats chest triceps'], ['L-Sit → V-Sit', 5, 'Beginner → Advanced', 'lvsit', 'abs quads triceps'], ['Human Flag', 9, 'Intermediate → Advanced', 'flag', 'obliques lats shoulders'],
  ['Press to Handstand', 7, 'Intermediate → Advanced', 'presshs', 'shoulders abs adductors'], ['One-Arm Chin-Up', 9, 'Intermediate → Advanced', 'oac', 'biceps lats forearms']
];
const HOLDS = [['L-sit', 'lsit', 'abs quads triceps'], ['Wall handstand', 'wall', 'shoulders traps abs'], ['Tuck front lever', 'tuckfront', 'lats abs'], ['Planche lean', 'lean', 'shoulders chest abs']], HOLD_T = ["Can't", 'Under 10 s', '10–20 s', '20 s+'];
const CALPLAN = [['Ultra Beginner Full-Body Foundation', 3, 'Full Body', 40], ['Beginner Strength Builder', 3, 'Full Body', 50], ['Strength Foundation (Upper / Lower)', 4, 'Upper Lower', 60], ['Strength + Skill (Push / Pull / Legs)', 5, 'Push Pull Legs', 88], ['Advanced Athlete Peak Block', 6, 'Push Pull Legs', 88]];

/* the goal sheet: one number to set, and what twelve weeks of it look like */
const PACE = {
  'Lose Fat': { name: 'Fat loss pace', u: 'kg / week', d: .5, a: .1, b: 1, st: .05, dp: 2, hard: v => v > .75 ? 2 : v > .3 ? 1 : 0, line: 'And keep the muscle you worked for.', say: (v, w) => ["You'll be ", `${(w - v * 12).toFixed(1)} kg`, ' by'], end: (v, w) => w - v * 12, lab: (v, w) => `${(w - v * 12).toFixed(1)} kg` },
  'Gain Muscle': { name: 'Muscle gain pace', u: 'kg / week', d: .25, a: .05, b: .5, st: .05, dp: 2, hard: v => v > .35 ? 2 : v > .15 ? 1 : 0, line: 'Lean, steady size that sticks.', say: (v, w) => ["You'll be ", `${(w + v * 12).toFixed(1)} kg`, ' by'], end: (v, w) => w + v * 12, lab: (v, w) => `${(w + v * 12).toFixed(1)} kg` },
  Recomposition: { name: 'Recomp pace', u: 'kg fat / week', d: .25, a: .1, b: .5, st: .05, dp: 2, hard: v => v > .35 ? 2 : v > .15 ? 1 : 0, line: 'Leaner and stronger at almost the same weight.', say: v => ["You'll drop ", `${+(v * 12).toFixed(1)} kg fat`, ' by'], end: (v, w) => w - v * 4.8, lab: (v, w) => `${(w - v * 4.8).toFixed(1)} kg` },
  Lifestyle: { name: 'Active minutes', u: 'min / week', d: 150, a: 60, b: 420, st: 10, dp: 0, hard: v => v > 300 ? 2 : v > 180 ? 1 : 0, line: 'More energy, deeper sleep, steadier mood.', say: v => ["You'll bank ", `${Math.round(v / 5)} active hrs`, ' by'], lab: v => `${Math.round(v / 5)} hrs`, start: '0 hrs' },
  Maintain: { name: 'Weight range', u: 'kg', pre: '± ', d: 1.5, a: .5, b: 3, st: .1, dp: 1, hard: v => v < 1 ? 2 : v < 2.2 ? 1 : 0, line: 'Week after week, without the yo-yo.', say: (v, w) => ["You'll hold ", `${w.toFixed(1)} kg`, ' through'], lab: (v, w) => `${(w - v).toFixed(1)} kg – ${(w + v).toFixed(1)} kg`, band: 1 }
};
const DIFF = [['Easy', '#4fe08a', 'Gentle and sustainable. Easy to stick with.'], ['Moderate', '#ffc93c', 'A solid push. Consistency carries it.'], ['Hard', '#ff7a30', 'Aggressive. WAVE will watch recovery closely.']];

/* K is what app.js lends: its helpers, and live access to the answers and the screen */
function paths(K) {
  const { el, $, esc, icon, lum, body, cast, orb, liq, phone, BUILD, SHAPE, keyOf } = K, cl = clamp;
  const own = () => !['Gym', 'Calisthenics', 'Yoga'].includes(K.A.train), path = () => own() ? 'own' : K.A.train, sports = () => [...[].concat(K.A.sport).filter(q => q !== 'No'), ...(K.A.more[14] || [])];
  /* ---------- who sees what ---------- */
  const heartYes = () => K.A.hc[0], hyp = () => heartYes() && /blood|Both/.test(K.A.heart);
  const flow = () => {
    const A = K.A, p = path(), L = [1, 1.2, 1.4, 2, 3, 4, 5, 6, 7, 8, 9]; if (/Lose|Gain/.test(A.goal)) L.push(9.5); L.push(10, 11, 12, 13, 14); if (sports().length) L.push(14.5); L.push(15);
    if (p !== 'own') L.push(16);
    if (p === 'Yoga') L.push(16.1, 16.2, 16.3, 16.4, 16.5, 16.6, 16.7, 20, 21);
    else if (p === 'Calisthenics') L.push(17, 17.2, 17.4, 17.6, 17.8, 20, 21, 22.5);
    else if (p === 'Gym') { L.push(17, 18); if (A.history !== 'Not yet') L.push(18.5); L.push(19, 20, 21, 22); }
    else L.push(20, 21);
    L.push(23); if (K.hurts().length) L.push(24);
    L.push(25, 26, 27, 28, 29, 30); if (heartYes()) L.push(30.2); if (hyp()) L.push(30.4); if (A.hc[3]) L.push(30.6); if (p === 'Calisthenics') L.push(30.8);
    L.push(31, 32); if (A.health !== 'Allow') L.push(33); return L.concat(34, 35, 36, 37, 38, 38.3, 38.6, 40);
  };
  const hop = (n, d) => { const L = flow(), i = L.indexOf(n); if (i >= 0) return L[cl(i + d, 0, L.length - 1)]; const near = d > 0 ? L.find(q => q > n) : [...L].reverse().find(q => q < n); return near ?? n; };
  const part = n => { const L = flow().filter(q => q >= 2 && SCREENS[q].ch === SCREENS[n].ch), i = L.indexOf(n); return ((i < 0 ? L.filter(q => q < n).length : i) + 1) / (L.length + (SCREENS[n].ch === 5 ? 2 : 0)); };
  /* 0 ultra beginner, 1 beginner, 2 beginner to intermediate, 3 intermediate, 4 advanced */
  const level = () => { const i = ORDER.history.indexOf(K.A.history); return i < 2 ? 0 : i - 1; };
  const need = () => path() === 'Calisthenics' ? CALPLAN[level()][3] : level() ? 50 : 40, best = () => path() === 'Calisthenics' ? CALPLAN[level()][1] : [3, 3, 4, 4, 5][level()];

  /* the parts of a screen that depend on earlier answers */
  const dress = n => {
    const A = K.A; if (n === 16) { SCREENS[16].opts = [o('None', '', 'nod'), ...[['Gym', 'Weights and machines'], ['Calisthenics', 'Bodyweight strength and skills'], ['Yoga', 'Flexibility, balance and calm']].filter(q => q[0] !== A.train).map(q => o(q[0], q[1], 'nod'))]; if (A.second === A.train) A.second = 'None'; ART[16] = i => i ? ({ html: tileIcon({ Gym: 'gym', Calisthenics: 'gymrings', Yoga: 'lotus' }[SCREENS[16].opts[i].label]), top: 1 }) : {}; }
    if (n === 20) { const c = path() === 'Calisthenics' && CALPLAN[level()]; SCREENS[20].s = c ? `${c[0]} runs ${c[1]} sessions a week, so pick at least ${c[1]}, ideally not back-to-back.` : 'Pick every day that could work.'; }
    if (n === 9.5 && !K.answered.has(9.5)) A.target = suggest();
  };
  const floorKg = () => Math.ceil(18.5 * (K.A.height / 100) ** 2), suggest = () => { const A = K.A; return A.goal === 'Lose Fat' ? Math.max(floorKg(), Math.round(A.weight * .9)) : Math.round(A.weight * 1.04); };

  /* ---------- a body that turns from one shape into the next ---------- */
  const groups = (s, k = 1) => Object.fromEntries(s.split(' ').map(g => [g, k]));
  function figure(shape, y, s, yaw, lit = {}) {
    let Y = yaw, L = lit, S = s; const f = cast.add({ pose: 'skill', opt: { a: shape, b: null, k: 0 }, s, cy: 0, x: 220, y, yaw, sway: .10, sex: K.sex(), lit: () => L, delay: .12, i: 0, step: (q, dt) => {
      const p = q.opt; if (p.b) { p.k += K.orb.reduced ? 1 : dt / .85; if (p.k >= 1) { p.a = p.b; p.b = null; p.k = 0; } } const e = Math.min(1, dt * 4.2); q.yaw += (Y - q.yaw) * e; q.s += (S - q.s) * e;
    } });
    return { f, to(name, yw = Y, l = L, sz = S) { const p = f.opt; Y = yw; L = l; S = sz; if ((p.b || p.a) === name) return; if (p.b && p.now) p.a = p.now; else if (p.b) p.a = SKLERP(SKAT(p.a, f.t), SKAT(p.b, f.t), ease01(Math.min(1, p.k))); p.b = name; p.k = 0; }, light(l) { L = l; } };
  }
  const FACE = { flag: .12, tree: .25, warrior: .2, stand: .35, child: 1.25, foldlow: 1.12, foldmid: 1.12, foldhigh: 1.12, front: 1.25, back: 1.25, tuckfront: 1.2, planche: 1.25, planchepu: 1.25, elbow: 1.25, lean: 1.25 }, face = q => FACE[q] ?? 1.02;
  const SIZE = { frog: 13, crow: 13, dog: 13.4, roll: 14, lvsit: 13, lsit: 13.4, presshs: 9.6, hs: 9.8, wall: 9.8, kick: 9.8, swing: 8, invhang: 10.6, muscleup: 10, oac: 9.6, flag: 10.6, front: 11.6, back: 11.6, tuckfront: 13, planche: 11.6, planchepu: 11.6, elbow: 11.6, lean: 11.6, tree: 10.4, vinyasa: 11, warrior: 10.6, child: 13.5, chair: 11.5, foldlow: 19.5, foldmid: 19.5, foldhigh: 19.5 };

  /* ---------- small tools ---------- */
  const tween = (ms, f, done) => { let dead = 0; const t0 = performance.now(), v = K.view, go = t => { if (dead || K.view !== v) return; const p = orb.reduced ? 1 : cl((t - t0) / ms, 0, 1); f(1 - (1 - p) ** 3); if (p < 1) requestAnimationFrame(go); else done?.(); }; requestAnimationFrame(go); return () => { dead = 1; }; };
  /* a ruler you pull, like the one for body weight */
  function ruler(box, y, o) {
    const PX = o.px, tape = el(`<div class="tape" style="top:${y}px"><div class="strip" style="width:${(o.max - o.min) / o.step * PX + 2}px;--px:${PX}px;--big:${PX * (o.big || 10)}px"></div><u></u><input type="range" min="${o.min}" max="${o.max}" step="${o.step}" aria-label="${esc(o.label)}"></div>`), strip = $('.strip', tape), inp = $('input', tape); box.append(tape); let v = o.v, raf = 0, vel = 0, g = null, rest = 0;
    const draw = () => { strip.style.transform = `translateX(${(-(v - o.min) / o.step * PX).toFixed(1)}px)`; }, snap = q => Math.round(q / o.step) * o.step, set = (q, say = true) => { const was = snap(v); v = cl(q, o.min, o.max); draw(); const now = snap(v); inp.value = now; if (say) { o.on(now); if (now !== was) orb.emit('detent'); } };
    inp.addEventListener('input', () => set(+inp.value)); tape.addEventListener('pointerdown', e => { cancelAnimationFrame(raf); g = { x: e.clientX, t: e.timeStamp }; vel = 0; tape.setPointerCapture(e.pointerId); });
    tape.addEventListener('pointermove', e => { if (!g) return; const d = (g.x - e.clientX) / K.scale / PX * o.step, dt = Math.max(4, e.timeStamp - g.t); vel = vel * .6 + d / dt * 6.4; g = { x: e.clientX, t: e.timeStamp }; set(v + d); });
    const up = () => { if (!g) return; g = null; const m = K.view, go = () => { if (K.view !== m) return; vel *= .94; if (Math.abs(vel) > o.step * .05 && !orb.reduced) { set(v + vel); raf = requestAnimationFrame(go); } else set(snap(v)); }; go(); }; tape.addEventListener('pointerup', up); tape.addEventListener('pointercancel', up);
    tape.addEventListener('wheel', e => { e.preventDefault(); cancelAnimationFrame(raf); const d = Math.abs(e.deltaX) > Math.abs(e.deltaY) ? e.deltaX : e.deltaY; set(v + cl(d / 30, -2, 2) * o.step); clearTimeout(rest); rest = setTimeout(() => set(snap(v)), 120); }, { passive: false }); draw(); inp.value = v;
    return { glide(q) { cancelAnimationFrame(raf); const a = v; tween(420, p => set(a + (q - a) * p, false)); } };
  }

  /* ---------- 9.5 the road from today to the target ---------- */
  function road(box, y) {
    const g = el(`<div class="road" style="top:${y}px" aria-hidden="true"><svg viewBox="0 0 408 190"><defs><linearGradient id="rd1"><stop stop-color="#7f8a6c"/><stop offset="1" stop-color="#c3ff3d"/></linearGradient><linearGradient id="rd2" x1="0" x2="0" y1="0" y2="1"><stop stop-color="#b4ee35" stop-opacity=".34"/><stop offset="1" stop-color="#b4ee35" stop-opacity="0"/></linearGradient></defs><path class="f" fill="url(#rd2)"/><path class="l" stroke="url(#rd1)"/><circle class="a" r="6"/><circle class="h" r="15"/><circle class="b" r="7.500"/></svg><p class="n"><small>Now</small><b></b></p><p class="t"><small>Target</small><b></b></p><p class="wk"></p></div>`); box.append(g); const [F, L] = [$('.f', g), $('.l', g)], cA = $('.a', g), cB = $('.b', g), cH = $('.h', g), n = $('.n', g), t = $('.t', g), wk = $('.wk', g); let cur = null, raf = 0, want = 0;
    const paint = d => { const y0 = 84 - d * 46, y1 = 84 + d * 46, x0 = 34, x1 = 374, p = `M${x0} ${y0}C${x0 + 150} ${y0} ${x1 - 150} ${y1} ${x1} ${y1}`; L.setAttribute('d', p); F.setAttribute('d', p + `V176H${x0}Z`); cA.setAttribute('cx', x0); cA.setAttribute('cy', y0); for (const c of [cB, cH]) { c.setAttribute('cx', x1); c.setAttribute('cy', y1); } n.style.transform = `translateY(${y0}px)`; t.style.transform = `translateY(${y1}px)`; };
    const go = () => { raf = 0; cur += (want - cur) * (orb.reduced ? 1 : .16); paint(cur); if (Math.abs(want - cur) > .002) raf = requestAnimationFrame(go); };
    return v => { const A = K.A, w = A.weight, lbs = A.weightUnit === 'lbs', f = q => lbs ? `${Math.round(q * 2.20462)} lbs` : `${+q.toFixed(1)} kg`, d = w - v; want = cl(d / 14, -1, 1); if (cur === null) { cur = want; paint(cur); } else if (!raf) raf = requestAnimationFrame(go); $('b', n).textContent = f(w); $('b', t).textContent = f(v); const pc = A.pace || PACE[A.goal]?.d || .5, wks = Math.round(Math.abs(d) / pc), ok = A.goal === 'Lose Fat' ? d > 0 : d < 0; g.classList.toggle('off', !ok); wk.innerHTML = !Math.abs(d) || !ok ? '' : `About <b>${wks} week${wks === 1 ? '' : 's'}</b> at ${pc.toFixed(2)} kg a week`; };
  }

  /* ---------- 14.5 the ball bounces along the days you play ---------- */
  function bounce(y0) {
    const sp = [].concat(K.A.sport).find(q => q !== 'No'), nm = { Football: 'football', Padel: 'padel', Tennis: 'tennis', Badminton: 'shuttle', Basketball: 'basket' }[sp] || 'football', mine = K.view, g = lum(`<div class="bnc" style="top:${y0 - 8}px" aria-hidden="true"><i></i><div>${icon(nm)}</div><p></p></div>`), ball = $('div', g), sh = $('i', g), txt = $('p', g); let on = [], t = 0, last = 0, at = 0, from = 220, to = 220, dir = 1;
    const X = i => 220 + (i - 3) * 55, FL = 148, T = .62; let h = 60;
    const plan = () => { if (!on.length) { from = to; to = 220; h = 34; return; } at += dir; if (at >= on.length || at < 0) { dir = -dir; at = cl(at + dir * 2, 0, on.length - 1); } if (on.length === 1) at = 0; from = to; to = X(on[at]); h = 56 + Math.min(70, Math.abs(to - from) * .34); };
    const draw = now => { if (K.view !== mine) return; requestAnimationFrame(draw); const dt = Math.min(.05, (now - last) / 1000 || .016); last = now; if (!orb.reduced) t += dt / T; while (t >= 1) { t -= 1; if (on.length) { const d = mine.querySelectorAll('.drop')[on[at]]; d?.classList.remove('hit7'); void d?.offsetWidth; d?.classList.add('hit7'); } plan(); } const q = orb.reduced ? 0 : 4 * t * (1 - t), x = from + (to - from) * t, sq = Math.max(0, 1 - q * 5) * .16; ball.style.transform = `translate(${x - 32}px,${FL - 64 - q * h}px) rotate(${(to - from) * t * .9}deg) scale(${1 + sq},${1 - sq})`; sh.style.transform = `translate(${x - 30}px,${FL - 6}px) scale(${1 - q * .45})`; sh.style.opacity = .8 - q * .5; }; requestAnimationFrame(draw);
    const put = () => { on = [...mine.querySelectorAll('.drop input')].map((q, i) => q.checked && K.answered.has(14.5) ? i : -1).filter(i => i >= 0); at = cl(at, 0, Math.max(0, on.length - 1)); g.classList.toggle('on', on.length > 0); txt.innerHTML = on.length ? `<b>${on.length}</b> conditioning day${on.length > 1 ? 's' : ''} a week` : ''; };
    mine.react = () => requestAnimationFrame(put); requestAnimationFrame(put); body(null, 220, y0 + 210, 408, 112, { kind: 3, delay: .14 });
  }

  /* ---------- 16.x yoga ---------- */
  function pick(n, y, map, first) { const A = K.A, s = SCREENS[n], v0 = K.answered.has(n) ? A[s.key] : first, m = map[v0], g = figure(m[0], y, SIZE[m[0]] || 11, face(m[0]), K.answered.has(n) ? groups(m[1]) : {}); K.view.react = v => { const q = map[v]; g.to(q[0], face(q[0]), groups(q[1]), SIZE[q[0]] || 11); }; return g; }
  /* a lotus that opens as far as your practice has */
  function lotus(y) {
    const HOW = { Beginner: .32, Intermediate: .64, Advanced: 1 }, g = lum(`<floww-lotus class="bloom" style="top:${y}px" open="${K.answered.has(16.1) ? HOW[K.A.yLevel] : 0}" aria-hidden="true"></floww-lotus>`); g.toggleAttribute('still', !!K.orb.reduced); K.view.react = q => { g.open = HOW[q]; };
  }
  /* 16.4 say yes and the candle is lit. The switch under it is one piece of glass with a thumb that runs to your answer; you can tap a side or drag it */
  BUILD.duo = (s, n, y0) => {
    y0 -= 28; const box = el('<div class="hit"></div>'), A = K.A, me = K.view, done = K.answered.has(n), V = ['Yes', 'No'], w = el(`<div class="calm" style="top:${y0 + 4}px" aria-hidden="true"><canvas></canvas></div>`), g = el(`<div class="duo" role="radiogroup" aria-label="${s.t}" style="top:${y0 + 386}px"><i></i>${V.map((v, i) => `<button role="radio">${v}</button>`).join('')}</div>`); box.append(w, g);
    const light = candle($('canvas', w), { alive: () => K.view === me && w.isConnected || !w.parentNode && K.view === me, scale: K.scale, reduced: () => K.orb.reduced, lit: done ? A[s.key] === 'Yes' : null }), th = $('i', g), bs = [...g.querySelectorAll('button')], E = 'cubic-bezier(.3,1.35,.45,1)'; let at = done ? V.indexOf(A[s.key]) : -1, from = null;
    const paint = () => { g.dataset.at = at; bs.forEach((b, i) => b.setAttribute('aria-checked', i === at)); }, set = (i, x) => {
      const was = at; if (i === was && x == null) return; at = i; paint(); if (!orb.reduced) { const a = x ?? was * 130, b = i * 130; th.getAnimations().forEach(q => q.cancel()); if (was < 0) th.animate([{ transform: `translateX(${b}px) scale(.72,.6)`, opacity: 0 }, { transform: `translateX(${b}px) scale(1)`, opacity: 1 }], { duration: 380, easing: E }); else if (Math.abs(a - b) > 2) th.animate([{ transform: `translateX(${a}px) scale(1)` }, { transform: `translateX(${(a + b) / 2}px) scale(1.16,.90)`, offset: .38 }, { transform: `translateX(${b}px) scale(1)` }], { duration: 460, easing: 'cubic-bezier(.35,.9,.3,1)' }); }
      if (i !== was) { A[s.key] = V[i]; K.mark1(n); orb.emit('tick'); light?.(i === 0); }
    };
    bs.forEach((b, i) => b.addEventListener('click', () => set(i)));
    g.addEventListener('pointerdown', e => { if (at < 0) return; from = { x: e.clientX, d: 0, a: at * 130 }; }); g.addEventListener('pointermove', e => { if (!from) return; from.d = (e.clientX - from.x) / K.scale; if (Math.abs(from.d) > 6) { if (!from.on) { from.on = 1; g.setPointerCapture(e.pointerId); } th.style.transform = `translateX(${Math.max(0, Math.min(130, from.a + from.d))}px)`; } });
    for (const q of ['pointerup', 'pointercancel']) g.addEventListener(q, () => { const f = from; from = null; if (!f?.on) return; const x = Math.max(0, Math.min(130, f.a + f.d)); th.style.transform = ''; set(x > 65 ? 1 : 0, x); });
    paint(); K.bottom = y0 + 450; return box;
  };
  /* 16.5 how far do you bend: a spring answers for you. Low stands short and stiff, moderate leans over, high flows into a full arch */
  function coil(y) { const HOW = { Low: .03, Moderate: .5, High: 1 }, g = lum(`<floww-coil class="coil" style="top:${y}px" flex="${K.answered.has(16.5) ? HOW[K.A.yFlex] : .22}" aria-hidden="true"></floww-coil>`); g.toggleAttribute('still', !!K.orb.reduced); K.view.react = v => { g.flex = HOW[v]; }; }
  /* the day over one sea, everything on the centre line. Morning: the sun is half out of the water. Afternoon: it has risen straight up from there and burns yellow.
     Evening: it goes straight down, and then the moon comes up in its place. Flexible: both, small, the sun on the left and the moon on the right */
  function sky(y) {
    const g = lum(`<div class="day" style="top:${y}px" aria-hidden="true"><canvas></canvas><canvas></canvas></div>`), [a, b] = g.children, me = K.view, sun = K.light(a, me, 'sun'), moon = K.light(b, me, 'moon'), cl = (x, p, q) => Math.min(q, Math.max(p, x)), io = x => .5 - .5 * Math.cos(Math.PI * x);
    /* [how high, where across, how big, how yellow] for the sun and the moon; 0 high is under the water, .42 is half out. All four move on one curve, so colour, glow and height change together */
    const D = [0], TO = { none: [[.31, 220, 1, 0], D], Morning: [[.42, 220, 1, 0], D], Afternoon: [[.955, 220, 1, 1], D], Evening: [D, [.96, 220, 1, 0]], Flexible: [[.855, 126, .6, 0], [.855, 314, .6, 0]] }, full = (t, c) => t.length > 1 ? [...t] : [0, c[1], c[2], 0]; let S = TO[K.answered.has(16.6) ? K.A.yTime : 'none'].map(t => full(t, [0, 220, 1, 0])), go = 0;
    const at = h => 236 - 138 * h, up = y => cl((232 - y) / 26, 0, 1), put = () => { const [[sh, sx, sg, sy], [mh, mx, mg]] = S, u = at(sh), v = at(mh); sun({ now: 1, x: sx, y: u, e: .42 + .58 * cl((190 - u) / 78, 0, 1), solid: sy, size: sg }); moon({ now: 1, x: mx, y: v, e: .6 + .4 * cl((196 - v) / 78, 0, 1), solid: cl((mx - 220) / 94, 0, 1), size: mg }); a.style.opacity = up(u); b.style.opacity = up(v); };
    K.view.react = v => {
      const id = ++go, A0 = S.map(q => [...q]), B = TO[v].map((t, i) => full(t, A0[i])); A0.forEach((q, i) => { if (q[0] < .04) { q[0] = 0; q[1] = B[i][1]; q[2] = B[i][2]; q[3] = 0; } });      /* what is under water comes up right where it belongs */
      if (K.orb.reduced) { S = B; put(); return; } const falls = A0.map((q, i) => B[i][0] < .01 && q[0] > .01), swap = falls.some(Boolean), far = Math.max(...A0.map((q, i) => Math.max(Math.abs(B[i][0] - q[0]), Math.abs(B[i][1] - q[1]) / 130))), ms = swap ? 2300 : 900 + 1500 * far; let t0 = 0;
      const run = now => { if (go !== id || K.view !== me) return; t0 ||= now; const k = Math.min(1, (now - t0) / ms); S = A0.map((q, i) => { const p = io(swap ? falls[i] ? cl(k / .58, 0, 1) : cl((k - .36) / .64, 0, 1) : k); return q.map((x, j) => x + (B[i][j] - x) * p); }); put(); if (k < 1) requestAnimationFrame(run); }; requestAnimationFrame(run);
    };
    put();
  }

  /* ---------- 17.2 three towers of reps ---------- */
  BUILD.towers = (s, n, y0) => {
    const R = [['Push-ups', 60], ['Pull-ups', 30], ['Dips', 40]], N = 15, H = 336, box = el('<div class="hit"></div>'); y0 += 14;
    R.forEach(([nm, max], c) => {
      const t = el(`<div class="twr" style="left:${20 + c * 137}px;top:${y0}px;--i:${c}"><p><b></b><small>reps</small></p><div class="bx">${Array.from({ length: N }, (_, i) => `<i></i>`).join('')}<canvas aria-hidden="true"></canvas></div><h3>${nm}</h3><input type="range" min="0" max="${max}" step="1" aria-label="${nm}" aria-orientation="vertical"></div>`), num = $('b', t), cv = $('canvas', t), inp = $('input', t), bx = $('.bx', t), me = K.view; box.append(t);
      /* one column that behaves like a real thing. L is the level in tiles and glides to your finger; a tile grows as the level passes it;
         every tile hangs on its neighbours (d: how far it is pushed down), so a move at the top runs through the stack as a soft wave. Drawn on one canvas per column */
      const W = 126, k = Math.min(3, Math.max(2, K.scale * (devicePixelRatio || 1))), x = cv.getContext('2d'), P = 21.667, TH = 16.667, d = new Float32Array(N), w = new Float32Array(N), hue = i => { const m = Math.min(1, i * .071), c = (p, q) => Math.round(p + (q - p) * m); return [c(124, 220), c(194, 255), c(44, 94)]; }; cv.width = W * k; cv.height = H * k;
      let was = -1, L = 0, V = 0, hot = 0, nv = 0, held = 0, aim = 0, busy = false, last = 0;
      const snap = v => v <= 0 ? 0 : Math.max(1, Math.round(v / max * N)), draw = () => {
        x.setTransform(k, 0, 0, k, 0, 0); x.clearRect(0, 0, W, H);
        for (let i = 0; i < N; i++) {
          const a = cl(L - i, 0, 1); if (a <= .01) break; const e = a * a * (3 - 2 * a), press = d[i] - (i ? d[i - 1] : 0), sy = cl(1 - press * .055, .74, 1.2) * (.30 + .70 * e), sx = (1 + (1 - cl(1 - press * .055, .74, 1.2)) * .16) * (.44 + .56 * e), near = Math.exp(-((i + .5 - L) ** 2) / 5) * hot, cy = H - 8 - TH / 2 - i * P + d[i] - (1 - e) * 5, w2 = 110 * sx, h2 = TH * sy, X = W / 2 - w2 / 2, Y = cy - h2 / 2, [r, g, b] = hue(i), li = (c, q) => Math.round(c + (q - c) * near * .62), rt = i === N - 1 ? 14 : Math.min(8, h2 / 2), rb = i ? Math.min(8, h2 / 2) : 14;
          x.globalAlpha = Math.min(1, a * 2.4); x.beginPath(); x.roundRect(X, Y, w2, h2, [rt, rt, rb, rb]); x.shadowColor = near > .04 ? `rgba(200,255,80,${near * .55})` : 'rgba(0,0,0,.4)'; x.shadowBlur = (near > .04 ? 5 + 9 * near : 5) * k; x.shadowOffsetY = near > .04 ? 0 : 2 * k; x.fillStyle = `rgb(${li(r, 232)},${li(g, 255)},${li(b, 120)})`; x.fill(); x.shadowColor = 'transparent';
          const f = x.createLinearGradient(0, Y, 0, Y + h2); f.addColorStop(0, 'rgba(255,255,255,.34)'); f.addColorStop(.34, 'rgba(255,255,255,0)'); f.addColorStop(.6, 'rgba(0,0,0,0)'); f.addColorStop(1, 'rgba(0,0,0,.16)'); x.fillStyle = f; x.fill(); x.save(); x.clip(); x.fillStyle = 'rgba(255,255,255,.42)'; x.fillRect(X, Y, w2, 1); x.restore();
        } x.globalAlpha = 1;
      };
      const flow = now => {
        if (K.view !== me) { busy = false; return; } const dt = last ? Math.min(.04, (now - last) / 1000) : 1 / 60, n2 = 6, h = dt / n2; last = now; const to = held ? aim : snap(was);
        for (let q = 0; q < n2; q++) {
          const L0 = L; if (held > 1) { L += (to - L) * (1 - Math.exp(-h * 26)); V = (L - L0) / h; } else { V += ((to - L) * 150 - V * 17) * h; L += V * h; } if (L < 0) { L = 0; V = 0; }
          for (let i = 0; i < N; i++) { const lo = i ? d[i - 1] : 0, up = i < N - 1 ? d[i + 1] : d[i], f = Math.exp(-((i + 1 - L) ** 2) / 3); w[i] += (-120 * d[i] + 1100 * (lo + up - 2 * d[i]) - 10 * w[i] + cl(V, -42, 42) * 30 * f) * h; } for (let i = 0; i < N; i++) d[i] = cl(d[i] + w[i] * h, -7, 7);
        }
        hot += (Math.min(1, Math.abs(V) / 13) - hot) * (1 - Math.exp(-dt * (Math.abs(V) / 13 > hot ? 22 : 5))); nv += (was - nv) * (1 - Math.exp(-dt * (held > 1 ? 34 : 11))); if (Math.abs(was - nv) < .5) nv = was; num.textContent = Math.round(nv); num.style.transform = `scale(${(1 + hot * .07).toFixed(3)})`; draw();
        let e = Math.abs(to - L) + Math.abs(V) * .05 + hot + Math.abs(was - nv); for (let i = 0; i < N; i++) e += Math.abs(d[i]) + Math.abs(w[i]) * .02; if (e > .03 || held) requestAnimationFrame(flow); else { L = to; V = hot = 0; d.fill(0); w.fill(0); num.style.transform = ''; draw(); busy = false; }
      };
      const wake = () => { if (!busy) { busy = true; last = 0; requestAnimationFrame(flow); } }, put = v => { v = cl(Math.round(v), 0, max); if (v === was) return; const first = was < 0; if (!first) orb.emit('detent'); was = v; K.A.reps[nm] = v; inp.value = v; inp.setAttribute('aria-valuetext', `${v} reps`); t.classList.toggle('on', v > 0); if (first || orb.reduced) { nv = v; num.textContent = v; L = snap(v); draw(); return; } wake(); };
      const at = e => { const r = bx.getBoundingClientRect(), f = 1 - (e.clientY - r.top) / r.height; aim = cl((f * H - 8) / P + .35, 0, N); put(f * max * 1.02); if (!orb.reduced) wake(); }; let y00 = 0; t.addEventListener('pointerdown', e => { held = 1; y00 = e.clientY; t.setPointerCapture(e.pointerId); at(e); }); t.addEventListener('pointermove', e => { if (!held) return; if (held === 1 && Math.abs(e.clientY - y00) > 4) held = 2; at(e); }); for (const q of ['pointerup', 'pointercancel']) t.addEventListener(q, () => { if (!held) return; held = 0; if (!orb.reduced) wake(); }); t.addEventListener('wheel', e => { e.preventDefault(); put(was - Math.sign(e.deltaY)); }, { passive: false }); inp.addEventListener('input', () => put(+inp.value)); put(K.A.reps[nm]);
    }); K.bottom = y0 + H + 90; return box;
  };

  /* ---------- 17.4 four holds: a name, a time, a plain slider ---------- */
  BUILD.holds = (s, n, y0) => {
    const H = K.A.holds, SAY = [["Can't", 'yet'], ['<10', 'sec'], ['10–20', 'sec'], ['20+', 'sec']], box = el(`<div class="hit hd" style="top:${y0 + 14}px"></div>`);
    HOLDS.forEach(([nm], r) => {
      const g = el(`<div class="hd1" style="--i:${r}"><h3>${nm}</h3><b></b><div class="hdt"><s></s><s></s><s></s><s></s><u></u><i></i></div><input type="range" min="0" max="3" step="1" aria-label="${nm}"></div>`), t = $('.hdt', g), val = $('b', g), inp = $('input', g); let at = HOLD_T.indexOf(H[nm]), held = false, was = at; box.append(g);
      const show = f => { t.style.setProperty('--f', f ?? Math.max(0, at) / 3); if (at !== was || !val.firstChild) { val.innerHTML = at < 0 ? '<small>Not set</small>' : `<span>${SAY[at][0]}</span><small>${SAY[at][1]}</small>`; if (at !== was && !orb.reduced) val.firstChild.animate([{ transform: `translateY(${at > was ? 10 : -10}px)`, opacity: 0 }, { transform: 'none', opacity: 1 }], { duration: 240, easing: 'cubic-bezier(.2,.9,.3,1)' }); was = at; } g.classList.toggle('on', at >= 0); inp.value = Math.max(0, at); inp.setAttribute('aria-valuetext', at < 0 ? 'not set' : HOLD_T[at]); };
      const put = i => { if (i === at) return; at = i; H[nm] = HOLD_T[i]; orb.emit('detent'); if (HOLDS.every(q => H[q[0]])) K.mark1(n); }, go = e => { const q = t.getBoundingClientRect(), th = 24 * K.scale, f = cl((e.clientX - q.left - th / 2) / (q.width - th), 0, 1); put(Math.round(f * 3)); return f; };
      g.addEventListener('pointerdown', e => { held = true; g.setPointerCapture(e.pointerId); go(e); show(); }); g.addEventListener('pointermove', e => { if (!held) return; g.classList.add('dn'); show(go(e)); }); for (const q of ['pointerup', 'pointercancel']) g.addEventListener(q, () => { if (!held) return; held = false; g.classList.remove('dn'); show(); }); inp.addEventListener('input', () => { put(+inp.value); show(); }); show();
    }); K.bottom = y0 + 420; return box;
  };
  BUILD.skill = (s, n, y0) => {
    const two = n === 17.8, L = SKILLS.filter(q => !two || q[0] !== K.A.skill1), names = [...(two ? ['None'] : []), ...L.map(q => q[0])], by = v => SKILLS.find(q => q[0] === v), at = () => Math.max(0, names.indexOf(K.answered.has(n) || two ? K.A[s.key] : names[0])); if (two && names.indexOf(K.A.skill2) < 0) K.A.skill2 = 'None'; if (!K.answered.has(n)) K.A[s.key] = names[at()];
    const T = y0 + 54, q0 = by(names[at()]), info = lum(`<div class="tier wide10" style="top:${T}px"><p class="ds" aria-hidden="true">${'<i></i>'.repeat(10)}</p><p class="tx" aria-live="polite"></p></div>`), dots = [...info.querySelectorAll('i')], tx = $('.tx', info);
    const put = i => { const q = by(names[i]); K.A[s.key] = names[i]; K.mark1(n); label(q); };
    const label = q => { dots.forEach((d, i) => { d.classList.toggle('on', !!q && i < q[1]); d.style.setProperty('--h', i / 9); }); tx.innerHTML = q ? `<b>Tier ${q[1]}/10</b> · ${q[2]}` : 'Primary only'; }; label(q0);
    const box = K.picker({ ...s, label: s.t, kind: 'skillw' }, n, T + 84, [{ name: s.t, w: 372, loop: 1, list: names, get: () => Math.max(0, names.indexOf(K.A[s.key])), set: i => put(i) }]); box.addEventListener('pointerup', () => { if (!K.answered.has(n)) K.mark1(n); }); K.bottom = T + 310; return box;
  };

  /* ---------- 18.5 load the bar ---------- */
  const PL = [[25, 66, '#dcff7a', '#a6e22e', '#5c9412'], [20, 66, '#5a6054', '#2f332b', '#121410'], [15, 57, '#f7f9f2', '#c3c9ba', '#757c6c'], [10, 48, '#dcff7a', '#a6e22e', '#5c9412'], [5, 38, '#5a6054', '#2f332b', '#121410'], [2.5, 30, '#f7f9f2', '#c3c9ba', '#757c6c']];
  BUILD.lifts = (s, n, y0) => {
    const A = K.A.lifts, NM = [['Squat', 300], ['Bench press', 250], ['Deadlift', 300], ['Overhead press', 250]], box = el('<div class="hit"></div>'), tabs = el(`<div class="ltabs" style="top:${y0 - 6}px" role="tablist">${NM.map((q, i) => `<button role="tab" data-i="${i}"><small>${q[0]}</small><b></b></button>`).join('')}</div>`), bar = lum(`<div class="bbar" style="top:${y0 + 72}px" aria-hidden="true"><svg viewBox="-220 -85 440 170"><defs>${PL.map((q, i) => `<linearGradient id="pf${i}" x1=".2" y1="0" x2=".7" y2="1"><stop stop-color="${q[2]}"/><stop offset=".5" stop-color="${q[3]}"/><stop offset="1" stop-color="${q[4]}"/></linearGradient><linearGradient id="ps${i}" x1="0" y1="0" x2="0" y2="1"><stop stop-color="${q[3]}"/><stop offset=".22" stop-color="${q[2]}"/><stop offset="1" stop-color="${q[4]}"/></linearGradient>`).join('')}<linearGradient id="pm" x1="0" y1="0" x2="0" y2="1"><stop stop-color="#8d9385"/><stop offset=".25" stop-color="#fdfef9"/><stop offset=".55" stop-color="#a3a998"/><stop offset="1" stop-color="#43473c"/></linearGradient><radialGradient id="pg"><stop stop-color="#000" stop-opacity=".6"/><stop offset="1" stop-color="#000" stop-opacity="0"/></radialGradient></defs><ellipse cy="76" rx="200" ry="9" fill="url(#pg)"/><g class="bend"><rect x="-212" y="-6" width="424" height="12" rx="3" fill="url(#pm)"/><rect x="-100" y="-4.600" width="200" height="9.200" fill="url(#pm)"/><g class="pl"></g><g class="pr"></g>${[-104, 96].map(x => `<rect x="${x}" y="-13" width="8" height="26" rx="2.500" fill="url(#pm)"/>`).join('')}</g></svg></div>`), num = el(`<div class="num" style="top:${y0 + 246}px" aria-hidden="true"></div>`), pr = $('.pr', bar), pl = $('.pl', bar), bend = $('.bend', bar); box.append(tabs, num); let k = 0, now = [];
    const NS = 'http://www.w3.org/2000/svg', plate = (i, side) => { const [, R] = PL[i], w = 11, r = R * .30, g = document.createElementNS(NS, 'g'); g.setAttribute('class', 'plx'); g.innerHTML = `<g class="in" style="--s:${side}"><ellipse cx="${-w}" rx="${r}" ry="${R}" fill="url(#ps${i})"/><rect x="${-w}" y="${-R}" width="${w}" height="${R * 2}" fill="url(#ps${i})"/><ellipse rx="${r}" ry="${R}" fill="url(#pf${i})"/><ellipse rx="${r * .8}" ry="${R * .8}" fill="none" stroke="#000" stroke-opacity=".22" stroke-width="1.400"/><ellipse rx="${r * .34}" ry="${R * .34}" fill="#000" fill-opacity=".25"/><ellipse rx="${r * .22}" ry="${R * .22}" fill="url(#pm)"/></g>`; return g; };
    const load = kg => { let left = Math.max(0, (kg - 20) / 2); const L = []; PL.forEach(([w], i) => { while (left >= w - .01 && L.length < 7) { L.push(i); left -= w; } }); let same = 0; while (same < L.length && same < now.length && L[same] === now[same]) same++; for (let i = now.length - 1; i >= same; i--) { pr.children[i]?.remove(); pl.children[pl.children.length - 1 - i]?.remove(); } let x = 116; L.forEach((q, i) => { if (i >= same) { const a = plate(q, 1), b = plate(q, -1); a.setAttribute('transform', `translate(${x} 0)`); b.setAttribute('transform', `translate(${-x + 11} 0)`); pr.append(a); pl.prepend(b); } x += 12.5; }); now = L; bend.style.setProperty('--b', cl(kg / 300, 0, 1)); bar.classList.toggle('none', kg < 20); };
    const show = () => { const v = A[NM[k][0]]; num.innerHTML = `<span>${v || 0}</span><small>kg</small>`; load(v); [...tabs.children].forEach((b, i) => { b.classList.toggle('now', i === k); b.setAttribute('aria-selected', i === k); $('b', b).textContent = A[NM[i][0]] ? A[NM[i][0]] + ' kg' : '0 kg'; b.classList.toggle('ok', !!A[NM[i][0]]); }); };
    const tp = ruler(box, y0 + 330, { min: 0, max: 300, step: 2.5, px: 11, big: 4, v: A[NM[0][0]], label: 'Weight in kg', on: v => { A[NM[k][0]] = Math.min(v, NM[k][1]); show(); } }); tabs.addEventListener('click', e => { const b = e.target.closest('button'); if (!b || +b.dataset.i === k) return; k = +b.dataset.i; tp.glide(A[NM[k][0]]); show(); orb.emit('detent'); });
    const st = el(`<div class="reps8" style="top:${y0 + 414}px" role="group" aria-label="Reps in those sets"><p>Reps in those sets</p><div>${[3, 4, 5, 6, 7, 8].map(q => `<button aria-pressed="false">${q}</button>`).join('')}<u></u></div></div>`), bs = [...st.querySelectorAll('button')], rp = () => { bs.forEach(b => b.setAttribute('aria-pressed', +b.textContent === A.reps)); st.style.setProperty('--q', A.reps - 3); }; box.append(st); st.addEventListener('click', e => { const b = e.target.closest('button'); if (b) { A.reps = +b.textContent; rp(); orb.emit('detent'); } }); rp(); show(); K.bottom = y0 + 500; return box;
  };

  /* ---------- 30.4 a pressure gauge ---------- */
  function gaugeBP(y) { const g = lum(`<div class="bpg" style="top:${y}px" aria-hidden="true"><svg viewBox="-120 -112 240 150"><defs><linearGradient id="bpa"><stop stop-color="#7be04a"/><stop offset=".5" stop-color="#ffd23f"/><stop offset="1" stop-color="#ff5a3c"/></linearGradient></defs><path d="M-88 22A92 92 0 1 1 88 22" stroke="#ffffff14" stroke-width="16"/><path d="M-88 22A92 92 0 1 1 88 22" stroke="url(#bpa)" stroke-width="16"/>${Array.from({ length: 13 }, (_, i) => `<path transform="rotate(${-104 + i * 17.33})" d="M0 -74v${i % 3 ? 5 : 9}" stroke="#ffffff66" stroke-width="2"/>`).join('')}<g class="nd"><path d="M-4 0L0 -66L4 0Z" fill="#fff"/></g><circle r="10" fill="#fff"/><circle r="4" fill="#0d0e0a"/></svg></div>`), put = v => { g.dataset.v = v; }; K.view.react = put; g.dataset.v = K.answered.has(30.4) ? K.A.bp : 'none'; }

  /* how the answers are laid out, and the picture above them */
  const sh = (h, n, H, g) => Array.from({ length: n }, (_, i) => ({ x: 220, y: h + H / 2 + i * (H + g), w: 408, h: H })), two = (h, n, H, g) => Array.from({ length: n }, (_, i) => ({ x: 220 + (i % 2 ? 104.5 : -104.5), y: h + H / 2 + (i >> 1) * (H + g), w: 199, h: H }));
  Object.assign(SHAPE, { 16: () => [{ x: 220, y: 248, w: 408, h: 64 }, { x: 115.5, y: 103, w: 199, h: 206 }, { x: 324.5, y: 103, w: 199, h: 206 }], 14.5: () => Array.from({ length: 7 }, (_, i) => ({ x: 220 + (i - 3) * 55, y: 210, w: 54, h: 104 })), 16.1: () => sh(268, 3, 72, 9), 16.2: () => sh(0, 5, 72, 9), 16.3: () => sh(0, 5, 72, 9), 16.4: () => two(330, 2, 66, 10), 16.5: () => sh(250, 3, 72, 9), 16.6: () => two(250, 4, 78, 10), 16.7: () => two(0, 4, 150, 10), 22.5: () => two(0, 7, 88, 10), 30.2: () => sh(0, 3, 76, 9), 30.4: () => sh(186, 3, 72, 9), 30.6: () => two(0, 6, 64, 10), 30.8: () => sh(0, 4, 70, 9) });
  const im = (l, k = 'left') => i => l[i] ? ({ html: tileIcon(l[i]), [k]: 1 }) : {};
  Object.assign(ART, { 14.5: ART[20], 16.2: i => ({ html: `<i class="tl prop"><img alt="" decoding="sync" src="${PICS[['hatha', 'vinyasa', 'ashtanga', 'yin', 'power'][i]]}"></i>`, left: 1 }), 16.3: im(['stretch', 'joint', 'calm', 'stones', 'muscle']), 16.7: i => ({ html: `<i class="tl prop"><img alt="" decoding="sync" src="${PICS[['mat', 'blocks', 'strap', 'bolster'][i]]}"></i>`, top: 1 }), 22.5: im(['pullbar', 'gymrings', 'bands', 'parallettes', 'dipbars', 'lowbar', 'vest']), 30.2: im(['heart', 'pulse', 'both']), 30.6: im(['sugar', 'thyroid', 'cycle', 'inhaler', 'bone', 'kidney']), 30.8: im(['fine', 'eye', 'head', 'neck']) });
  const scene = (n, y0) => {
    if (n === 14.5) bounce(y0); if (n === 16.1) lotus(y0 - 10); if (n === 16.6) sky(y0 - 34); if (n === 30.4) gaugeBP(y0 - 6);
    if (n === 16.5) coil(y0 - 12);
  };

  /* ---------- sheets ---------- */
  const close = (sh, f) => { if (sh.gone) return; sh.gone = 1; const c = sh.firstElementChild; if (orb.reduced) { sh.remove(); f?.(); return; } c.animate([{ transform: 'none' }, { transform: 'translateY(60px) scale(.98)', opacity: 0 }], { duration: 190, easing: 'ease-in', fill: 'forwards' }); sh.animate([{ opacity: 1 }, { opacity: 0 }], { duration: 210, fill: 'forwards' }).onfinish = () => { sh.remove(); f?.(); }; };
  const X = '<button class="xx" aria-label="Close"><svg viewBox="0 0 16 16"><path d="M4.200 4.200l7.600 7.600M11.800 4.200l-7.600 7.600"/></svg></button>';
  function check(text, keep, fix, onKeep, onFix) {
    const sh = el(`<div class="sheet2" role="alertdialog" aria-modal="true" aria-label="Quick check"><div class="gls qc"><header>${icon('info')}<h3>Quick check</h3>${X}</header><p>${text}</p><div class="bt"><button class="no">${keep}</button><button class="go">${fix}</button></div></div></div>`); phone.append(sh); orb.emit('detent'); $('.go', sh).focus({ preventScroll: true });
    $('.no', sh).addEventListener('click', () => close(sh, onKeep)); $('.go', sh).addEventListener('click', () => close(sh, onFix)); $('.xx', sh).addEventListener('click', () => close(sh)); sh.addEventListener('click', e => { if (e.target === sh) close(sh); }); sh.addEventListener('keydown', e => { if (e.key === 'Escape') close(sh); }); return true;
  }
  /* what has to be asked once more before going on. Returns true when a sheet is open */
  const okd = {}; const guardNext = (n, go) => {
    const A = K.A, once = (k, f) => okd[k] ? false : f(() => { okd[k] = 1; go(); });
    if (n === 6) { const t = new Date(), [y, m, d] = A.born, age = t.getFullYear() - y - (t.getMonth() < m || (t.getMonth() === m && t.getDate() < d) ? 1 : 0); if (age < 18) { adult(); return true; } }
    if (n === 8 && (A.height < 120 || A.height > 220)) return once('h' + A.height, k => check(`Just checking: ${A.height} cm?`, "Yes, that's right", 'Let me fix it', k));
    if (n === 9 && (A.weight < 35 || A.weight > 200)) return once('w' + A.weight, k => check(`Just checking: ${+A.weight.toFixed(1)} kg?`, "Yes, that's right", 'Let me fix it', k));
    if (n === 9.5) { const t = Math.round(A.target), g = suggest(), use = v => () => { A.target = v; go(); }; if (t < floorKg()) return once('f' + t, k => check(`That's below a healthy weight for your height. Let's aim for ${floorKg()} kg, and we can review it as you go.`, `Keep ${t} kg`, `Aim for ${floorKg()} kg`, k, use(floorKg()))); if (A.goal === 'Lose Fat' && A.target >= A.weight) return once('l' + t, k => check(`To lose fat the target should be under ${+A.weight.toFixed(1)} kg. How about ${g} kg?`, `Keep ${t} kg`, `Use ${g} kg`, k, use(g))); if (A.goal === 'Gain Muscle' && A.target <= A.weight) return once('g' + t, k => check(`To gain muscle the target should be over ${+A.weight.toFixed(1)} kg. How about ${g} kg?`, `Keep ${t} kg`, `Use ${g} kg`, k, use(g))); }
    if (n === 20 && /Gym|Cal/.test(A.train)) { const b = best(), x = A.days.length - b; A.every = false; if (x > 0) return check(`At your level, ${b} lifting days a week gets the best results. Your other ${x === 1 ? '1 day becomes an optional Zone-2 &amp; mobility day' : `${x} days become optional Zone-2 &amp; mobility days`}.`, 'Train every day I picked', 'Sounds good', () => { A.every = true; go(); }, go); }
    if (n === 21 && /Gym|Cal/.test(A.train)) { const m = parseInt(A.session), nd = need(), op = [30, 45, 60, 75, 90].find(q => q >= nd); if (m < nd) return check(`Your program needs about ${nd} min. Want ${op} min? Or keep ${m}: the core still runs, and busy days get a 15-min version.`, `Keep ${m} min`, `Make it ${op} min`, go, () => { A.session = op + ' min'; go(); }); }
    return false;
  };
  function adult() {
    const sh = el(`<div class="stop18" role="alertdialog" aria-modal="true"><div class="orb18"></div><h2>FLOWW is for adults for now</h2><p>We'd love to have you at 18. Nothing you entered has been saved.</p><button class="no">${icon('calendar')}I entered the wrong date</button><button class="go">Close</button></div>`); phone.append(sh); $('.no', sh).addEventListener('click', () => close(sh)); $('.go', sh).addEventListener('click', () => NATIVE.tell('underage'));
  }
  /* ---------- 038: the plan that comes out ---------- */
  function plan() {
    const A = K.A, p = path(), L = level(), picked = A.days.length, b = best(), lift = /Gym|Cal/.test(A.train), days = lift && !A.every ? Math.min(picked, b) : picked, extra = lift && !A.every ? Math.max(0, picked - b) : 0, d = K.daily(), i = (k, l) => ORDER[k].indexOf(l);
    const vol = { '0 days': 60, '1-4 days': 80 }[A.recent] || 100, LV = ['Ultra Beginner', 'Beginner', 'Beginner → Intermediate', 'Intermediate', 'Advanced'], name = p === 'own' ? 'Your own program' : p === 'Yoga' ? 'Yoga' : p === 'Gym' ? `Gym · ${LV[L]}` : CALPLAN[L][0], split = p === 'own' ? 'Your own program' : p === 'Yoga' ? `${A.yStyle} Flow` : p === 'Gym' ? (days < 4 ? 'Full Body' : days < 6 ? 'Upper Lower' : 'Push Pull Legs') : CALPLAN[L][2];
    /* TODO(product): the real FLOWW Score formula lives in the app. This one only makes the sample move with the answers. */
    const slp = ((A.wake[0] * 60 + A.wake[1] - A.bed[0] * 60 - A.bed[1] + 1440) % 1440) / 60, pil = { Train: [40, 62, 80, 92][Math.max(0, i('recent', A.recent))], Fuel: { 'On track': 90, 'Mostly okay': 68, 'All over the place': 42 }[A.eating] || 28, Recover: cl(Math.round(96 - Math.abs(8 - slp) * 14), 25, 96), Balance: cl(88 - Math.max(0, i('stress5', A.stress)) * 13 + Math.max(0, i('level5', A.energy)) * 3, 25, 96) }, score = Math.round(Object.values(pil).reduce((a, q) => a + q, 0) / 4), low = Object.entries(pil).sort((a, q) => a[1] - q[1])[0][0], found = score < 45;
    const bmr = 10 * A.weight + 6.25 * A.height - 5 * (new Date().getFullYear() - A.born[0]) + (A.sex === 'Female' ? -161 : A.sex === 'Male' ? 5 : -78), pc = A.pace || PACE[A.goal]?.d || 0, skip = /skip/i.test(A.eating), kcal = Math.round(Math.max(bmr, d.kcal + (skip ? 0 : A.goal === 'Lose Fat' ? -pc * 1100 : A.goal === 'Gain Muscle' ? pc * 1100 : A.goal === 'Recomposition' ? -pc * 440 : 0)) / 10) * 10, pg = /Lose|Recomp/.test(A.goal) ? 2 : 1.6, bed = `${String((A.wake[0] + 16) % 24).padStart(2, '0')}:${String(A.wake[1]).padStart(2, '0')}`;
    const tg = [['Calories', kcal, 50, 'kcal', 'Your maintenance, adjusted for your goal. Never below your floor.', Math.round(bmr / 10) * 10, 6000], ['Protein', Math.round(A.weight * pg), 5, 'g', `${pg.toFixed(1)} g for each kg, spread over 3–5 meals.`, 40, 350], ['Water', +cl(A.weight * .035, 2, 4).toFixed(1), .1, 'L', '35 ml for each kg, kept between 2 and 4 L.', 1.5, 5], ['Sleep', 8, .5, 'h', `Bedtime around ${bed} for your wake-up time.`, 6, 10], ['Steps', { Sedentary: 6000, 'Lightly Active': 7000, Active: 8500 }[A.active] || 10000, 500, 'steps', 'Set from how active your days are.', 2000, 20000]];
    const hc = A.hc, stop = hc[1] || hc[2] || hc[5] || (hyp() && A.bp !== 'Yes'), soft = hc.some(Boolean) || A.injuries.some(q => (A.pain[q] ?? 0) >= 7), note = stop ? 'Check with your doctor before hard training. Until then I keep you to walking and mobility.' : soft ? 'Check with your doctor before hard training. I keep every set at a safe effort until you are cleared.' : '';
    return { name, split, days, extra, vol, score, low, found, tg, note, own: p === 'own', say: found ? 'We start with a 2-week foundation block at 60%, sleep and water first.' : `${low} is your lowest pillar, so week 1 runs at ${vol}%.`, week1: found ? 'Foundation' : `${vol}% volume` };
  }
  return { flow, hop, part, dress, scene, guardNext, plan, road, path, level, sports, close, X };
}

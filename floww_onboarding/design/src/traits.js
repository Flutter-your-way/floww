/* PART 1 of 3: ANSWERS TO TRAITS
   Pure logic: no DOM, no clock, no randomness. Port 1:1 to Dart.
   traits(answers, reached) returns the one object that shapes the orb.
   `reached` is the furthest screen passed, so an answer only leaves its trace once
   it has been given. Editing an old answer simply recomputes the object. */

const DEFAULTS = {
  name: 'Alex', goal: 'Recomposition', why: 'I want to feel strong again',
  health: 'Not now', born: [1996, 4, 5], sex: 'Male', heightUnit: 'cm', height: 178, weight: 78,
  bed: [23, 0], wake: [7, 0], active: 'Active', recent: '5-12 days', sport: ['No'], more: {},
  train: 'Gym', second: 'None', history: '2-6 months', pushups: 40, plan: '1 month',
  days: ['Monday', 'Tuesday', 'Thursday', 'Friday'], session: '60 min', place: 'Full Gym',
  injuries: ['Knee'], pain: { Knee: 5 },
  diet: 'Flexible', allergies: ['None'], avoid: ['None'], eating: 'On track',
  hc: [false, false, false, false, false, false, false, false],
  energy: 'High', stress: 'Low', sleep: 'Good', miss: ['Busy', 'Travel'],
  push: 'Push Me', voice: 'Motivating'
};

const ORDER = {
  active: ['Sedentary', 'Lightly Active', 'Active', 'Very Active'],
  recent: ['0 days', '1-4 days', '5-12 days', '13+ days'],
  sport: ['No', 'Football', 'Padel', 'Tennis', 'Badminton', 'Basketball'],
  history: ['Not yet', 'Under 2 months', '2-6 months', '6-18 months', '18-36 months', '3+ years'],
  session: ['30 min', '45 min', '60 min', '75 min', '90 min', '105+ min'],
  diet: ['Vegetarian', 'Vegan', 'Eggetarian', 'Non-Vegetarian', 'Flexible'],
  level5: ['Very Low', 'Low', 'Average', 'High', 'Very High'],
  stress5: ['Very Low', 'Low', 'Moderate', 'High', 'Very High'],
  sleep: ['Poor', 'Fair', 'Good', 'Excellent'],
  push: ['Gentle', 'Balanced', 'Push Me'],
  day: ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'],
  injury: ['Knee', 'Back', 'Shoulder', 'Elbow', 'Wrist', 'Neck', 'Other']
};

/* where the shield of light rests, as a direction on the orb (y is down) */
const SHIELD_AT = { Knee: [-.45, .89], Back: [.95, .3], Shoulder: [-.8, -.6], Elbow: [-.98, .2], Wrist: [.75, .66], Neck: [.15, -.99], Other: [.8, -.6] };

function hash01(s) { let h = 2166136261; for (const c of String(s)) { h ^= c.charCodeAt(0); h = Math.imul(h, 16777619); } return ((h >>> 0) % 10007) / 10007; }

function traits(a, reached = 38) {
  const has = n => reached >= n;
  const pos = (list, v) => { const i = ORDER[list].indexOf(v); return i < 0 ? 0 : i / (ORDER[list].length - 1); };
  const T = {
    seedX: 0, seedY: 0, size: 0, light: 0, warmth: 0,   // who you are
    density: 1, energy: 1, tempo: 1, order: .1, gloss: .3, chop: 0,
    grain: 1, stretch: 1,                              // inner texture
    hollow: .36, breath: 4, breathDepth: 1, sway: 0, sunrise: 0,
    strands: .8, strandLen: .6, curl: .3, core: 0,     // filaments
    recomp: 0, gym: 0, cali: 0, yoga: 0, own: 0,       // currents
    second: 0, rings1: 0, rings3: 0, dust: 44, dustSpeed: 1, wobble: 0,
    days: [0, 0, 0, 0, 0, 0, 0], outside: 0, far: 0,   // what orbits it
    shield: 0, shieldX: 0, shieldY: 1, pulse: 0, voice: ''
  };
  if (has(2)) { T.seedX = hash01(a.name.trim().toLowerCase()) * 9; T.strands += .2; }
  if (has(3)) ({
    'Lose Fat':      () => { T.size -= .02; T.tempo *= 1.4; T.hollow -= .05; T.grain += .22; T.density += .1; },
    'Gain Muscle':   () => { T.size += .02; T.density += .45; T.tempo *= .8; T.hollow -= .08; T.light += .05; },
    'Recomposition': () => { T.recomp = 1; },
    'Lifestyle':     () => { T.density -= .28; T.tempo *= .62; T.grain -= .22; T.gloss += .2; },
    'Maintain':      () => { T.order += .5; T.tempo *= .8; T.breathDepth *= .7; }
  })[a.goal]?.();
  if (has(4)) { const n = Math.min(1, a.why.trim().length / 60); T.core = n ? .35 + .65 * n : 0; T.warmth += n ? .06 : 0; }
  if (has(5)) { if (a.health === 'Allow') T.hollow += .025; else T.warmth += .03; }
  if (has(6)) T.seedY = ((a.born[0] * 372 + a.born[1] * 31 + a.born[2]) % 97) / 97 * 9;
  /* 007 leaves no visible trace on purpose: all four answers are equal. */
  if (has(8)) T.strandLen += (a.height - 175) / 75 * .22;
  if (has(9)) T.sway = .5 + (a.weight - 30) / 210;      // tempo of a sway, never a shape or a mood
  if (has(10)) { const h = (a.bed[0] + a.bed[1] / 60 + 12) % 24; T.breath += (12 - Math.min(16, Math.max(8, h))) * .06; }
  if (has(11)) T.sunrise = Math.max(.08, Math.min(.6, (12 - (a.wake[0] + a.wake[1] / 60)) / 14));
  if (has(12)) { const v = pos('active', a.active); T.dustSpeed = .55 + v * 1.5; T.dust = 40 + v * 26; }
  if (has(13)) { const v = pos('recent', a.recent); T.energy += v * .45; T.strands += v * 1.1; }
  if (has(14)) { const i = Math.max(...[].concat(a.sport).map(q => ORDER.sport.indexOf(q))); T.curl += [0, .5, -.7, .9, -.35, .7][i] || 0; if (i > 0) T.strands += .6; }
  const style = { 'Gym': 'gym', 'Calisthenics': 'cali', 'Yoga': 'yoga', 'My own program': 'own' };
  if (has(15)) T[style[a.train]] += 1;
  if (has(16) && style[a.second]) T.second = 1;
  if (has(16) && style[a.second]) T[style[a.second]] = Math.max(T[style[a.second]], .5);
  if (has(17)) { const v = pos('history', a.history); T.order += v * .75; T.grain += (.5 - v) * .16; }
  if (has(18)) { const v = Math.min(1, a.pushups / 80); T.light += v * .09; T.warmth += v * .16; T.density += v * .16; }
  if (has(19)) { if (a.plan === '1 month') T.rings1 = 1; else T.rings3 = 1; }
  if (has(20)) T.days = ORDER.day.map(d => a.days.includes(d) ? 1 : 0);
  if (has(21)) T.breath += (pos('session', a.session) - .4) * 2.2;
  if (has(22)) { const i = { 'Full Gym': 0, 'Basic Gym': 1, 'Home Gym': 2 }[a.place]; T.density += [.22, .05, -.08][i]; T.hollow += [.0, .015, -.06][i]; T.size += [.012, 0, -.02][i]; }
  if (has(23)) {
    const hurt = a.injuries.filter(x => SHIELD_AT[x]);
    if (hurt.length) {
      let x = 0, y = 0; hurt.forEach(h => { x += SHIELD_AT[h][0]; y += SHIELD_AT[h][1]; });
      const l = Math.hypot(x, y) || 1; T.shield = .55; T.shieldX = x / l; T.shieldY = y / l;
      if (has(24)) { const p = Math.max(...hurt.map(h => a.pain[h] ?? 5)) / 10; T.tempo *= 1 - p * .22; T.breath += p * .6; }
    }
  }
  if (has(25)) { const i = Math.max(0, ORDER.diet.indexOf(a.diet)); T.stretch = [1.35, .72, 1.18, .85, 1][i]; T.grain += [.05, .08, -.05, -.08, 0][i]; }
  if (has(26)) T.outside = a.allergies.filter(x => x !== 'None').length;
  if (has(27)) T.far = a.avoid.filter(x => x !== 'None').length;
  if (has(28) && a.eating !== 'On track') T.warmth += .03;  // steady and warm, nothing else
  /* 029 and 030 leave no trace: health answers are never put on show. */
  if (has(31)) { const v = pos('level5', a.energy); T.light += (v - .5) * .2; T.tempo *= .8 + v * .45; T.warmth += (1 - v) * .06; }
  if (has(32)) T.chop = Math.max(0, pos('stress5', a.stress) - .2) * .5;
  if (has(33)) { const v = pos('sleep', a.sleep); T.gloss += (v - .4) * .9; T.breathDepth *= .85 + v * .3; }
  if (has(34)) { T.wobble = a.miss.length / 5; T.strands += a.miss.length * .35; }
  if (has(35)) { const v = pos('push', a.push); T.pulse = v; T.density += (v - .4) * .22; T.energy += (v - .3) * .35; }
  if (has(36)) T.voice = a.voice;
  T.strands = Math.min(6, T.strands);
  return T;
}
if (typeof module !== 'undefined') module.exports = { traits, DEFAULTS, ORDER };

/* LOCKED COPY. Character for character from the shipping product. */
const CHAPTERS = ['Meet WAVE', 'Your body', 'Your days', 'Your training', 'Fuel & health', 'How you tick'];
const o = (label, sub, react, arg) => ({ label, sub, react, arg });
/* en dash is used in number ranges, exactly as the shipped screens set it; value is the plain key */
const lv = (list, react) => list.map((l, i) => o(l, '', react, i / (list.length - 1)));

const SCREENS = {
  1: { kind: 'intro' },
  2: { ch: 0, t: 'What should I call you?', s: 'About 4 minutes, then your plan is ready.', kind: 'text', key: 'name', label: 'Your name' },
  3: { ch: 0, t: 'What is your main goal?', s: 'This shapes your whole plan.', kind: 'goal', key: 'goal', opts: [
    o('Lose Fat', 'Reduce body fat while keeping muscle'), o('Gain Muscle', 'Build strength and size step by step'), o('Recomposition', 'Lose fat and gain muscle'), o('Lifestyle', 'Improve how you live and feel'), o('Maintain', 'Keep your current weight')] },
  4: { ch: 0, t: 'What made you start today?', s: 'Optional. I will remind you of it on the hard days.', kind: 'text', key: 'why', mic: true, label: 'What made you start today' },

  5: { ch: 1, t: 'Can I read Apple Health?', s: 'I fill in what I can, like weight, sleep and steps, so you just confirm. With 2 weeks of history I know your recovery from day 1.', kind: 'ask', key: 'health', opts: [o('Allow'), o('Not now')] },
  6: { ch: 1, t: 'When were you born?', s: 'Age sets your calories and heart-rate zones.', kind: 'date', key: 'born', label: 'Birthday', icon: 'calendar', small: 'calendar' },
  7: { ch: 1, t: 'Biological sex', s: 'Used for calories and strength standards only.', kind: 'list', key: 'sex', opts: [o('Male', '', 'nod'), o('Female', '', 'nod'), o('Prefer not to say', '', 'nod')] },
  8: { ch: 1, t: 'How tall are you?', s: 'Switch between cm and ft here.', kind: 'slider', key: 'height', min: 100, max: 250, unit: 'cm', units: ['cm', 'ft / in'], label: 'Height' },
  9: { ch: 1, t: 'Current weight', s: 'Where we start from.', kind: 'slider', key: 'weight', min: 30, max: 240, unit: 'kg', label: 'Current weight' },

  10: { ch: 2, t: 'When do you usually fall asleep?', kind: 'time', key: 'bed', label: 'Bedtime', icon: 'moon', small: 'timer' },
  11: { ch: 2, t: 'When do you usually wake up?', kind: 'time', key: 'wake', label: 'Wake Up Time', icon: 'sun', small: 'timer' },
  12: { ch: 2, t: 'How active is a normal day?', s: 'Outside of workouts.', kind: 'list', key: 'active', opts: [
    o('Sedentary', 'Mostly sitting, under 5k steps', 'active', 0), o('Lightly Active', 'Some walking, 5–7.5k steps', 'active', .33), o('Active', 'On your feet a lot, 7.5–10k steps', 'active', .66), o('Very Active', 'Physical job or 10k+ steps', 'active', 1)] },
  13: { ch: 2, t: 'Days trained in the last 4 weeks?', s: 'Any workout counts. This sets how hard week 1 is.', kind: 'list', key: 'recent', opts: lv(['0 days', '1–4 days', '5–12 days', '13+ days'], 'recent') },
  14: { ch: 2, t: 'Play any sport regularly?', s: 'Match days become conditioning days in your plan.', kind: 'list', key: 'sport', set: true, none: 'No', add: 'Which sport?', opts: ['No', 'Football', 'Padel', 'Tennis', 'Badminton', 'Basketball'].map(l => o(l)) },
  /* TODO(product): 014 scrolls on in the shipped app. Add the remaining sports here; until then people type theirs. */

  15: { ch: 3, t: 'How do you want to train?', s: 'Your main training. You can add a second one next.', kind: 'list', key: 'train', opts: [o('Gym', 'Weights and machines'), o('Calisthenics', 'Bodyweight strength and skills'), o('Yoga', 'Flexibility, balance and calm'), o('My own program', 'I have a coach or my own plan. Just log it')] },
  16: { ch: 3, t: 'Add a second type?', s: 'Optional. One 20–30 min technique session a week.', kind: 'list', key: 'second', opts: [o('None', '', 'nod'), o('Calisthenics', 'Bodyweight strength and skills', 'happy'), o('Yoga', 'Flexibility, balance and calm', 'Yoga')] },
  17: { ch: 3, t: 'How long have you trained consistently?', s: 'Two or more days a week, without long breaks.', kind: 'list', key: 'history', opts: lv(['Not yet', 'Under 2 months', '2–6 months', '6–18 months', '18–36 months', '3+ years'], 'history') },
  18: { ch: 3, t: 'Max strict push-ups?', s: 'Chest to the floor, no sagging. One set.', kind: 'slider', key: 'pushups', min: 0, max: 80, unit: 'reps', label: 'Max strict push-ups' },
  19: { ch: 3, t: 'Plan length', s: 'How long should your gym plan run?', kind: 'list', key: 'plan', opts: [o('1 month', 'A focused 30-day block to build the habit', 'turn', 1), o('3 months', 'A 90-day plan with build and peak weeks', 'turn', 3)] },
  20: { ch: 3, t: 'Which days can you train?', s: 'Pick every day that could work.', kind: 'list', key: 'days', multi: true, opts: ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'].map(l => o(l, '', 'tick')) },
  21: { ch: 3, t: 'How long per session?', s: 'Warm-up included.', kind: 'list', key: 'session', opts: lv(['30 min', '45 min', '60 min', '75 min', '90 min', '105+ min'], 'session') },
  22: { ch: 3, t: 'Where do you train?', s: 'I swap exercises to match what you have.', kind: 'list', key: 'place', opts: [o('Full Gym', 'Barbells, racks, cables and machines'), o('Basic Gym', 'Dumbbells, a bench, a few machines'), o('Home Gym', 'Dumbbells or bands at home')] },
  23: { ch: 3, t: 'Any injuries or pain?', s: 'I protect that area and train the rest.', kind: 'chips', key: 'injuries', cols: [4, 4], opts: ['Knee', 'Back', 'Shoulder', 'Elbow', 'Wrist', 'Neck', 'Other', 'None'].map(l => o(l, '', 'protect')) },
  24: { ch: 3, t: 'Bothering you now?', s: '0 is nothing, 10 is the worst pain you can imagine.', kind: 'pain', key: 'pain' },

  25: { ch: 4, t: 'How do you eat?', s: 'Meal ideas follow this.', kind: 'list', key: 'diet', opts: [o('Vegetarian', 'No meat or fish', 'chew'), o('Vegan', 'No animal products', 'chew'), o('Eggetarian', 'Vegetarian, plus eggs', 'chew'), o('Non-Vegetarian', 'Meat, fish and eggs', 'chew'), o('Flexible', 'A bit of everything', 'chew')] },
  26: { ch: 4, t: 'Any food allergies?', s: 'I never suggest these. Not once.', kind: 'chips', key: 'allergies', add: 'Which food?', cols: [4, 4], how: 'reject', opts: ['None', 'Nuts', 'Dairy', 'Gluten', 'Eggs', 'Seafood', 'Soy'].map(l => o(l)) },
  27: { ch: 4, t: 'Anything else you avoid?', s: 'Religious or personal choices. I lean away from these.', kind: 'chips', key: 'avoid', add: 'What else?', cols: [4, 3], how: 'curve', opts: ['None', 'Halal', 'Kosher', 'Jain', 'Lactose Free', 'Gluten Free'].map(l => o(l)) },
  28: { ch: 4, t: 'How is your eating right now?', s: 'Honest is best. This sets where Fuel starts.', kind: 'list', key: 'eating', opts: [o('On track', 'Regular, balanced meals', 'eating'), o('Mostly okay', 'A few gaps here and there', 'eating'), o('All over the place', 'No real pattern yet', 'eating'), o('I often skip meals or eat very little', 'WAVE keeps you at maintenance for 2 weeks first', 'eating')] },
  29: { ch: 4, t: 'Quick health check', s: 'I use your health answers, and any sleep and wearable data you connect, only to keep your plan safe. Details are in the Privacy Policy in Settings.', kind: 'yesno', from: 0, qs: ['Has a doctor ever said you have a heart condition or high blood pressure?', 'Do you get chest pain at rest, in daily life or when active?', 'Have you had dizziness, lost your balance or fainted in the last 12 months?', 'Do you have another long-term condition, or take medicine for one?'] },
  30: { ch: 4, t: 'Four more', s: 'Then WAVE knows how hard it can safely push you.', kind: 'yesno', from: 4, qs: ['Do you have a bone, joint or muscle problem that activity makes worse?', 'Has a doctor said you should only exercise under supervision?', 'Have you had surgery in the last 6 months?', 'Are you pregnant, or did you give birth in the last 6 months?'] },

  31: { ch: 5, t: 'How is your energy most mornings?', kind: 'list', key: 'energy', opts: lv(['Very Low', 'Low', 'Average', 'High', 'Very High'], 'energy') },
  32: { ch: 5, t: 'Stress on most days?', kind: 'list', key: 'stress', opts: lv(['Very Low', 'Low', 'Moderate', 'High', 'Very High'], 'stress') },
  33: { ch: 5, t: 'How well do you sleep?', kind: 'list', key: 'sleep', opts: [o('Poor', 'Wake up a lot', 'sleep', 0), o('Fair', 'Restless', 'sleep', .33), o('Good', 'Mostly solid', 'sleep', .66), o('Excellent', 'Wake up rested', 'sleep', 1)] },
  34: { ch: 5, t: 'What makes you miss workouts?', s: 'I build a backup plan for each one.', kind: 'list', key: 'miss', multi: true, more: true, opts: [o('Busy', 'You get a 15-min version on those days', 'detour'), o('Work', 'You get a 15-min version on those days', 'detour'), o('Family', 'Missed days roll forward, nothing is lost', 'detour'), o('Travel', 'No-equipment sessions on the road', 'detour'), o('Poor Sleep', 'Sleep habit first', 'detour')] },
  /* TODO(product): 034 may continue past the screenshot. Add further obstacles here; none are invented. */
  35: { ch: 5, t: 'How hard should I push you?', s: 'Safety rules always win, whatever you pick.', kind: 'list', key: 'push', opts: [o('Gentle', 'No extra top sets or PR attempts'), o('Balanced', 'Top sets in heavy weeks, as planned'), o('Push Me', 'One extra top set when it is safe')] },
  36: { ch: 5, t: 'How should I talk to you?', s: 'Pick the line that sounds like the coach you want.', kind: 'list', key: 'voice', opts: [o('Motivating', '"Green light today. Let\'s go get that PR."', 'voice', 'Motivating'), o('Data Driven', '"HRV +6% vs your norm. Full volume today."', 'voice', 'Data Driven'), o('Supportive', '"You slept well. Today is a good day to train."', 'voice', 'Supportive'), o('Minimal', '"FLOW. Push Day. 55 min."', 'voice', 'Minimal')] },
  37: { kind: 'think', lines: ['Reading your body answers', 'Setting your fuel targets', 'Matching your level', 'Planning your first week'] },
  38: { kind: 'done' },
  /* added after the locked 38: the paywall, in two beats */
  39: { kind: 'coach' },
  40: { kind: 'pay' }
};
/* The bar counts 8 parts in the last chapter: the six questions plus the two payoff screens. */
const CH_START = [2, 5, 10, 15, 25, 31], CH_PARTS = [3, 5, 5, 10, 6, 8];

/* Icons redrawn from the shipped set, 24-unit grid */
const grad = (id, a, b) => `<linearGradient id="${id}" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="${a}"/><stop offset="1" stop-color="${b}"/></linearGradient>`;
let gid = 0;
const ICON = {
  'Lose Fat': i => `${grad(i, '#ff9a80', '#f04e2c')}<path fill="url(#${i})" d="M12.2 1.6c.6 3.4 5.9 6.700 5.900 12.300a6.100 6.700 0 0 1-12.200 0c0-2.300.800-4 1.700-5.100.300 1.100.900 1.800 1.500 2.100C8.900 6.800 11.700 5 12.200 1.600z"/><path fill="#ffe9e2" opacity=".9" d="M12.100 13.600c.500 1.200 2.500 2.300 2.500 4.300a2.500 2.500 0 0 1-5 0c0-2 2-3.100 2.500-4.300z"/>`,
  'Gain Muscle': i => `${grad(i, '#8cc8ff', '#2f78e0')}<g transform="translate(12 12) scale(1.14) translate(-12 -12)"><g fill="url(#${i})"><rect x="6.600" y="10.900" width="10.800" height="2.200"/><rect x="4" y="6.300" width="5.200" height="11.400" rx="2"/><rect x="14.800" y="6.300" width="5.200" height="11.400" rx="2"/><rect x="1" y="9.400" width="2.300" height="5.200" rx="1.100"/><rect x="20.700" y="9.400" width="2.300" height="5.200" rx="1.100"/></g><g fill="#1b3f7a"><rect x="5.700" y="9" width="1.800" height="6" rx=".9"/><rect x="16.500" y="9" width="1.800" height="6" rx=".9"/></g></g>`,
  'Recomposition': i => `${grad(i, '#9df0e6', '#3fb5ae')}<g fill="none" stroke="url(#${i})" stroke-width="2.300" stroke-linecap="round" stroke-linejoin="round"><path d="M20.200 9.300A8.700 8.700 0 0 0 4.300 8.500"/><path d="M4 3.800v5h5"/><path d="M3.800 14.700a8.700 8.700 0 0 0 15.900.8"/><path d="M20 20.200v-5h-5"/></g>`,
  'Lifestyle': i => `${grad(i, '#c0a5ee', '#7d58bd')}<circle cx="12" cy="4.200" r="3.100" fill="url(#${i})"/><g fill="none" stroke="url(#${i})" stroke-width="2.300" stroke-linecap="round" stroke-linejoin="round"><path d="M12 8.800v5.200"/><path d="M12 10.200c-1.300 2.300-3 4.200-5 5.600M12 10.200c1.300 2.300 3 4.200 5 5.600"/><path d="M4 20.600c5-3.200 11-3.200 16 0"/></g>`,
  'Maintain': i => `${grad(i, '#8d9cf0', '#3a50c8')}<circle cx="12" cy="12" r="10.300" fill="url(#${i})"/><rect x="6.200" y="11" width="11.600" height="2.100" rx="1" fill="#1d2550"/><path d="M5 9.300c.8-1.900 2-3 3.600-3.800" stroke="#c5cdfa" stroke-width="1.400" fill="none" stroke-linecap="round" opacity=".8"/>`,
  calendar: i => `${grad(i, '#ffa95c', '#e8812c')}<rect x="2.500" y="4.600" width="19" height="17.200" rx="3.600" fill="url(#${i})"/><path d="M2.500 9.300V8.200a3.600 3.600 0 0 1 3.600-3.600h11.800a3.600 3.600 0 0 1 3.600 3.600v1.100z" fill="#d8905c"/><rect x="2.500" y="9.100" width="19" height="1.200" fill="#6d3a12"/><g fill="#fff1e4"><rect x="6.500" y="1.900" width="2.200" height="5.600" rx="1.100"/><rect x="15.300" y="1.900" width="2.200" height="5.600" rx="1.100"/><rect x="15" y="15.800" width="3.500" height="3.300" rx="1"/></g><g fill="#6d3a12"><rect x="5.500" y="12.400" width="2.700" height="2.300" rx=".9"/><rect x="10.600" y="12.400" width="2.700" height="2.300" rx=".9"/><rect x="15.400" y="12.400" width="2.700" height="2.300" rx=".9"/><rect x="5.500" y="16.400" width="2.700" height="2.300" rx=".9"/><rect x="10.600" y="16.400" width="2.700" height="2.300" rx=".9"/></g>`,
  timer: i => `${grad(i, '#f0cf55', '#c9a020')}<circle cx="12" cy="14" r="8.600" fill="url(#${i})"/><rect x="8.800" y="1.900" width="6.400" height="2.600" rx="1.200" fill="#d9bd55"/><rect x="11" y="9" width="2" height="6" rx="1" fill="#3b2f08"/>`,
  moon: i => `${grad(i, '#a9e2ff', '#69b4e4')}<path fill="url(#${i})" d="M10.700 2.600a8.700 8.700 0 1 0 10.700 11.200c.2-.6-.4-.9-.9-.6A7.600 7.600 0 0 1 10.900 3.500c.4-.5.300-1-.2-.9z"/><path fill="#e8f7ff" d="M18.200 1.700l.9 2.300 2.300.9-2.300.9-.9 2.300-.9-2.300-2.300-.9 2.300-.9z"/>`,
  sun: i => `${grad(i, '#ffe04f', '#efb51f')}<circle cx="12" cy="12" r="5.100" fill="url(#${i})"/><g stroke="#f7cf3a" stroke-width="2.200" stroke-linecap="round"><path d="M12 1.800v2M12 20.200v2M1.800 12h2M20.200 12h2M4.800 4.800l1.400 1.400M17.800 17.800l1.400 1.400M19.200 4.800l-1.400 1.400M6.200 17.800l-1.400 1.400"/></g>`,
  mic: i => `${grad(i, '#8ff0e4', '#38b3aa')}<rect x="8.300" y="2" width="7.400" height="12" rx="3.700" fill="url(#${i})"/><path d="M4.800 11.200a7.200 7.200 0 0 0 14.400 0M12 18.400v3" stroke="#3fb9b0" stroke-width="2.200" stroke-linecap="round" fill="none"/>`,
  bolt: i => `${grad(i, '#dcff70', '#a5dc24')}<path fill="url(#${i})" d="M13.400 1.400 3.500 13.200c-.5.700-.1 1.200.6 1.200h5.500L7.900 22c-.1.700.6 1 1.100.4l10.900-11.800c.6-.7.200-1.300-.6-1.300h-5.500L15 2c.1-.8-1-1.300-1.600-.6z"/><path d="M12.400 4.600 7.600 10.500" stroke="#fbffe6" stroke-width="1.300" stroke-linecap="round"/>`,
  target: i => `${grad(i, '#ff9476', '#e23d19')}<circle cx="12" cy="12" r="10.400" fill="url(#${i})"/><circle cx="12" cy="12" r="5" fill="none" stroke="#6e200e" stroke-width="2"/><circle cx="12" cy="12" r="1.500" fill="#6e200e"/>`,
  clipboard: i => `${grad(i, '#c0ecff', '#74bfe8')}<rect x="3.600" y="3.600" width="16.800" height="18.800" rx="4" fill="url(#${i})"/><rect x="8" y="1.400" width="8" height="4.200" rx="1.700" fill="#cdefff"/><g stroke="#24536b" stroke-width="2" stroke-linecap="round"><path d="M8 12h8M8 16.500h4.500"/></g>`,
  apple: i => `${grad(i, '#8fb0ff', '#4c6fd8')}<path fill="url(#${i})" d="M12 7.200c1.500-1.200 3.200-1.600 4.900-1 2.500.9 3.900 3.300 3.700 6.300-.3 4.500-3 9.700-6 9.700-1 0-1.600-.5-2.600-.5s-1.600.5-2.600.5c-3 0-5.700-5.200-6-9.700-.2-3 1.200-5.400 3.700-6.300 1.700-.6 3.400-.2 4.900 1z"/><path fill="#cfdcff" d="M12.200 6.200c0-3 1.700-4.800 5-5-.1 3.100-1.900 4.900-5 5z"/>`
};
const icon = (name, cls = '') => `<svg class="ic ${cls}" viewBox="0 0 24 24" aria-hidden="true">${ICON[name]('g' + (++gid))}</svg>`;

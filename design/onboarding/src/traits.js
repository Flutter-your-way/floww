/* PART 1 of 3: THE ANSWERS
   What every question starts with, and the order of the answers that have one. */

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

export const DIET_PLAN_VERSION = "ymove-v1";
export const DIET_PLAN_SOURCE = "ymove";
export const DIET_PLAN_LENGTH_DAYS = 30;
export const DIET_PLAN_MIN_CALORIES = 1000;
export const DIET_PLAN_MAX_CALORIES = 6000;
export const DIET_PLAN_DAILY_LIMIT = {premium: 20, free: 20};

export const RECIPE_POOL_PAGE_SIZE = 50;
export const RECIPE_POOL_PAGES = 4;
export const RECIPE_POOL_TTL_MS = 7 * 24 * 60 * 60 * 1000;
export const RECIPE_POOL_VERSION = "v1";
export const RECIPE_POOL_MIN_SIZE = 3;

export const PORTION_STEP = 0.25;
export const PORTION_MIN = 0.5;
export const PORTION_MAX = 2;

export const PLAN_SLOTS = ["breakfast", "lunch", "dinner", "snack"] as const;
export type PlanSlot = typeof PLAN_SLOTS[number];

export const SLOT_CALORIE_SHARE: Record<PlanSlot, number> = {
  breakfast: 0.25,
  lunch: 0.32,
  dinner: 0.3,
  snack: 0.13,
};

export const SLOT_SOURCES: Record<PlanSlot, readonly PlanSlot[]> = {
  breakfast: ["breakfast"],
  lunch: ["lunch", "dinner"],
  dinner: ["dinner", "lunch"],
  snack: ["snack"],
};

export const YMOVE_DIET_OF: Record<string, string> = {
  vegan: "vegan",
  vegetarian: "vegetarian",
  eggetarian: "vegetarian",
  jain: "vegetarian",
};

export const DAIRY_SAFE_PHRASES = [
  "peanut butter", "almond butter", "cashew butter", "nut butter",
  "seed butter", "sunflower butter", "cocoa butter", "apple butter",
  "butter bean", "coconut milk", "almond milk", "oat milk", "soy milk",
  "rice milk", "cashew milk", "plant milk", "plant-based milk",
  "coconut cream", "coconut yogurt", "soy yogurt", "cream of tartar",
  "vegan cheese", "vegan butter", "dairy-free", "lactose-free", "bean curd",
] as const;

export const GLUTEN_SAFE_PHRASES = [
  "almond flour", "rice flour", "coconut flour", "chickpea flour",
  "gram flour", "corn flour", "cornflour", "tapioca flour",
  "buckwheat flour", "potato flour", "millet flour", "sorghum flour",
  "rice noodle", "corn tortilla", "gluten-free",
] as const;

export const EGG_SAFE_PHRASES = ["egg-free", "eggless", "vegan mayo"] as const;

export const MEAT_WORDS = [
  "chicken", "beef", "pork", "lamb", "mutton", "goat", "veal", "turkey",
  "duck", "bacon", "ham", "pancetta", "prosciutto", "guanciale", "sausage",
  "chorizo", "salami", "pepperoni", "steak", "ribeye", "sirloin", "brisket",
  "meatball", "meat", "jerky", "venison", "rabbit", "liver", "gelatin",
  "lard", "bone broth", "oxtail", "keema", "kebab", "carnitas", "bresaola",
  "fillet", "pastrami", "bratwurst", "hot dog", "frankfurter", "mince",
  "bone marrow", "poultry", "quail", "goose", "pheasant", "bison", "elk",
  "boar", "tripe", "foie gras", "lardon", "speck", "nduja", "mortadella",
  "capicola", "biltong", "suet", "giblet", "collagen", "chicharron",
  "pollo", "carne", "jamon", "bulgogi", "galbi", "pho bo", "worm", "insect",
  "cricket", "grasshopper", "mopane",
] as const;

export const SEAFOOD_WORDS = [
  "fish", "salmon", "tuna", "cod", "tilapia", "trout", "sardine", "anchovy",
  "anchovies", "mackerel", "halibut", "haddock", "snapper", "sea bass",
  "catfish", "squid", "calamari", "octopus", "shrimp", "prawn", "crab",
  "lobster", "clam", "mussel", "oyster", "scallop", "fish sauce",
  "squid ink", "bonito", "dashi", "seafood", "caviar", "roe", "eel",
  "mahi", "mahi-mahi", "swordfish", "pollock", "herring", "hake",
  "flounder", "grouper", "perch", "barramundi", "branzino", "sea bream",
  "monkfish", "carp", "kingfish", "surimi", "shellfish", "camarones",
  "pescado", "langoustine", "crawfish", "crayfish", "whitefish", "sole fillet",
  "bacalao", "katsuobushi", "nam pla", "kimchi", "laksa", "curry paste",
  "shrimp paste", "belacan", "worcestershire",
] as const;

export const MEAT_PARTS = ["chicken", "beef", "pork", "bacon"] as const;

export const SEAFOOD_PARTS = ["fish", "shrimp", "prawn", "anchov"] as const;

export const EGG_WORDS = [
  "egg", "egg white", "egg yolk", "mayonnaise", "mayo", "aioli", "meringue",
  "wonton", "custard", "frittata", "omelette", "omelet", "quiche",
] as const;

export const DAIRY_WORDS = [
  "milk", "cheese", "butter", "yogurt", "yoghurt", "cream", "ghee",
  "paneer", "whey", "casein", "ricotta", "mozzarella", "parmesan",
  "parmigiano", "feta", "cheddar", "mascarpone", "burrata", "labne",
  "labneh", "kefir", "curd", "buttermilk", "skyr", "quark", "halloumi",
  "gouda", "brie", "khoa", "khoya", "kulfi", "pesto", "alfredo",
] as const;

export const HONEY_WORDS = ["honey"] as const;

export const NUT_WORDS = [
  "nut", "almond", "cashew", "walnut", "pecan", "pistachio", "hazelnut",
  "macadamia", "peanut", "pine nut", "brazil nut", "praline", "marzipan",
  "nutella", "frangipane",
] as const;

export const GLUTEN_WORDS = [
  "wheat", "flour", "pasta", "spaghetti", "macaroni", "penne", "rigatoni",
  "fettuccine", "linguine", "lasagna", "lasagne", "cannelloni", "orzo",
  "noodle", "bread", "breadcrumb", "panko", "bun", "tortilla", "pita",
  "naan", "chapati", "roti", "paratha", "couscous", "bulgur", "barley",
  "rye", "semolina", "farro", "seitan", "spelt", "cracker", "croissant",
  "bagel", "pastry", "pizza", "pie crust", "soy sauce", "beer", "malt",
  "gnocchi", "dumpling", "muesli", "granola", "wonton", "matzo", "biscuit",
  "cookie", "cake", "muffin", "pancake", "waffle", "crepe", "scone",
  "brioche", "focaccia", "ciabatta", "sourdough", "udon", "ramen", "soba",
  "pretzel", "wrap", "phyllo", "filo", "puff pastry", "flatbread",
  "cornbread", "breadstick", "crouton", "injera",
] as const;

export const SOY_WORDS = [
  "soy", "soya", "tofu", "tempeh", "edamame", "miso", "tamari", "natto",
] as const;

export const PORK_WORDS = [
  "pork", "bacon", "ham", "pancetta", "prosciutto", "guanciale", "chorizo",
  "salami", "pepperoni", "lard", "gelatin", "carnitas",
] as const;

export const ALCOHOL_WORDS = [
  "wine", "beer", "rum", "vodka", "brandy", "whiskey", "whisky", "sake",
  "mirin", "sherry", "liqueur", "bourbon", "tequila", "gin",
] as const;

export const SHELLFISH_WORDS = [
  "shrimp", "prawn", "crab", "lobster", "clam", "mussel", "oyster",
  "scallop", "squid", "calamari", "octopus",
] as const;

export const JAIN_WORDS = [
  "onion", "garlic", "potato", "carrot", "beet", "beetroot", "radish",
  "ginger", "turnip", "shallot", "leek", "scallion", "spring onion",
  "green onion", "sweet potato", "yam", "cassava", "mushroom", "chive",
  "harissa", "marinara", "falafel", "gochujang", "sriracha", "curry paste",
  "masala paste", "kimchi", "laksa", "salsa", "chipotle", "cocoyam",
] as const;

export const NOT_A_MEAL_WORDS = [
  "rub", "dressing", "sauce", "frosting", "icing", "crust", "mayonnaise",
  "aioli", "seasoning", "spice blend", "spice mix", "marinade",
  "vinaigrette", "glaze", "syrup", "stock", "tahini", "paste", "pesto",
  "jam", "jelly", "chutney", "relish", "salsa", "dip", "spread", "butter",
  "dough", "ketchup", "mustard", "gravy", "brine", "pickle", "base",
  "cheddar", "starter", "wrappers", "culture", "puree", "powder",
] as const;

enum CustomFoodField {
  name('Food name'),
  serving('Serving, e.g. 1 bowl (150g)'),
  calories('Calories'),
  weight('Weight (g)'),
  protein('Protein (g)'),
  carbs('Carbs (g)'),
  fat('Fat (g)'),
  fiber('Fiber (g)'),
  sugar('Sugar (g)'),
  sodium('Sodium (mg)'),
  water('Water (ml)');

  const CustomFoodField(this.hint);

  final String hint;
}

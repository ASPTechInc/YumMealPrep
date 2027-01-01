// SPDX-FileCopyrightText: 2026-2027 ASPTechnologies Incorporation
// SPDX-License-Identifier: MIT

import 'package:yummealprep/app_services.dart';
import 'package:yummealprep/models/meal.dart';
import 'package:yummealprep/models/meal_type.dart';
import 'package:yummealprep/models/recipe.dart';

/// Everyday dishes for the screenshots. Most catalogue photos are not
/// bundled (they come in a backup), so these use only the pictures that
/// always ship with the application: the category photos and the sample data's.
Future<void> addDemoData(AppServices services) async {
  Meal meal(
    String id,
    String name,
    MealType type,
    String image,
    String drink, [
    List<String> sides = const [],
  ]) => Meal(
    id: id,
    name: name,
    type: type,
    drink: drink,
    sideDishes: sides,
    image: 'assets/images/$image.webp',
    description: _descriptions[name] ?? '',
  );
  final meals = [
    meal(
      'demo-eggs-on-toast',
      'Eggs on Toast',
      MealType.breakfast,
      'categories/breakfast',
      'Chocolate Tea',
    ),
    meal(
      'demo-shrimp',
      'Fried Shrimp, Rice & Beans',
      MealType.lunch,
      'categories/lunch',
      'Sorrel',
      ['Tossed Salad'],
    ),
    meal(
      'demo-roast-chicken',
      'Roast Chicken Dinner',
      MealType.dinner,
      'categories/dinner',
      'Water',
      ['Roast Potatoes', 'Coleslaw'],
    ),
    meal(
      'demo-lasagne',
      'Beef Lasagne',
      MealType.dinner,
      'recipes/lasagne',
      'Juice',
      ['Garlic Bread'],
    ),
    meal(
      'demo-platter',
      'Fried Chicken Platter',
      MealType.appetisers,
      'categories/appetisers',
      'Mauby',
    ),
    meal(
      'demo-chocolate-cake',
      'Chocolate Cake',
      MealType.dessert,
      'categories/dessert',
      'Milk',
    ),
    meal(
      'demo-smoothies',
      'Berry & Green Smoothies',
      MealType.smoothies,
      'categories/smoothies',
      '',
    ),
  ];
  for (final item in meals) {
    await services.meals.save(item);
  }
  await services.meals.setFavourite('demo-shrimp', favourite: true);

  await services.recipes.save(
    const Recipe(
      id: 'demo-chocolate-cake',
      name: 'Chocolate Cake',
      type: MealType.dessert,
      description:
          'Layers of moist chocolate sponge and cream, finished with '
          'cocoa and a drizzle of chocolate sauce.',
      ingredients: [
        'Flour',
        'Cocoa powder',
        'Sugar',
        'Eggs',
        'Butter',
        'Double cream',
      ],
      instructions: [
        'Bake the sponge and leave it to cool.',
        'Slice it into layers and fill with whipped cream.',
        'Dust with cocoa and drizzle with chocolate sauce.',
      ],
      preparationMinutes: 30,
      cookingMinutes: 35,
      servings: 8,
      image: 'assets/images/categories/dessert.webp',
    ),
  );

  final today = DateTime.now();
  DateTime day(int offset) =>
      DateTime(today.year, today.month, today.day + offset);
  // Fish & Chips and Pancake & Scrambled Eggs come from the sample data.
  for (final (offset, id, slot) in [
    (0, 'demo-eggs-on-toast', MealType.breakfast),
    (0, 'demo-shrimp', MealType.lunch),
    (0, 'demo-roast-chicken', MealType.dinner),
    (1, 'i9T9zZ2nxAN7gfz2iSLE', MealType.breakfast),
    (1, 'EydGfAfwAR7vHM3yXmJ4', MealType.lunch),
    (1, 'demo-lasagne', MealType.dinner),
    (2, 'demo-platter', MealType.appetisers),
    (2, 'demo-chocolate-cake', MealType.dessert),
  ]) {
    await services.mealPlan.add(mealId: id, date: day(offset), slot: slot);
  }
}

const _descriptions = {
  'Fried Shrimp, Rice & Beans':
      'Crispy fried shrimp on lettuce and tomato, with yellow rice and '
      'black beans on the side.',
  'Roast Chicken Dinner':
      'A whole roast chicken with all the trimmings, made for sharing '
      'round the table.',
  'Eggs on Toast': 'Fried eggs on buttered toast, ready in minutes.',
};

// SPDX-FileCopyrightText: 2026-2027 ASPTechnologies Incorporation
// SPDX-License-Identifier: MIT

// Opens every screen in turn with example meals, for
// scripts/take_screenshots.sh. It is not part of the application.

import 'package:material_ui/material_ui.dart';
import 'package:yummealprep/app.dart';
import 'package:yummealprep/app_services.dart';
import 'package:yummealprep/data/sample_data.dart';

import 'demo_data.dart';
import 'screenshot_helpers.dart';

/// What to do on the planner, by the name of the picture.
final _screens = <String, Future<void> Function()>{
  'planner-screen': () async {},
  'browse-screen': () => tapText('Browse'),
  'meal-screen': () async {
    await tapText('Browse');
    await tapText('Lunch');
    await tapText('Fried Shrimp, Rice & Beans');
  },
  'recipe-screen': () async {
    await tapText('Search');
    await tapText('Recipes');
    await tapText('Lasagne');
    await scrollDown(320);
  },
  'search-screen': () async {
    await tapText('Search');
    await enterText('chicken');
  },
  'plan-a-meal': () => tapText('Plan a meal'),
  'favourites-screen': () => tapText('Favourites'),
  'menu': () => tapTooltip('Open navigation menu'),
};

Future<void> main() => runScreenshots(() async {
  for (final theme in [ThemeMode.light, ThemeMode.dark]) {
    for (final MapEntry(key: name, value: prepare) in _screens.entries) {
      // Nothing is saved on the emulator
      final services = await AppServices.inMemory();
      await SampleData(services.database, services.settings).addIfNeeded();
      await addDemoData(services);
      await services.settings.setThemeMode(theme);
      await open(YumMealPrepApp(services: services));
      await prepare();
      // The photos take a moment to appear
      await wait();
      await takePicture('${theme.name}-theme/$name-${theme.name}');
    }
  }
});

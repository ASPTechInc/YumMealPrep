# YumMealPrep

A free and open-source (FOSS) meal planner and digital recipe book. Plan what you will eat each
day, keep your meals and recipes in one place and share them as PDFs. Everything stays on your
device and works offline: no accounts, adverts or tracking.

![developer](https://img.shields.io/badge/Developed%20By%20%3A-Sherida%20Providence-blue)
![licence](https://img.shields.io/badge/licence-MIT-green)
[!["Buy Me A Coffee"](https://www.buymeacoffee.com/assets/img/custom_images/orange_img.png)](https://buymeacoffee.com/asptechinc)

## Features

- **Meal Planner**: a calendar (month, two-week or week view) of planned meals. Plan as many meals
  a day as you like, in breakfast, lunch, dinner, appetiser, dessert and smoothie slots and
  swipe one away to remove it, with undo.
- **Browse**: meals and recipes by category, with a count for each.
- **Search**: find meals and recipes by name, description, ingredient, drink or side dish. Accents
  and "&" versus "and" don't matter.
- **Favourites**: the meals and recipes you love, one tap away.
- **Meals** with a drink, side dishes and photos of their nutrition labels.
- **Recipes** with ingredients to tick off while cooking, numbered steps and times and servings.
- **Add yours** with the Add meal and Add recipe buttons. Only a name is required; leaving a
  form with unsaved changes asks first.
- **Pictures are optional.** Items without one show a "no picture" placeholder. Pictures you add
  are resized, saved without their metadata (such as where they were taken) and stored once even
  if several items use them.
- **Share or print** any meal or recipe as a PDF, made on the device.
- **Import and export** everything, pictures included, as a single
  [documented, editable `.backup` file](docs/backup-format.md) (plain JSON), for example to move
  to a new phone. You can also [write one by hand](#writing-a-backup-by-hand).
- A few sample meals and recipes to show how it works, light, dark and system themes and credits
  for every photo.

## Privacy

Your data is stored in a local database on your device and is never sent anywhere. The Android application
does not even request the internet permission. See the [privacy policy](PRIVACY_POLICY.md).

## Screenshots

### Light theme

| Planner | Browse | Meal | Recipe |
| :---: | :---: | :---: | :---: |
| <img alt="Planner, light theme" src="assets/screenshots/light-theme/planner-screen-light.jpg" width="200"> | <img alt="Browse, light theme" src="assets/screenshots/light-theme/browse-screen-light.jpg" width="200"> | <img alt="Meal, light theme" src="assets/screenshots/light-theme/meal-screen-light.jpg" width="200"> | <img alt="Recipe, light theme" src="assets/screenshots/light-theme/recipe-screen-light.jpg" width="200"> |

| Search | Plan a meal | Favourites | Menu |
| :---: | :---: | :---: | :---: |
| <img alt="Search, light theme" src="assets/screenshots/light-theme/search-screen-light.jpg" width="200"> | <img alt="Plan a meal, light theme" src="assets/screenshots/light-theme/plan-a-meal-light.jpg" width="200"> | <img alt="Favourites, light theme" src="assets/screenshots/light-theme/favourites-screen-light.jpg" width="200"> | <img alt="Menu, light theme" src="assets/screenshots/light-theme/menu-light.jpg" width="200"> |

### Dark theme

| Planner | Browse | Meal | Recipe |
| :---: | :---: | :---: | :---: |
| <img alt="Planner, dark theme" src="assets/screenshots/dark-theme/planner-screen-dark.jpg" width="200"> | <img alt="Browse, dark theme" src="assets/screenshots/dark-theme/browse-screen-dark.jpg" width="200"> | <img alt="Meal, dark theme" src="assets/screenshots/dark-theme/meal-screen-dark.jpg" width="200"> | <img alt="Recipe, dark theme" src="assets/screenshots/dark-theme/recipe-screen-dark.jpg" width="200"> |

| Search | Plan a meal | Favourites | Menu |
| :---: | :---: | :---: | :---: |
| <img alt="Search, dark theme" src="assets/screenshots/dark-theme/search-screen-dark.jpg" width="200"> | <img alt="Plan a meal, dark theme" src="assets/screenshots/dark-theme/plan-a-meal-dark.jpg" width="200"> | <img alt="Favourites, dark theme" src="assets/screenshots/dark-theme/favourites-screen-dark.jpg" width="200"> | <img alt="Menu, dark theme" src="assets/screenshots/dark-theme/menu-dark.jpg" width="200"> |

### Retake the screenshots

After changing the interface, run this to replace the screenshots here and in the store listing:

```bash
./scripts/take_screenshots.sh
```

It installs a version of the application with example data on an Android emulator and removes it afterwards.
It needs the Android SDK, Python 3 and Pillow (`python3 -m pip install Pillow`). If a screen is added or
renamed, update the list in [`tool/screenshots_app.dart`](tool/screenshots_app.dart). The pictures for the
store are chosen in [`scripts/screenshots.conf`](scripts/screenshots.conf).

## Getting started

You need the [Flutter SDK](https://docs.flutter.dev/get-started/install) (stable channel). No
accounts, API keys or `.env` file are required.

```bash
git clone https://github.com/ASPTechInc/YumMealPrep.git
cd YumMealPrep
flutter pub get
flutter run            # on a connected phone or emulator
flutter run -d linux   # or as a desktop application
flutter test           # unit and widget tests
```

YumMealPrep runs on Android, iOS, Linux, macOS, Windows and the web.

End-to-end tests run the real application on a phone or emulator:

```bash
flutter test integration_test/app_test.dart -d <device>
```

The store screenshots are taken by an integration test, on a phone emulator:

```bash
flutter drive --driver=test_driver/integration_test.dart \
    --target=integration_test/screenshots_test.dart -d <device>
```

## Writing a backup by hand

A `.backup` file is plain JSON in the [documented format](docs/backup-format.md). The application works
offline and never downloads pictures, so to give items pictures, list a file path (or a web
address) as the `image` and let `scripts/pack-backup.py` embed them:

```json
{"meals": [{"id": "curry-goat", "name": "Curry Goat", "type": "dinner", "image": "photos/curry-goat.jpg"}]}
```

```bash
scripts/pack-backup.py my-meals.json   # writes yummealprep-backup-<date>-<time>.backup
```

Then use **Import data** in the application. A picture that cannot be read shows the "no picture"
placeholder.

## Built with

- [Flutter](https://flutter.dev/) and Material 3
- [sembast](https://pub.dev/packages/sembast), a pure-Dart local database
- [table_calendar](https://pub.dev/packages/table_calendar) for the planner
- [pdf](https://pub.dev/packages/pdf) and [printing](https://pub.dev/packages/printing) for sharing
- [image](https://pub.dev/packages/image) to resize added pictures and remove their metadata
- [Noto Sans](https://fonts.google.com/noto/specimen/Noto+Sans) (SIL Open Font License) in PDFs

## Contributing

Contributions are welcome. Please read [CONTRIBUTING.md](CONTRIBUTING.md) and the
[Code of Conduct](CODE_OF_CONDUCT.md). Ideas for future versions are in the
[roadmap](docs/roadmap.md) and security issues should be reported as described in
[SECURITY.md](SECURITY.md).

## Licence

YumMealPrep is released under the [MIT licence](LICENSE). Bundled fonts are under the SIL Open
Font License 1.1 and the food photos are from Wikimedia Commons under CC0, public domain, CC BY or
CC BY-SA licences, credited in [assets/images/CREDITS.md](assets/images/CREDITS.md). Licensing for
every file is recorded with [REUSE](https://reuse.software/) in [REUSE.toml](REUSE.toml).

## Developer

- [ASPTechnologies Incorporation](https://github.com/ASPTechInc)

See also [other FOSS projects](docs/FOSS_PROJECTS.md) by the developer and [notes](docs/DEVELOPER_NOTES.md) used during development.
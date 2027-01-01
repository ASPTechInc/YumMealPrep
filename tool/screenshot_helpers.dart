// SPDX-FileCopyrightText: 2026-2027 ASPTechnologies Incorporation
// SPDX-License-Identifier: MIT

// Uses the application like a person would, for tool/screenshots_app.dart.
// This file is the same in all our Flutter projects.

import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Runs [takePictures] and tells scripts/take_screenshots.sh how it went.
Future<void> runScreenshots(Future<void> Function() takePictures) async {
  WidgetsFlutterBinding.ensureInitialized();
  // Until Android's splash screen is gone
  runApp(const SizedBox.shrink());
  await wait(4000);
  try {
    await takePictures();
    _tell('done');
  } on Object catch (error) {
    _tell('failed: $error');
  }
}

/// Starts [application] again, as if it had just been opened.
Future<void> open(Widget application) async {
  // First removes the old one, as its screens would otherwise stay open
  runApp(const SizedBox.shrink());
  await wait(100);
  runApp(application);
  await wait();
}

/// Asks the script for a picture called [name], such as `light-theme/home`.
Future<void> takePicture(String name) async {
  await hideKeyboard();
  _tell(name);
  await wait(2500);
}

// The script reads these lines from Android's log.
// ignore: avoid_print
void _tell(String message) => print('SCREENSHOT $message');

Future<void> wait([int milliseconds = 1200]) =>
    Future<void>.delayed(Duration(milliseconds: milliseconds));

Future<void> hideKeyboard() async {
  await SystemChannels.textInput.invokeMethod<void>('TextInput.hide');
  await wait(300);
}

/// Every visible element that passes [test]. Those of the top screen are last.
List<Element> findAll(bool Function(Widget widget) test) {
  final found = <Element>[];
  void visit(Element element) {
    if (test(element.widget)) found.add(element);
    element.debugVisitOnstageChildren(visit);
  }

  WidgetsBinding.instance.rootElement!.debugVisitOnstageChildren(visit);
  return found;
}

bool Function(Widget) _hasText(String text) =>
    (widget) =>
        widget is Text &&
        (widget.data ?? widget.textSpan?.toPlainText()) == text;

/// Waits for [text] to appear, for screens that load something first.
Future<void> waitForText(String text) async {
  for (var i = 0; i < 40; i++) {
    if (findAll(_hasText(text)).isNotEmpty) return wait(300);
    await wait(250);
  }
  throw StateError('"$text" did not appear');
}

Future<void> tapText(String text) => tapWidget(_hasText(text), text);

Future<void> tapTooltip(String message) => tapWidget(
  (widget) => widget is Tooltip && widget.message == message,
  message,
);

Future<void> tapIcon(IconData icon) =>
    tapWidget((widget) => widget is Icon && widget.icon == icon, '$icon');

/// Taps the last widget that passes [test], scrolling down to it if needed.
/// [name] is for the error if there is none.
Future<void> tapWidget(bool Function(Widget) test, String name) async {
  // Long lists build only the part that can be seen
  for (var i = 0; i < 20 && findAll(test).isEmpty; i++) {
    await scrollDown(400);
  }
  final element = findAll(test).lastOrNull;
  if (element == null) throw StateError('"$name" is not on the screen');
  await Scrollable.ensureVisible(element, alignment: 0.5);
  await wait(200);
  final box = element.renderObject! as RenderBox;
  await tapAt(box.localToGlobal(box.size.center(Offset.zero)));
}

int _pointer = 1000;

Future<void> tapAt(Offset position) async {
  final pointer = ++_pointer;
  GestureBinding.instance.handlePointerEvent(
    PointerDownEvent(pointer: pointer, position: position),
  );
  await wait(80);
  GestureBinding.instance.handlePointerEvent(
    PointerUpEvent(pointer: pointer, position: position),
  );
  await wait();
}

/// Types [text] into the text field at [index], counted from the top.
Future<void> enterText(String text, {int index = 0}) async {
  final field = findAll((widget) => widget is EditableText)[index];
  ((field as StatefulElement).state as EditableTextState)
      .userUpdateTextEditingValue(
        TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: text.length),
        ),
        SelectionChangedCause.keyboard,
      );
  await wait(400);
}

/// Scrolls the top screen's list down by [pixels], or to its end.
Future<void> scrollDown([double pixels = double.infinity]) async {
  final positions = [
    for (final element in findAll((widget) => widget is Scrollable))
      ((element as StatefulElement).state as ScrollableState).position,
  ].where((position) => position.axis == Axis.vertical);
  if (positions.isEmpty) return;
  // The longest one: text fields can scroll as well
  final list = positions.reduce(
    (a, b) => b.maxScrollExtent >= a.maxScrollExtent ? b : a,
  );
  // Lists that build as they go find out their real length on the way
  for (var i = 0; i < 20; i++) {
    final target = pixels.isFinite
        ? (list.pixels + pixels).clamp(0.0, list.maxScrollExtent)
        : list.maxScrollExtent;
    if (list.pixels == target) break;
    list.jumpTo(target);
    await wait(100);
    if (pixels.isFinite) break;
  }
  await wait(pixels.isFinite ? 100 : 600);
}

/// Scrolls until [text] is at the top of the screen.
Future<void> scrollToText(String text) async {
  for (var i = 0; i < 20 && findAll(_hasText(text)).isEmpty; i++) {
    await scrollDown(400);
  }
  final element = findAll(_hasText(text)).lastOrNull;
  if (element == null) throw StateError('"$text" is not on the screen');
  await Scrollable.ensureVisible(element);
  await wait(600);
}

/// The application's first navigator, to open a screen by its route.
NavigatorState rootNavigator() =>
    (findAll((widget) => widget is Navigator).first as StatefulElement).state
        as NavigatorState;

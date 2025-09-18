// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:echo_whisper/main.dart';

void main() {
  test('ThemeColorNotifier can be created and updated', () {
    final notifier = ThemeColorNotifier(Colors.blue);
    expect(notifier.value, Colors.blue);

    notifier.value = Colors.red;
    expect(notifier.value, Colors.red);
  });
}

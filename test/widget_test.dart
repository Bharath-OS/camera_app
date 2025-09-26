// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:camera_app/main.dart';

void main() {
  testWidgets('Counter increments smoke test', (WidgetTester tester) async {
  // Build our app and trigger a frame. The real camera list isn't
  // populated in tests, so the app should show a loader while the
  // controller is null / uninitialized.
  await tester.pumpWidget(const CameraApp());
  await tester.pump();

  // Expect a loader (CircularProgressIndicator) as the camera isn't
  // initialized in the test environment.
  expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}

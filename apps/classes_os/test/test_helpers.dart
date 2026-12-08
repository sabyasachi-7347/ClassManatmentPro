import 'package:classes_os/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// A 412×915 phone; [navBar] is the system navigation bar's height.
void usePhone(WidgetTester tester, {double navBar = 0}) {
  tester.view.physicalSize = const Size(412, 915);
  tester.view.devicePixelRatio = 1;
  tester.view.padding = FakeViewPadding(top: 24, bottom: navBar);
  tester.view.viewPadding = FakeViewPadding(top: 24, bottom: navBar);
  addTearDown(tester.view.reset);
}

/// Starts the app in demo mode (no Firebase): it opens on the visitor page.
Future<void> startApp(WidgetTester tester) async {
  await tester.pumpWidget(const ClassesOsApp());
  await tester.pump(const Duration(seconds: 1));
}

/// Signs in through the profile popup as [roleName] (a `Role` enum name).
Future<void> signInAs(WidgetTester tester, String roleName) async {
  await tester.tap(find.byKey(const Key('profile-button')));
  await tester.pumpAndSettle();
  final tile = find.byKey(Key('role-$roleName'));
  await tester.ensureVisible(tile);
  await tester.tap(tile);
  await tester.pumpAndSettle();
  final cta = find.byKey(const Key('profile-submit'));
  await tester.ensureVisible(cta);
  await tester.tap(cta);
  // Some dashboards animate forever (the live-lecture pulse), so pump a fixed
  // time instead of settling: sheet close + the 420 ms skeleton.
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump(const Duration(milliseconds: 500));
}

Finder byTypeName(String name) =>
    find.byWidgetPredicate((w) => w.runtimeType.toString() == name);

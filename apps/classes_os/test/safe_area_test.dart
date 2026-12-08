import 'package:classes_os/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

/// A phone with 3-button navigation: the system bar covers the bottom 48 px.
/// The floating nav and the quick-action button must sit above it.
void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  Finder byTypeName(String name) =>
      find.byWidgetPredicate((w) => w.runtimeType.toString() == name);

  for (final navBar in [0.0, 48.0]) {
    testWidgets('bottom nav and FAB clear a ${navBar.toInt()} px navigation bar',
        (tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1;
      tester.view.padding = FakeViewPadding(top: 24, bottom: navBar);
      tester.view.viewPadding = FakeViewPadding(top: 24, bottom: navBar);
      addTearDown(tester.view.reset);

      // Demo mode: no Firebase, mock data, phone layout.
      await tester.pumpWidget(const ClassesOsApp());
      await tester.pump(const Duration(seconds: 1));

      final limit = 915 - navBar;
      final nav = byTypeName('_BottomNav');
      expect(nav, findsOneWidget);
      expect(tester.getRect(nav).bottom, lessThanOrEqualTo(limit - 12));

      final fab = byTypeName('_Fab');
      if (fab.evaluate().isNotEmpty) {
        expect(tester.getRect(fab).bottom, lessThanOrEqualTo(tester.getRect(nav).top));
      }
    });
  }
}

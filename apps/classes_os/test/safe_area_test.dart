import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'test_helpers.dart';

/// A phone with 3-button navigation: the system bar covers the bottom 48 px.
/// The floating nav and the quick-action button must sit above it.
void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  for (final navBar in [0.0, 48.0]) {
    testWidgets('bottom nav and FAB clear a ${navBar.toInt()} px navigation bar',
        (tester) async {
      usePhone(tester, navBar: navBar);
      await startApp(tester);
      await signInAs(tester, 'teacher'); // a role with a bottom nav and a FAB

      final limit = 915 - navBar;
      final nav = byTypeName('_BottomNav');
      expect(nav, findsOneWidget);
      expect(tester.getRect(nav).bottom, lessThanOrEqualTo(limit - 12));

      final fab = byTypeName('_Fab');
      expect(fab, findsOneWidget);
      expect(tester.getRect(fab).bottom, lessThanOrEqualTo(tester.getRect(nav).top));
    });
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'test_helpers.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('opens on the visitor page with no role switcher', (tester) async {
    usePhone(tester);
    await startApp(tester);

    expect(find.text('Find a class that fits your child.'), findsOneWidget);
    expect(find.byKey(const Key('profile-button')), findsOneWidget);
    // The old prototype chips are gone from the top bar.
    expect(find.text('Super admin'), findsNothing);
    expect(byTypeName('_BottomNav'), findsNothing);
  });

  testWidgets('sign in as a role opens that module; sign out returns to visitor',
      (tester) async {
    usePhone(tester);
    await startApp(tester);

    await signInAs(tester, 'student');
    expect(find.text('Find a class that fits your child.'), findsNothing);
    expect(find.text('Student'), findsWidgets); // role name in the top bar
    expect(byTypeName('_BottomNav'), findsOneWidget);

    // Account popup: sign out.
    await tester.tap(find.byKey(const Key('profile-button')));
    await tester.pumpAndSettle();
    expect(find.text('Your account'), findsOneWidget);
    await tester.tap(find.widgetWithText(InkWell, 'Sign out').first);
    await tester.pumpAndSettle();
    expect(find.text('Find a class that fits your child.'), findsOneWidget);
  });

  testWidgets('"I have an account" opens the same sign-in popup', (tester) async {
    usePhone(tester);
    await startApp(tester);

    await tester.tap(find.text('I have an account'));
    await tester.pumpAndSettle();
    expect(find.text('Sign in as'), findsOneWidget);
    expect(find.byKey(const Key('role-guest')), findsOneWidget); // Visitor option
    expect(find.byKey(const Key('profile-email')), findsOneWidget);

    // Choosing Visitor hides the credentials.
    await tester.tap(find.byKey(const Key('role-guest')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('profile-email')), findsNothing);
    expect(find.text('Continue as visitor'), findsOneWidget);
  });
}

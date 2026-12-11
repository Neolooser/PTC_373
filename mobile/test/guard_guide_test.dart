import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ptc373/features/home_page.dart';

void main() {
  testWidgets('ouvre les consignes de garde depuis l’accueil', (tester) async {
    await tester.pumpWidget(MaterialApp(home: HomePage(signOut: () async {})));
    final guideLink = find.text('Organisation des gardes');
    await tester.ensureVisible(guideLink);
    await tester.tap(guideLink);
    await tester.pumpAndSettle();
    expect(find.text('📍 Arrivée au CI'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('🛏️ Couchage'), 240);
    expect(find.text('🛏️ Couchage'), findsOneWidget);
  });
}

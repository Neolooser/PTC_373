import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ptc373/features/vehicle_checks.dart';

void main() {
  testWidgets('affiche les catégories et l’absence de fiche PDF', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: VehicleChecks()));
    await tester.pumpAndSettle();
    expect(find.text('Incendie'), findsOneWidget);
    expect(find.text('FPT Sides'), findsOneWidget);

    await tester.tap(find.byTooltip('Fiche PDF').first);
    await tester.pumpAndSettle();
    expect(find.text('Fiche PDF indisponible.'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.drag(find.byType(PageView), const Offset(-700, 0));
    await tester.pumpAndSettle();
    expect(find.text('SSUAP / SR'), findsOneWidget);
    expect(find.text('VSSUAP 159'), findsOneWidget);
  });
}

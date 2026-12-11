import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ptc373/features/login_page.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  testWidgets('valide la connexion et conserve les espaces du mot de passe', (
    tester,
  ) async {
    String? sentEmail;
    String? sentPassword;
    await tester.pumpWidget(
      MaterialApp(
        home: LoginPage(
          signIn: (email, password) async {
            sentEmail = email;
            sentPassword = password;
            throw const AuthException('invalid', code: 'invalid_credentials');
          },
        ),
      ),
    );
    final submit = find.text('Se connecter');
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(sentEmail, isNull);
    expect(
      find.text('Saisissez votre adresse e-mail et votre mot de passe.'),
      findsOneWidget,
    );

    await tester.enterText(
      find.byType(TextField).at(0),
      ' agent@example.test ',
    );
    await tester.enterText(find.byType(TextField).at(1), ' motdepasse ');
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();

    expect(sentEmail, 'agent@example.test');
    expect(sentPassword, ' motdepasse ');
    expect(find.text('Email ou mot de passe incorrect'), findsOneWidget);
  });
}

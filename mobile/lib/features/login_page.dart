import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, required this.signIn});

  final Future<void> Function(String email, String password) signIn;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final email = TextEditingController();
  final password = TextEditingController();
  bool hidden = true;
  bool busy = false;
  String? error;

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (busy) return;
    if (email.text.trim().isEmpty || password.text.isEmpty) {
      setState(
        () => error = 'Saisissez votre adresse e-mail et votre mot de passe.',
      );
      return;
    }
    setState(() {
      error = null;
      busy = true;
    });
    try {
      await widget.signIn(email.text.trim(), password.text);
    } on AuthException catch (exception) {
      if (!mounted) return;
      setState(() {
        error = exception.code == 'invalid_credentials'
            ? 'Email ou mot de passe incorrect'
            : 'Connexion indisponible. Réessayez.';
      });
    } catch (_) {
      if (mounted) setState(() => error = 'Connexion indisponible. Réessayez.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: AutofillGroup(
                child: Column(
                  children: [
                    Image.asset('assets/logo.jpg', width: 150, height: 150),
                    const SizedBox(height: 20),
                    Text('Connexion', style: theme.textTheme.headlineLarge),
                    const SizedBox(height: 20),
                    TextField(
                      controller: email,
                      enabled: !busy,
                      autofillHints: const [AutofillHints.username],
                      keyboardType: TextInputType.emailAddress,
                      autocorrect: false,
                      decoration: const InputDecoration(
                        labelText: 'adresse email',
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: password,
                      enabled: !busy,
                      obscureText: hidden,
                      autofillHints: const [AutofillHints.password],
                      autocorrect: false,
                      enableSuggestions: false,
                      onSubmitted: (_) => submit(),
                      decoration: InputDecoration(
                        labelText: 'Mot de passe',
                        suffixIcon: IconButton(
                          tooltip: hidden
                              ? 'Afficher le mot de passe'
                              : 'Masquer le mot de passe',
                          onPressed: () => setState(() => hidden = !hidden),
                          icon: Icon(
                            hidden ? Icons.visibility : Icons.visibility_off,
                          ),
                        ),
                      ),
                    ),
                    if (error case final message?)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Text(
                          message,
                          style: TextStyle(color: theme.colorScheme.error),
                        ),
                      ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: busy ? null : submit,
                        child: Text(busy ? 'Connexion…' : 'Se connecter'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

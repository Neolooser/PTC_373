import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'features/home_page.dart';
import 'features/login_page.dart';
import 'features/member_pages.dart';

const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const supabaseKey = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SupabaseClient? client;
  if (Uri.tryParse(supabaseUrl)?.scheme == 'https' &&
      supabaseKey.startsWith('sb_publishable_')) {
    try {
      final instance = await Supabase.initialize(
        url: supabaseUrl,
        publishableKey: supabaseKey,
        authOptions: const FlutterAuthClientOptions(
          localStorage: SessionStorage(),
        ),
      );
      client = instance.client;
    } catch (_) {
      // Allow the application to render an explicit unavailable state.
    }
  }
  runApp(PtcApp(client: client));
}

class SessionStorage extends LocalStorage {
  const SessionStorage();

  static const storage = FlutterSecureStorage();
  static const key = 'ptc_supabase_session';

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> hasAccessToken() => storage.containsKey(key: key);

  @override
  Future<String?> accessToken() => storage.read(key: key);

  @override
  Future<void> removePersistedSession() => storage.delete(key: key);

  @override
  Future<void> persistSession(String persistSessionString) =>
      storage.write(key: key, value: persistSessionString);
}

class PtcApp extends StatelessWidget {
  const PtcApp({super.key, required this.client});

  final SupabaseClient? client;

  ThemeData theme(Brightness brightness) => ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xff007aff),
      brightness: brightness,
    ),
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final auth = client?.auth;
    if (auth == null) {
      return app(
        const ValueKey('unavailable'),
        const Scaffold(
          body: Center(child: Text('Connexion Supabase indisponible.')),
        ),
      );
    }
    return StreamBuilder<AuthState>(
      stream: auth.onAuthStateChange,
      builder: (context, snapshot) {
        final session = auth.currentSession;
        if (session != null && !session.isExpired) {
          return app(
            ValueKey(session.user.id),
            HomePage(
              signOut: () => auth.signOut(scope: SignOutScope.local),
              members: MemberRepository(client!),
            ),
          );
        }
        return app(
          const ValueKey('login'),
          LoginPage(
            signIn: (email, password) async {
              await auth.signInWithPassword(email: email, password: password);
            },
          ),
        );
      },
    );
  }

  MaterialApp app(Key key, Widget home) => MaterialApp(
    key: key,
    title: 'PTC 373',
    debugShowCheckedModeBanner: false,
    theme: theme(Brightness.light),
    darkTheme: theme(Brightness.dark),
    home: home,
  );
}

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AccountPage extends StatefulWidget {
  const AccountPage({super.key, required this.client, required this.signOut});

  final SupabaseClient client;
  final Future<void> Function() signOut;

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  late final profile = widget.client.rpc<List<Map<String, dynamic>>>(
    'ptc_mobile_profile',
  );
  final description = TextEditingController();
  var busy = false;

  @override
  void dispose() {
    description.dispose();
    super.dispose();
  }

  Future<void> report() async {
    final text = description.text.trim();
    if (busy || text.isEmpty) return;
    setState(() => busy = true);
    var message = 'Signalement envoyé.';
    try {
      final result = await widget.client.functions.invoke(
        'ptc-report',
        body: {'description': text},
      );
      if (result.status != 201) message = 'Signalement indisponible.';
    } catch (_) {
      message = 'Signalement indisponible.';
    }
    if (!mounted) return;
    if (message == 'Signalement envoyé.') description.clear();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
    setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Débug')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Informations Utilisateur',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        FutureBuilder(
          future: profile,
          builder: (_, snapshot) {
            if (snapshot.hasError) return const Text('Profil indisponible.');
            final values = snapshot.data;
            if (values == null) return const LinearProgressIndicator();
            if (values.isEmpty) return const Text('Profil non associé.');
            final user = values.single;
            return ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(user['name'] as String? ?? ''),
              subtitle: Text('Niveaux d’accès : ${user['levels'] ?? ''}'),
            );
          },
        ),
        TextButton.icon(
          onPressed: () async {
            try {
              await widget.signOut();
            } catch (_) {
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Déconnexion impossible.')),
              );
            }
          },
          icon: const Icon(Icons.logout),
          label: const Text('Déconnexion'),
        ),
        const SizedBox(height: 16),
        Text('Retour de Bug', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        TextField(
          controller: description,
          enabled: !busy,
          minLines: 3,
          maxLines: 7,
          maxLength: 500,
          decoration: const InputDecoration(
            labelText: 'Décrivez brièvement le problème ici…',
          ),
        ),
        FilledButton(
          onPressed: busy ? null : report,
          child: const Text('Envoyer le signalement'),
        ),
      ],
    ),
  );
}

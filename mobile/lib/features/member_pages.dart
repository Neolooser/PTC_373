import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class MemberRepository {
  const MemberRepository(this.client);

  final SupabaseClient client;

  Future<List<Map<String, dynamic>>> directory() =>
      client.rpc<List<Map<String, dynamic>>>('ptc_mobile_directory');

  Future<List<Map<String, dynamic>>> birthdays() =>
      client.rpc<List<Map<String, dynamic>>>('ptc_mobile_birthdays_today');
}

class DirectoryPage extends StatefulWidget {
  const DirectoryPage({super.key, required this.repository});

  final MemberRepository repository;

  @override
  State<DirectoryPage> createState() => _DirectoryPageState();
}

class _DirectoryPageState extends State<DirectoryPage> {
  late var members = widget.repository.directory();
  var query = '';

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Annuaire')),
    body: Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              labelText: 'Rechercher un utilisateur…',
            ),
            onChanged: (text) =>
                setState(() => query = text.trim().toLowerCase()),
          ),
        ),
        Expanded(
          child: FutureBuilder(
            future: members,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(
                  child: TextButton(
                    onPressed: () =>
                        setState(() => members = widget.repository.directory()),
                    child: const Text('Annuaire indisponible. Réessayer'),
                  ),
                );
              }
              final data = snapshot.data;
              if (data == null) {
                return const Center(child: CircularProgressIndicator());
              }
              final filtered = data
                  .where(
                    (member) =>
                        [
                          member['nom'],
                          member['prenom'],
                          member['mail'],
                          member['telephone'],
                        ].whereType<String>().any(
                          (field) => field.toLowerCase().contains(query),
                        ),
                  )
                  .toList();
              if (filtered.isEmpty) {
                return const Center(child: Text('Aucun résultat'));
              }
              return ListView.separated(
                itemCount: filtered.length,
                separatorBuilder: (_, _) => const Divider(),
                itemBuilder: (_, index) => ContactRow(member: filtered[index]),
              );
            },
          ),
        ),
      ],
    ),
  );
}

class ContactRow extends StatelessWidget {
  const ContactRow({super.key, required this.member});

  final Map<String, dynamic> member;

  Future<void> open(BuildContext context, Uri uri) async {
    var opened = false;
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on PlatformException {
      opened = false;
    }
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Application indisponible.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = member['name'] as String? ?? '';
    final phone = member['telephone'] as String? ?? '';
    final email = member['mail'] as String? ?? '';
    final digits = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    final whatsapp = digits.startsWith('0')
        ? '33${digits.substring(1)}'
        : digits.replaceFirst('+', '');
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name, style: Theme.of(context).textTheme.titleMedium),
          if (phone.isNotEmpty)
            PopupMenuButton<String>(
              onSelected: (action) async {
                switch (action) {
                  case 'Appeler':
                    await open(context, Uri(scheme: 'tel', path: digits));
                  case 'SMS':
                    await open(context, Uri(scheme: 'sms', path: digits));
                  case 'WhatsApp':
                    await open(context, Uri.https('wa.me', '/$whatsapp'));
                  case 'Copier':
                    await Clipboard.setData(ClipboardData(text: phone));
                }
              },
              itemBuilder: (_) => [
                for (final action in ['Appeler', 'SMS', 'WhatsApp', 'Copier'])
                  PopupMenuItem(value: action, child: Text(action)),
              ],
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(phone),
              ),
            ),
          if (email.isNotEmpty)
            PopupMenuButton<String>(
              onSelected: (action) async {
                if (action == 'Copier') {
                  await Clipboard.setData(ClipboardData(text: email));
                } else {
                  await open(context, Uri(scheme: 'mailto', path: email));
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'Écrire', child: Text('Écrire')),
                PopupMenuItem(value: 'Copier', child: Text('Copier')),
              ],
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(email),
              ),
            ),
          if (member['type'] == 'generic') const Text('Générique'),
        ],
      ),
    );
  }
}

class Birthdays extends StatefulWidget {
  const Birthdays({super.key, required this.repository});

  final MemberRepository repository;

  @override
  State<Birthdays> createState() => _BirthdaysState();
}

class _BirthdaysState extends State<Birthdays> with WidgetsBindingObserver {
  late var birthdays = widget.repository.birthdays();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) reload();
  }

  void reload() => setState(() => birthdays = widget.repository.birthdays());

  @override
  Widget build(BuildContext context) => Column(
    children: [
      const SizedBox(height: 24),
      Text(
        'Anniversaires du jour 🎉',
        style: Theme.of(context).textTheme.titleMedium,
      ),
      const SizedBox(height: 12),
      FutureBuilder(
        future: birthdays,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return TextButton(
              onPressed: reload,
              child: const Text('Anniversaires indisponibles. Réessayer'),
            );
          }
          final data = snapshot.data;
          if (data == null) return const CircularProgressIndicator();
          if (data.isEmpty) {
            return const Text("Aucun anniversaire aujourd'hui 😢");
          }
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final member in data)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        children: [
                          Text('${member['prenom']} ${member['nom']}'),
                          Text('${member['age']} ans'),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    ],
  );
}

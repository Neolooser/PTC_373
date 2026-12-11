import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class CompanyPage extends StatelessWidget {
  const CompanyPage({super.key});

  static const months = [
    'Janvier',
    'Février',
    'Mars',
    'Avril',
    'Mai',
    'Juin',
    'Juillet',
    'Août',
    'Septembre',
    'Octobre',
    'Novembre',
    'Décembre',
  ];

  Future<void> openAgendis(BuildContext context) async {
    var opened = false;
    try {
      opened = await launchUrl(
        Uri.https('sdis77.sdis77.fr', '/'),
        mode: LaunchMode.inAppBrowserView,
      );
    } catch (_) {
      opened = false;
    }
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossible d’ouvrir AGENDIS.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    return Scaffold(
      appBar: AppBar(title: const Text('Compagnie')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.amber,
              foregroundColor: Colors.black87,
            ),
            onPressed: () => openAgendis(context),
            child: const Text('AGENDIS'),
          ),
          const SizedBox(height: 20),
          Text(
            'Besoins en personnels - ${months[today.month - 1]} ${today.year}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const Card(
            child: ListTile(
              leading: Icon(Icons.groups, color: Colors.red),
              title: Text('Bientôt Disponible'),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:pdfrx/pdfrx.dart';

import 'account_page.dart';
import 'company_page.dart';
import 'guard_guide.dart';
import 'information_page.dart';
import 'member_pages.dart';
import 'new_arrivals.dart';
import 'organisation_chart.dart';
import 'personnel_photos.dart';
import 'portal_dialog.dart';
import 'vehicle_checks.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.signOut, this.members});

  final Future<void> Function() signOut;
  final MemberRepository? members;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    Widget link(String title, Widget page) => Padding(
      padding: const EdgeInsets.only(top: 15),
      child: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: color.withValues(alpha: 0.1),
          foregroundColor: color,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          padding: const EdgeInsets.all(16),
        ),
        onPressed: () => Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (_) => page)),
        child: Text(title),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Accueil'),
        actions: [
          if (members case final repository?)
            IconButton(
              tooltip: 'Accès Portail',
              icon: const Icon(Icons.garage_outlined),
              onPressed: () => showDialog<void>(
                context: context,
                builder: (_) => PortalDialog(client: repository.client),
              ),
            ),
        ],
      ),
      drawer: Drawer(
        width: 250,
        child: SafeArea(
          child: ListView(
            children: [
              ListTile(
                leading: Image.asset('assets/logo.jpg', width: 40),
                title: const Text('PTC 373'),
                trailing: IconButton(
                  tooltip: 'Fermer',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ),
              for (final page in [
                ('Lisez-moi', Icons.fact_check_outlined),
                if (members != null) ('Annuaire', Icons.contact_phone_outlined),
                ('Compagnie', Icons.groups_outlined),
                if (members != null)
                  ('Nouveaux Arrivants', Icons.person_add_alt_outlined),
                if (members != null) ('Débug', Icons.bug_report_outlined),
                ('Confidentialité', Icons.privacy_tip_outlined),
              ])
                ListTile(
                  leading: Icon(page.$2),
                  title: Text(page.$1),
                  onTap: () {
                    final navigator = Navigator.of(context);
                    navigator.pop();
                    navigator.push(
                      MaterialPageRoute<void>(
                        builder: (_) => switch (page.$1) {
                          'Annuaire' => DirectoryPage(repository: members!),
                          'Compagnie' => const CompanyPage(),
                          'Nouveaux Arrivants' => NewArrivals(
                            client: members!.client,
                          ),
                          'Débug' => AccountPage(
                            client: members!.client,
                            signOut: signOut,
                          ),
                          _ => InformationPage(title: page.$1),
                        },
                      ),
                    );
                  },
                ),
              ListTile(
                leading: const Icon(Icons.logout),
                title: const Text('Déconnexion'),
                onTap: () async {
                  try {
                    await signOut();
                  } catch (_) {
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Déconnexion impossible.')),
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Image.asset('assets/banner.jpg'),
          link(
            'Verifications des Engins',
            VehicleChecks(client: members?.client),
          ),
          if (members case final repository?)
            link('Organigramme', OrganisationChart(client: repository.client)),
          if (members case final repository?)
            link('Trombinoscope', PersonnelPhotos(client: repository.client)),
          link('Règlement intérieur', const RulesPdf()),
          link('Organisation des gardes', const GuardGuide()),
          if (members case final repository?) Birthdays(repository: repository),
        ],
      ),
    );
  }
}

class RulesPdf extends StatelessWidget {
  const RulesPdf({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Règlement intérieur')),
    body: PdfViewer.asset('assets/reglement_interieur.pdf'),
  );
}

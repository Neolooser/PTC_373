import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

class VehicleChecks extends StatefulWidget {
  const VehicleChecks({super.key});

  @override
  State<VehicleChecks> createState() => _VehicleChecksState();
}

class _VehicleChecksState extends State<VehicleChecks> {
  late final groups = loadVehicles();
  var selected = 0;

  static const icons = [
    Icons.local_fire_department,
    Icons.medical_services,
    Icons.more_horiz,
    Icons.inventory_2,
  ];

  Future<Map<String, dynamic>> loadVehicles() async {
    return jsonDecode(await rootBundle.loadString('assets/vehicles.json'))
        as Map<String, dynamic>;
  }

  Future<void> openForm(String url) async {
    var opened = false;
    try {
      final uri = Uri.parse(url);
      if (uri.scheme == 'https' && uri.host == 'docs.google.com') {
        opened = await launchUrl(uri, mode: LaunchMode.inAppBrowserView);
      }
    } on PlatformException {
      opened = false;
    }
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossible d’ouvrir le formulaire.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Vérification des Engins')),
    body: FutureBuilder(
      future: groups,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('Liste des engins indisponible.'));
        }
        final data = snapshot.data;
        if (data == null) {
          return const Center(child: CircularProgressIndicator());
        }
        final categories = data.keys.toList();
        return Column(
          children: [
            SizedBox(
              height: 128,
              child: PageView.builder(
                itemCount: categories.length,
                onPageChanged: (index) => setState(() => selected = index),
                itemBuilder: (_, index) => Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      icons[index],
                      size: 50,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    Text(
                      categories[index],
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Text('${index + 1} / ${categories.length}'),
                  ],
                ),
              ),
            ),
            Expanded(
              child: ListView(
                key: ValueKey(selected),
                padding: const EdgeInsets.all(16),
                children: [
                  for (final vehicle in data[categories[selected]] as List)
                    Card(
                      child: ListTile(
                        title: Text(vehicle['name'] as String),
                        onTap: () => openForm(vehicle['url'] as String),
                      ),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    ),
  );
}

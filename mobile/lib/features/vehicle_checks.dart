import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class VehicleChecks extends StatefulWidget {
  const VehicleChecks({super.key, this.client});

  final SupabaseClient? client;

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
                        trailing: IconButton(
                          tooltip: 'Fiche PDF',
                          icon: const Icon(
                            Icons.picture_as_pdf,
                            color: Colors.red,
                          ),
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => VehiclePdf(
                                client: widget.client,
                                id: vehicle['id'] as String,
                                title: vehicle['name'] as String,
                              ),
                            ),
                          ),
                        ),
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

class VehiclePdf extends StatefulWidget {
  const VehiclePdf({
    super.key,
    required this.client,
    required this.id,
    required this.title,
  });

  final SupabaseClient? client;
  final String id;
  final String title;

  @override
  State<VehiclePdf> createState() => _VehiclePdfState();
}

class _VehiclePdfState extends State<VehiclePdf> {
  late final Future<Uint8List>? document = widget.client?.storage
      .from('FichesEngins')
      .download('${widget.id}.pdf');

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.title)),
    body: FutureBuilder(
      future: document,
      builder: (context, snapshot) {
        if (snapshot.hasError || document == null) {
          return const Center(child: Text('Fiche PDF indisponible.'));
        }
        final bytes = snapshot.data;
        if (bytes == null) {
          return const Center(child: CircularProgressIndicator());
        }
        return PdfViewer.data(bytes, sourceName: '${widget.id}.pdf');
      },
    ),
  );
}

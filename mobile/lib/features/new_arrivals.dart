import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'personnel_photos.dart';

class NewArrivals extends StatefulWidget {
  const NewArrivals({super.key, required this.client});

  final SupabaseClient client;

  @override
  State<NewArrivals> createState() => _NewArrivalsState();
}

class _NewArrivalsState extends State<NewArrivals> {
  late final bucket = widget.client.storage.from('New');
  late var arrivals = load();

  Future<List<Map<String, dynamic>>> load() async {
    const pageSize = 100;
    final result = <Map<String, dynamic>>[];
    for (var start = 0; ; start += pageSize) {
      final page = await widget.client
          .from('New')
          .select('image_name,Texte,Name')
          .order('image_name')
          .range(start, start + pageSize - 1);
      result.addAll(page);
      if (page.length < pageSize) return result;
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Nouveaux Arrivants')),
    body: FutureBuilder(
      future: arrivals,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: TextButton(
              onPressed: () => setState(() => arrivals = load()),
              child: const Text('Nouveaux arrivants indisponibles. Réessayer'),
            ),
          );
        }
        final data = snapshot.data;
        if (data == null) {
          return const Center(child: CircularProgressIndicator());
        }
        if (data.isEmpty) {
          return const Center(child: Text('Aucun nouvel arrivant'));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: data.length,
          itemBuilder: (_, index) {
            final person = data[index];
            final path = person['image_name'] as String? ?? '';
            final name = person['Name'] as String? ?? path;
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Row(
                children: [
                  if (path.isNotEmpty)
                    SizedBox(
                      height: 172,
                      child: PortraitCard(
                        bucket: bucket,
                        path: path,
                        name: name,
                      ),
                    ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        person['Texte'] as String? ?? 'Aucune description',
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    ),
  );
}

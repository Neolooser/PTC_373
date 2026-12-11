import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PersonnelPhotos extends StatelessWidget {
  const PersonnelPhotos({super.key, required this.client});

  final SupabaseClient client;

  static const directories = {
    'Officiers': {
      'Capitaines': 'Officiers/cne',
      'Lieutenants': 'Officiers/ltn',
    },
    'CATE': {'Adjudants-chefs': 'cate/adc', 'Adjudants': 'cate/adj'},
    'CA1': {'Sergents-chefs': 'ca1/sch', 'Sergents': 'ca1/sgt'},
    'HDR': {
      'Caporaux-chefs': 'hdr/cch',
      'Caporaux': 'hdr/cpl',
      'Sapeurs': 'hdr/sap',
    },
    'SSSM': {'IHC': 'sssm/ihc', 'ICS': 'sssm/ics', 'ICN': 'sssm/icn'},
  };

  @override
  Widget build(BuildContext context) {
    final bucket = client.storage.from('Trombinoscope');
    return Scaffold(
      appBar: AppBar(title: const Text('Trombinoscope')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final category in directories.entries)
            Card(
              child: ListTile(
                leading: Image.asset(
                  "assets/ranks/${category.key}.png",
                  width: 48,
                ),
                title: Text(category.key),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => Scaffold(
                      appBar: AppBar(title: Text(category.key)),
                      body: ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          for (final section in category.value.entries)
                            PortraitSection(
                              title: section.key,
                              bucket: bucket,
                              folder: section.value,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class PortraitSection extends StatefulWidget {
  const PortraitSection({
    super.key,
    required this.title,
    required this.bucket,
    required this.folder,
  });

  final String title;
  final StorageFileApi bucket;
  final String folder;

  @override
  State<PortraitSection> createState() => _PortraitSectionState();
}

class _PortraitSectionState extends State<PortraitSection> {
  late var portraits = load();

  Future<List<FileObject>> load() async {
    const limit = 100;
    final images = <FileObject>[];
    for (var offset = 0; ; offset += limit) {
      final page = await widget.bucket.list(
        path: widget.folder,
        searchOptions: SearchOptions(limit: limit, offset: offset),
      );
      images.addAll(
        page.where(
          (item) =>
              !item.name.startsWith('.') &&
              RegExp(
                r'\.(png|jpe?g|webp)$',
                caseSensitive: false,
              ).hasMatch(item.name),
        ),
      );
      if (page.length < limit) return images;
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(widget.title, style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 8),
      FutureBuilder(
        future: portraits,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return TextButton(
              onPressed: () => setState(() => portraits = load()),
              child: const Text('Photos indisponibles. Réessayer'),
            );
          }
          final data = snapshot.data;
          if (data == null) return const LinearProgressIndicator();
          if (data.isEmpty) return const Text('Aucun portrait');
          return SizedBox(
            height: 224,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: data.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, index) {
                final filename = data[index].name;
                return PortraitCard(
                  bucket: widget.bucket,
                  path: '${widget.folder}/$filename',
                  name: filename
                      .replaceFirst(RegExp(r'\.[^.]+$'), '')
                      .replaceAll('_', ' '),
                );
              },
            ),
          );
        },
      ),
      const SizedBox(height: 20),
    ],
  );
}

class PortraitCard extends StatefulWidget {
  const PortraitCard({
    super.key,
    required this.bucket,
    required this.path,
    required this.name,
  });

  final StorageFileApi bucket;
  final String path;
  final String name;

  @override
  State<PortraitCard> createState() => _PortraitCardState();
}

class _PortraitCardState extends State<PortraitCard> {
  late final Future<Uint8List> picture = widget.bucket.download(widget.path);

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 140,
    child: Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Expanded(
            child: FutureBuilder(
              future: picture,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Icon(Icons.broken_image_outlined);
                }
                final bytes = snapshot.data;
                if (bytes == null) {
                  return const Center(child: CircularProgressIndicator());
                }
                return Image.memory(
                  bytes,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  semanticLabel: widget.name,
                  errorBuilder: (_, _, _) =>
                      const Icon(Icons.broken_image_outlined),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text(widget.name, textAlign: TextAlign.center),
          ),
        ],
      ),
    ),
  );
}

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

typedef ChartEntry = Map<String, dynamic>;

class OrganisationChart extends StatefulWidget {
  const OrganisationChart({super.key, required this.client});

  final SupabaseClient client;

  @override
  State<OrganisationChart> createState() => _OrganisationChartState();
}

class _OrganisationChartState extends State<OrganisationChart> {
  late final bucket = widget.client.storage.from('Organigramme');
  late var chart = load();

  Future<ChartEntry> load() async {
    return jsonDecode(utf8.decode(await bucket.download('organigramme.json')))
        as ChartEntry;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Organigramme')),
    body: FutureBuilder(
      future: chart,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: TextButton(
              onPressed: () => setState(() => chart = load()),
              child: const Text('Organigramme indisponible. Réessayer'),
            ),
          );
        }
        final data = snapshot.data;
        if (data == null) {
          return const Center(child: CircularProgressIndicator());
        }
        final leader = data['leader'] as ChartEntry;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ChartPortrait(
              bucket: bucket,
              path: leader['image'] as String?,
              size: 180,
            ),
            for (final line in leader['heading'] as List)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(line as String, textAlign: TextAlign.center),
              ),
            const SizedBox(height: 16),
            ChartGrid(
              bucket: bucket,
              entries: (data['groups'] as List).cast<ChartEntry>(),
            ),
          ],
        );
      },
    ),
  );
}

class ChartGrid extends StatelessWidget {
  const ChartGrid({super.key, required this.bucket, required this.entries});

  final StorageFileApi bucket;
  final List<ChartEntry> entries;

  @override
  Widget build(BuildContext context) => GridView.count(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    crossAxisCount: 2,
    mainAxisSpacing: 12,
    crossAxisSpacing: 12,
    childAspectRatio: 0.9,
    children: [
      for (final entry in entries)
        InkWell(
          onTap: entry['entries'] != null || entry['detail'] != null
              ? () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ChartPage(bucket: bucket, entry: entry),
                  ),
                )
              : null,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: ChartPortrait(
                  bucket: bucket,
                  path: entry['image'] as String?,
                  size: 128,
                  tint: const {
                    'red': Colors.red,
                    'orange': Colors.orange,
                    'green': Colors.green,
                    'purple': Colors.purple,
                    'yellow': Colors.amber,
                    'blue': Colors.blue,
                    'gray': Colors.grey,
                    'pink': Colors.pink,
                  }[entry['color']],
                ),
              ),
              const SizedBox(height: 8),
              Text(entry['title'] as String, textAlign: TextAlign.center),
            ],
          ),
        ),
    ],
  );
}

class ChartPage extends StatelessWidget {
  const ChartPage({super.key, required this.bucket, required this.entry});

  final StorageFileApi bucket;
  final ChartEntry entry;

  @override
  Widget build(BuildContext context) {
    final children = entry['entries'] as List?;
    final detail = entry['detail'] as ChartEntry?;
    final members = detail?['members'] as List? ?? const [];
    final missions = detail?['missions'] as List? ?? const [];
    return Scaffold(
      appBar: AppBar(title: Text(entry['title'] as String)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (children != null)
            ChartGrid(bucket: bucket, entries: children.cast<ChartEntry>()),
          if (detail?['image'] case final String path)
            ChartPortrait(bucket: bucket, path: path, size: 180),
          for (final line in detail?['heading'] as List? ?? const [])
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text(line as String, textAlign: TextAlign.center),
            ),
          if (members.isNotEmpty) ...[
            const SizedBox(height: 20),
            Text('Membres', style: Theme.of(context).textTheme.titleLarge),
            Wrap(
              children: [
                for (final member in members)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(member as String),
                    ),
                  ),
              ],
            ),
          ],
          if (missions.isNotEmpty) ...[
            const SizedBox(height: 20),
            Text('Missions', style: Theme.of(context).textTheme.titleLarge),
            for (final mission in missions)
              ListTile(
                leading: const Icon(Icons.check_circle, color: Colors.green),
                title: Text(mission as String),
              ),
          ],
        ],
      ),
    );
  }
}

class ChartPortrait extends StatefulWidget {
  const ChartPortrait({
    super.key,
    required this.bucket,
    required this.path,
    required this.size,
    this.tint,
  });

  final StorageFileApi bucket;
  final String? path;
  final double size;
  final Color? tint;

  @override
  State<ChartPortrait> createState() => _ChartPortraitState();
}

class _ChartPortraitState extends State<ChartPortrait> {
  late final Future<Uint8List>? image = widget.path == null
      ? null
      : widget.bucket.download(widget.path!);

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      width: widget.size,
      height: widget.size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: widget.tint ?? Theme.of(context).colorScheme.primary,
          width: 2,
        ),
      ),
      child: FutureBuilder(
        future: image,
        builder: (context, snapshot) {
          final bytes = snapshot.data;
          if (bytes == null) return const Icon(Icons.groups_outlined);
          return Image.memory(bytes, fit: BoxFit.cover);
        },
      ),
    ),
  );
}

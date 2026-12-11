import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class InformationPage extends StatefulWidget {
  const InformationPage({super.key, required this.title});

  final String title;

  @override
  State<InformationPage> createState() => _InformationPageState();
}

class _InformationPageState extends State<InformationPage> {
  late final Future<List<dynamic>> sections = loadSections();

  Future<List<dynamic>> loadSections() async {
    final text = await rootBundle.loadString('assets/information.json');
    final pages = jsonDecode(text) as Map<String, dynamic>;
    return pages[widget.title] as List<dynamic>;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.title)),
    body: FutureBuilder(
      future: sections,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('Impossible de charger cette page.'));
        }
        final data = snapshot.data;
        if (data == null) {
          return const Center(child: CircularProgressIndicator());
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            for (final section in data)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Text(
                  (section['heading'] ?? section['body']) as String,
                  style: section['heading'] == null
                      ? null
                      : Theme.of(context).textTheme.titleLarge,
                ),
              ),
          ],
        );
      },
    ),
  );
}

import 'package:flutter/material.dart';

class GuardGuide extends StatelessWidget {
  const GuardGuide({super.key});

  static const sections = <String, List<String>>{
    '📍 Arrivée au CI': [
      'Se signaler sur la feuille de garde du jour en faisant une marque à côté de son nom.',
    ],
    '⏰ Rassemblement matin': [
      '• Lundi, mercredi et jeudi : 07H30',
      '• Mardi, vendredi, samedi et dimanche : 08H00',
    ],
    '🏃‍♂️ Sport': [
      '• Lundi et jeudi : piscine Nautil (douche sur place)',
      '• Mercredi : espace forme Nautil (douche sur place)',
      '• Vendredi : escalade (créneau dans l’après-midi)',
    ],
    '🌤️ Rassemblement après-midi': [
      '• Lundi, mercredi et jeudi : 14H30',
      '• Mardi et vendredi : 14H00',
      '• Vendredi : tenue de feu + vérification des EPIS',
    ],
    '💪 Sport libre': ['À partir de 17H00'],
    '🛏️ Couchage': [
      '• Noter son nom sur le tableau à l’entrée des chambres',
      '• Le matin : nettoyer, aérer puis appuyer sur "My" des volets',
      '• Avant de partir : barrer son nom sans l’effacer',
    ],
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Organisation des gardes')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'Guide pour préparer vos gardes 👨‍🚒',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
          ),
          for (final section in sections.entries)
            Padding(
              padding: const EdgeInsets.only(top: 20),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(section.key, style: theme.textTheme.titleMedium),
                      for (final line in section.value)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(line),
                        ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

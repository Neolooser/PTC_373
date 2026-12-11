# PTC 373

Client Flutter iOS et Android du CIS Pontault-Combault. L’état de la migration, les dépendances serveur et les vérifications figurent dans [MIGRATION.md](../MIGRATION.md).

```sh
flutter pub get
flutter run --dart-define=SUPABASE_URL=https://PROJECT.supabase.co \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_…
```

Utiliser le projet Supabase existant et sa clé publiable. Les builds CI compilent sans identifiants. Le projet iOS reprend l’identifiant Swift `App.PTC-373`. Sélectionner l’équipe Apple et configurer la signature avant une installation sur appareil ou une archive.

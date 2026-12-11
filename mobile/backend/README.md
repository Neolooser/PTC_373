# Configuration Supabase de recette

Appliquer `member_projections.sql` à une copie de recette du projet existant après validation des colonnes de `public.users`. L’administrateur renseigne `ptc_mobile_private.member_access` à partir d’une correspondance vérifiée entre chaque UUID Supabase Auth et l’identifiant du profil existant. Les deux autorisations sont désactivées par défaut. Accorder chaque autorisation selon les règles de la caserne et les retirer lors d’un départ.

Tester une session sans droit, une session habilitée et un appel anonyme. Vérifier aussi la lecture directe de `public.users` avec la clé publiable. Cette migration ajoute deux projections. Elle conserve les politiques existantes pour éviter une rupture du client Swift pendant la recette. Avant mise en production, une lecture directe doit être contrôlée séparément.

Pour les portraits, le client utilise le compartiment existant `Trombinoscope` avec un JWT Supabase. Vérifier les règles de liste et de lecture des objets par rôle. Planifier le passage du compartiment en privé avec le propriétaire du service, car le Swift référence des URL publiques. Tester l’accès anonyme, l’accès d’un compte sans droit et le retrait des droits. Le client Flutter ne conserve pas de cache disque des portraits.

Le compte de service Google, les secrets OAuth serveur et le jeton GitHub de signalement restent dans un coffre serveur. Voir le plan de [migration](../../MIGRATION.md).

Les arrivants utilisent la table et le compartiment `New`. Accorder la lecture des colonnes `image_name`, `Texte`, `Name` et des objets selon les droits existants. Les compartiments `Organigramme` et `FichesEngins` sont des choix de stockage pour Flutter. Les créer en mode privé au moment de la recette et contrôler les droits de lecture.

Pour alimenter l’organigramme, exécuter `python3 mobile/backend/tools/export_organigramme.py /chemin/prive` depuis le dépôt. Importer le JSON et le dossier `images/` dans le compartiment `Organigramme`. L’export contient des noms et portraits. Le conserver dans un emplacement protégé, hors contrôle de version. Les fiches d’engins doivent être ajoutées dans `FichesEngins` à la racine, avec le nom `ID.pdf` correspondant à `assets/vehicles.json`. Confirmer la disponibilité des fichiers et les droits des liens Google Forms, dont la source Swift contient des URL d’édition.

Configurer AGENDIS selon les règles de connexion de l’organisation. Dans Swift, les besoins en personnel sont des données de démonstration. La migration reprend le texte affiché et le lien réel.

Débug lit le profil du compte connecté via `ptc_mobile_profile()`. L’envoi appelle `ptc-report` avec le champ `description`. La fonction est fournie dans `supabase/functions/ptc-report`. Après avoir installé la migration SQL sur l’environnement de recette, définir `PTC_REPORT_GITHUB_REPOSITORY` sur un dépôt privé et `PTC_REPORT_GITHUB_TOKEN` sur un jeton finement limité à ce dépôt avec les droits de création d’issues. Configurer ces valeurs dans le coffre Supabase puis déployer `ptc-report` avec la vérification JWT. Vérifier la limitation de fréquence, le refus d’une destination publique et le retour 201 avec un rapport de recette. Le client transmet le texte saisi. Le nom, le courriel, les rôles et les données de l’appareil ne font pas partie du rapport envoyé malgré leur présence dans l’ancien modèle Swift.

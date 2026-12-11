# Configuration Supabase de recette

Appliquer `member_projections.sql` à une copie de recette du projet existant après validation des colonnes de `public.users`. L’administrateur renseigne `ptc_mobile_private.member_access` à partir d’une correspondance vérifiée entre chaque UUID Supabase Auth et l’identifiant du profil existant. Les deux autorisations sont désactivées par défaut. Accorder chaque autorisation selon les règles de la caserne et les retirer lors d’un départ.

Tester une session sans droit, une session habilitée et un appel anonyme. Vérifier aussi la lecture directe de `public.users` avec la clé publiable. Cette migration ajoute deux projections. Elle conserve les politiques existantes pour éviter une rupture du client Swift pendant la recette. Avant mise en production, une lecture directe doit être contrôlée séparément.

Pour les portraits, le client utilise le compartiment existant `Trombinoscope` avec un JWT Supabase. Vérifier les règles de liste et de lecture des objets par rôle. Planifier le passage du compartiment en privé avec le propriétaire du service, car le Swift référence des URL publiques. Tester l’accès anonyme, l’accès d’un compte sans droit et le retrait des droits. Le client Flutter ne conserve pas de cache disque des portraits.

Le compte de service Google, les secrets OAuth serveur et le jeton GitHub de signalement restent dans un coffre serveur. Voir le plan de [migration](../../MIGRATION.md).

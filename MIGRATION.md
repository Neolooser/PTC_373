# Migration PTC 373 vers Flutter

Source fonctionnelle figée sur `flutter`, commit `526bffa17049f4ba453c7607f4df48df85ee216d`. L’application Flutter vivra dans `mobile/`. Le projet Xcode, ses sources et ses ressources restent à leur emplacement d’origine.

## Fonctionnalités accessibles depuis l’application Swift

| Fonctionnalité | Parcours et critères de vérification | Mise en œuvre | Vérification |
|---|---|---|---|
| Connexion Supabase | Courriel et mot de passe, erreur, restauration par session Supabase, expiration et déconnexion | Partiel | Validation locale du formulaire et erreur. Session réelle à tester. |
| Accueil et navigation | Accueil, menu latéral, actions et ordre des sections, retour, thèmes système | Partiel | Navigation gardes et engins vérifiée. Fidélité et thèmes à vérifier sur appareils. |
| Anniversaires | Données utilisateur, filtre jour/mois, rafraîchissement au retour, cartes et défilement | Client et SQL prêts pour recette | Données Supabase et reprise d’application à tester. |
| Trombinoscope | Carrousel Officiers, CATE, CA1, HDR et SSSM, photos, états vide et erreur | Client prêt pour recette | Vérifier les cinq catégories, les visuels et les règles Storage. |
| Organigramme | Sections services, tuteurs, référents et associatif, missions, contacts et visuels | Client et export prêts pour recette | Export contrôlé localement, 25 entrées et 30 images. Recette sur appareil à faire. |
| Annuaire | Recherche, annuaire nominatif, appel, SMS, WhatsApp, e-mail et copie | Client et SQL prêts pour recette | Autorisations, actions de contact et données réelles à tester. |
| Vérifications des engins | Quatre catégories, 21 engins et kits, libellés, liens Forms et accès aux fiches | Partiel | Carrousel, libellés et écran PDF indisponible testés. Ouverture Google et fiches réelles à vérifier. |
| Organisation des gardes | Sections et consignes de garde de la source Swift | Oui | Test Flutter du parcours depuis l’accueil et du défilement. |
| Documents PDF | Règlement intérieur embarqué, affichage et zoom, droits sur les fiches distantes | Partiel | PDF original intégré. Lecteur et zoom sur appareils à vérifier. Fiches distantes à fournir. |
| Compagnie | Besoins du mois et lien AGENDIS | Comportement Swift porté | Vérifier AGENDIS sur appareil. Les besoins restent simulés comme dans le Swift. |
| Nouveaux Arrivants | Liste, portraits et textes distants, états chargement et erreur | Client prêt pour recette | Règles RLS, fichiers et correspondance des textes sur Supabase à tester. |
| Lisez-moi et Confidentialités | Contenus et navigation du menu | Partiel | Contenus principaux intégrés. Comparaison visuelle à faire. |
| Débug | Informations de session et signalement, envoi authentifié via serveur | Client, SQL et fonction prêts pour recette | Déploiement de recette, autorisations, débit et destination privée à tester. |
| Accès Portail | Accès physique actif dans Swift. Validation côté serveur habilité et recette avec simulateur du contrôleur | Dialogue client et contrat serveur | Service habilité et contrôleur de recette requis. |
| Projets natifs et CI | Analyse et tests Flutter, APK Android, compilation iOS sans signature puis validation signée | Configurés | Analyse et tests Flutter réussis. État des builds suivi dans la PR. |

Le règlement intérieur est l’unique PDF suivi comme fichier autonome. Le Swift référence 21 fiches d’engins. L’IPA suivi contient `FPT1.pdf`, récupérable pour le compartiment privé `FichesEngins`, et deux anciens PDF Trombinoscope et Organigramme sans entrée dans le menu actuel. Les 20 autres fiches restent à fournir. Le règlement intérieur de l’IPA correspond au fichier source.

## Fonctionnalités désactivées et code hors parcours

Le menu commente Documents de formation, Remise, Médiathèque, Gazette PTC et Événement (Sondages). Dates importantes est compilé et sans destination dans le menu actif. La médiathèque et ses appels Drive restent à l’inventaire sans réactivation implicite. `MainView` est une vue d’accueil de secours définie dans le même fichier que `RootView`. Les fichiers hors cible comprennent des doublons de Home, PDF, Personnel, GitHub et Drive, ainsi que des emplacements réservés à l’organigramme.

## Comptes, confidentialité et intégrations

- La connexion actuelle appelle Supabase Auth. Le Swift restaure ensuite un état local depuis un identifiant mémorisé et télécharge la liste utilisateur pour résoudre le profil. Le client Flutter doit préserver les comptes et les données, restaurer une session Supabase valide et résoudre son profil par `auth.uid()`. Les rôles proviennent du serveur. L’interface applique la visibilité attendue et le serveur contrôle indépendamment chaque lecture et action.
- Revoir les accès au jeu utilisateur utilisé par l’annuaire et les anniversaires. Exposer des projections distinctes avec seulement les champs nécessaires. Vérifier les règles RLS sur profils, annuaire, anniversaires et stockage avec des comptes de recette de rôles différents et un appel sans session. Ne pas embarquer les jeux de données personnels Swift dans Flutter.
- Un fichier de compte de service Google est suivi par Git dans `PTC 373/service-account-credentials.json`. Les anciennes implémentations `AuthGoogleService.swift` et `GoogleDriveService.swift` contiennent des mécanismes de chargement et de signature côté client. Considérer la clé comme exposée, la révoquer dans Google Cloud IAM et examiner les accès. Vérifier aussi les archives IPA distribuées et l’historique Git. L’IPA suivi contient aussi un jeton GitHub fine-grained incorporé au binaire `PTC 373.app/PTC 373`. Sa validité et ses droits sont inconnus. Le révoquer dans GitHub, examiner les accès et remplacer les archives distribuées. La rotation et la purge éventuelle sont des opérations distinctes sur l’existant.
- L’URL Supabase et la clé publishable sont présentes dans Swift. Elles sont publiques par conception. Vérifier les politiques avec cette clé et fournir ces deux valeurs à Flutter via les paramètres de build. Toute clé Supabase privilégiée et tout jeton de signalement GitHub doivent rester côté serveur.
- Configurer une API authentifiée, idéalement des Edge Functions Supabase, pour les ressources Google protégées et les signalements. Vérifier session, rôle, ressource autorisée, limitation de débit et journalisation minimale. Stocker les identifiants Google et GitHub dans le coffre serveur. Conserver les liens Google Forms existants après contrôle de leurs paramètres de partage. Si un flux de connexion Google est déployé, déclarer les identifiants publics OAuth iOS et Android et les redirections Supabase, avec PKCE et secrets OAuth côté fournisseur ou serveur.
- L’accès portail est une action physique sensible. La recette nécessite un environnement autorisé et un contrôleur de test. L’adresse, le code et la commande du contrôleur doivent rester protégés, sans requête directe depuis l’application et sans code dans les URL ou journaux.

## Ordre de livraison

1. Créer le projet natif Flutter, les thèmes, la navigation et la CI. Conserver les ressources visuelles statiques utilisées après vérification de leur contenu.
2. Migrer la session Supabase, les projections privées et leurs tests d’autorisation avant d’exposer les écrans de données.
3. Migrer l’accueil, les pages et cartes statiques, l’organigramme, les gardes et la lecture PDF.
4. Brancher le trombinoscope, les anniversaires, l’annuaire, les arrivants, Compagnie, Forms et les PDF distants. Migrer les signalements derrière le serveur. Valider le parcours du portail avec l’exploitant.
5. Exécuter `flutter analyze`, `flutter test`, le build Android et le build iOS, puis vérifier les parcours sur appareils, dans les deux thèmes. Ouvrir la PR avec `flutter` comme base.

## Configuration et recette

- **Supabase**. Relever le projet existant, le schéma et les règles RLS depuis le tableau de bord. Créer des comptes de recette et contrôler la liaison d’identité avant tout changement de production.
- **Google**. Confirmer le partage des dossiers, Sheets et Forms, l’identité serveur de remplacement et les paramètres OAuth applicables. Les tests de données utilisent un espace de recette.
- **Apple**. Configurer l’équipe, l’identifiant d’application de distribution, les capacités et les profils de provisionnement. Une compilation sans signature exige Xcode sous macOS. Tester les liens et la session sur un iPhone signé.
- **Android**. Fixer l’identifiant de distribution avant publication. Fournir l’empreinte SHA appropriée pour OAuth si activé et créer la signature de publication dans un coffre CI.

## Vérifications d’ingénierie

- Flutter 3.38.9. `flutter analyze` sans erreur et trois tests Flutter réussis. Les tests couvrent la validation du formulaire de connexion et le retour d’erreur, la navigation et le défilement des gardes, ainsi que le carrousel des engins et le cas d’une fiche PDF indisponible.
- Le build Android local a atteint Gradle. L’installation automatique du second NDK a saturé le disque. Les compilations Android et simulateur iOS sont lancées via GitHub Actions. L’environnement Linux local ne dispose pas de Xcode.
- Les projections SQL ont été vérifiées sur PostgreSQL isolé avec données synthétiques, accès anonyme, deux profils et limite de fréquence. La fonction de signalement passe `deno check`. Les contrôles de confidentialité sur Supabase et l’intégration GitHub restent à valider avec les comptes de recette. Voir [la procédure de configuration](mobile/backend/README.md).

## Inventaire de tous les fichiers Swift

La cible est déterminée par les entrées Sources du projet Xcode. Pour les noms de fichier en double, le chemin compte. Le nombre de lignes décrit le fichier suivi au commit de départ.

| Fichier | Cible | Lignes | Symboles déclarés |
|---|---|---:|---|
| `PTC 373/AuthSystem/Services/PDF.swift` | Hors cible | 77 | PDFDestination, PDFViewer |
| `PTC 373/AuthSystem/Services/TrombinoscopeService.swift` | Hors cible | 111 | PersonnelService |
| `PTC 373/AuthSystem/Views/HomeMenuView/Organigramme/Asso/Amicale.swift` | Hors cible | 0 | — |
| `PTC 373/AuthSystem/Views/HomeMenuView/Organigramme/Asso/Untitled 2.swift` | Hors cible | 0 | — |
| `PTC 373/DataBase/AppMenuItem.swift` | Application | 35 | AppMenuItem |
| `PTC 373/DataBase/Member.swift` | Application | 12 | Member, CodingKeys |
| `PTC 373/DataBase/User.swift` | Application | 132 | UserLevel, User, CodingKeys, UserType |
| `PTC 373/GitHubService.swift` | Hors cible | 47 | GitHubService, GitHubIssue |
| `PTC 373/Models/Personnel.swift` | Hors cible | 2 | — |
| `PTC 373/PTC_373App.swift` | Application | 13 | MyApp |
| `PTC 373/Persistence.swift` | Application | 56 | PersistenceController |
| `PTC 373/Ressources/icons.swift` | Hors cible | 2 | — |
| `PTC 373/Services/AuthGoogleService.swift` | Hors cible | 175 | AuthGoogleService |
| `PTC 373/Services/AuthService.swift` | Application | 177 | AuthService |
| `PTC 373/Services/BirthdayManager.swift` | Hors cible | 8 | — |
| `PTC 373/Services/BirthdayService.swift` | Application | 59 | BirthdayService |
| `PTC 373/Services/GitHubService.swift` | Application | 77 | GitHubService |
| `PTC 373/Services/GoogleDriveService.swift` | Hors cible | 211 | GDriveFile, GDriveFilesResponse, GoogleServiceAccount, GoogleDriveService, Data, Dictionary |
| `PTC 373/Services/GoogleServiceAccount.swift` | Application | 81 | GDriveFile, GDriveFilesResponse, GoogleDriveService |
| `PTC 373/Services/NouveauxArrivantsService.swift` | Application | 221 | NouveauxArrivantsService, NouveauxArrivant |
| `PTC 373/Services/PDF.swift` | Application | 77 | PDFDestination, PDFViewer |
| `PTC 373/Services/PDF/PDFViewer.swift` | Hors cible | 3 | — |
| `PTC 373/Services/SafariService.swift` | Application | 25 | SafariViewManager, SafariView |
| `PTC 373/Services/SupabaseService.swift` | Hors cible | 6 | — |
| `PTC 373/Services/TrombinoscopeService.swift` | Application | 230 | PersonnelService, CacheKeys, Personnel, PersonnelViewModel |
| `PTC 373/Services/UserService.swift` | Application | 101 | UserService |
| `PTC 373/Views/AssetViews/HomeViewComponents.swift` | Application | 44 | PDFButton, BirthdaySection |
| `PTC 373/Views/AssetViews/LoginView.swift` | Application | 85 | LoginView |
| `PTC 373/Views/AssetViews/RootView.swift` | Application | 41 | RootView, MainView |
| `PTC 373/Views/AssetViews/SideMenuView.swift` | Application | 94 | SideMenuView |
| `PTC 373/Views/HomeMenuView/Organigramme/Asso/ASSAP.swift` | Application | 157 | AssoDetailViewASSAP |
| `PTC 373/Views/HomeMenuView/Organigramme/Asso/Amicale.swift` | Application | 160 | AssoDetailViewAmicale |
| `PTC 373/Views/HomeMenuView/Organigramme/Asso/COS.swift` | Application | 159 | AssoDetailViewCOS |
| `PTC 373/Views/HomeMenuView/Organigramme/Asso/JSP.swift` | Application | 161 | AssoDetailViewJSP |
| `PTC 373/Views/HomeMenuView/Organigramme/Asso/Lupins.swift` | Application | 157 | AssoDetailViewLupins |
| `PTC 373/Views/HomeMenuView/Organigramme/Associatif/Associatif.swift` | Hors cible | 8 | — |
| `PTC 373/Views/HomeMenuView/Organigramme/DétailsOrganigramme.swift` | Application | 245 | Services, Tuteurs, Referents, Associatif, ServiceCircleView, TuteurDetailView, ReferentDetailView, AssociationDetailView |
| `PTC 373/Views/HomeMenuView/Organigramme/Organigramme.swift` | Application | 135 | Organigramme, SectionView |
| `PTC 373/Views/HomeMenuView/Organigramme/Référents/Référents.swift` | Hors cible | 8 | — |
| `PTC 373/Views/HomeMenuView/Organigramme/Services/Com.swift` | Application | 156 | ServiceDetailViewCom |
| `PTC 373/Views/HomeMenuView/Organigramme/Services/Compagnie.swift` | Application | 161 | ServiceDetailViewCompagnie |
| `PTC 373/Views/HomeMenuView/Organigramme/Services/FormationSport.swift` | Application | 188 | ServiceDetailViewFormationSport |
| `PTC 373/Views/HomeMenuView/Organigramme/Services/Habillement.swift` | Application | 145 | ServiceDetailViewHabillement |
| `PTC 373/Views/HomeMenuView/Organigramme/Services/Infra.swift` | Application | 188 | ServiceDetailViewInfra |
| `PTC 373/Views/HomeMenuView/Organigramme/Services/Materiel.swift` | Application | 161 | ServiceDetailViewMateriel |
| `PTC 373/Views/HomeMenuView/Organigramme/Services/Prevision.swift` | Application | 152 | ServiceDetailViewPrevision |
| `PTC 373/Views/HomeMenuView/Organigramme/Services/Volontariat.swift` | Application | 153 | ServiceDetailViewVolontariat |
| `PTC 373/Views/HomeMenuView/Organigramme/Tuteurs/Tuteurs.swift` | Hors cible | 8 | — |
| `PTC 373/Views/HomeMenuView/OrganisationDesGardes.swift` | Application | 84 | OrganisationDesGardes |
| `PTC 373/Views/HomeMenuView/Trombinoscope/Categories/CA1.swift` | Application | 29 | CA1 |
| `PTC 373/Views/HomeMenuView/Trombinoscope/Categories/CATE.swift` | Application | 29 | CATE |
| `PTC 373/Views/HomeMenuView/Trombinoscope/Categories/HDR.swift` | Application | 33 | HDR |
| `PTC 373/Views/HomeMenuView/Trombinoscope/Categories/Officiers.swift` | Application | 29 | Officiers |
| `PTC 373/Views/HomeMenuView/Trombinoscope/Categories/SSSM.swift` | Application | 33 | SSSM |
| `PTC 373/Views/HomeMenuView/Trombinoscope/TrombiView.swift` | Application | 49 | CarouselView, PersonnelCardView |
| `PTC 373/Views/HomeMenuView/Trombinoscope/Trombinoscope.swift` | Application | 77 | Trombinoscope, SectionTrombiView |
| `PTC 373/Views/HomeMenuView/VerifDesEngins.swift` | Application | 161 | VerifDesEngins, VerifDesEngins_Previews |
| `PTC 373/Views/HomeView.swift` | Application | 369 | HomeView |
| `PTC 373/Views/SideMenuView/Annuaire.swift` | Application | 217 | Annuaire, UserRow, PhoneView, EmailView |
| `PTC 373/Views/SideMenuView/CompagnieView.swift` | Application | 127 | CompagnieView, CompagnieViewModel |
| `PTC 373/Views/SideMenuView/Confidentialité.swift` | Application | 129 | Confidentialités |
| `PTC 373/Views/SideMenuView/DatesImportantes.swift` | Application | 17 | DatesImportantes |
| `PTC 373/Views/SideMenuView/Debug.swift` | Application | 285 | Debug |
| `PTC 373/Views/SideMenuView/DocumentsDeFormation.swift` | Application | 17 | DocumentsDeFormation |
| `PTC 373/Views/SideMenuView/GazettePTC.swift` | Application | 17 | GazettePTC |
| `PTC 373/Views/SideMenuView/HomeView.swift` | Hors cible | 369 | HomeView |
| `PTC 373/Views/SideMenuView/Lisez_moi.swift` | Application | 45 | Lisez_moi |
| `PTC 373/Views/SideMenuView/NouveauxArrivants.swift` | Application | 85 | NouveauxArrivants, ArrivantRow, NouveauxArrivantsViewModel |
| `PTC 373/Views/SideMenuView/PhotosVideos.swift` | Application | 136 | DriveViewModel, MediaLibraryView, MediaItemView, ImageDetailView |
| `PTC 373/Views/SideMenuView/Remise.swift` | Application | 18 | Remise |
| `PTC 373/Views/SideMenuView/Sondages.swift` | Application | 17 | Sondages |
| `PTC 373Tests/PTC_373Tests.swift` | Tests unitaires | 35 | PTC_373Tests |
| `PTC 373Tests/test.swift` | Hors cible | 252 | Debug, Debug_Previews |
| `PTC 373UITests/PTC_373UITests.swift` | Tests UI | 41 | PTC_373UITests |
| `PTC 373UITests/PTC_373UITestsLaunchTests.swift` | Tests UI | 32 | PTC_373UITestsLaunchTests, var |

# Radio RFF

Application Flutter de la radio RFF : téléphones Android, Android TV et iOS.

## Publier sur iOS sans Mac

[Codemagic](https://codemagic.io) compile l'application sur un Mac distant, la
signe et l'envoie sur TestFlight, qui l'installe sur l'iPhone. Il faut un compte
Apple Developer payant. Le compte individuel Codemagic inclut 250 minutes
gratuites par mois.

### À faire une seule fois

1. **Identifiant** : sur [developer.apple.com](https://developer.apple.com/account/resources/identifiers/list),
   **Identifiers > + > App IDs > App**, Bundle ID *Explicit* : `org.flmrff.radio`.
2. **Application** : sur [App Store Connect](https://appstoreconnect.apple.com),
   **Apps > + > New App**, plateforme iOS, avec cet identifiant.
3. **Clé API** : dans App Store Connect, **Users and Access > Integrations >
   App Store Connect API > +**, accès **App Manager**. Télécharger le fichier
   `.p8` (possible une seule fois) et noter **Key ID** et **Issuer ID**.
   Ne jamais mettre ce fichier dans git : le dépôt est public.
4. **Codemagic** : se connecter avec GitHub et ajouter le dépôt `radio`.
5. **Clé dans Codemagic** : **Team settings > Team integrations > Developer
   Portal > Manage keys > Add key**. La nommer exactement `radio-flf`.
6. **Certificat** : **Team settings > codemagic.yaml settings > Code signing
   identities > iOS certificates > Generate certificate**, type **Apple
   Distribution**. Le télécharger avec son mot de passe, puis l'ajouter dans
   l'onglet d'envoi (**Upload certificate**).
7. **Profil** : sur developer.apple.com, **Profiles > + > App Store Connect**,
   choisir `org.flmrff.radio` et ce certificat. Puis, dans Codemagic, onglet
   **iOS provisioning profiles**, le récupérer avec **Fetch profiles**.

### À chaque version

1. Augmenter la version (`1.0.2`) dans `pubspec.yaml` et pousser sur git.
2. Dans Codemagic, **Start new build**, choisir la branche et **iOS vers TestFlight**.
3. Dans App Store Connect, onglet **TestFlight**, créer un groupe de test interne
   et s'y ajouter (la première fois).
4. Sur l'iPhone, installer l'application **TestFlight** et ouvrir l'invitation.
5. Après les tests, compléter la fiche avec [les textes prêts à copier](store/ios/fiche_app_store.md)
   et soumettre l'application à Apple depuis
   App Store Connect.

## Publier sur iOS avec Xcode (avec un Mac)

Il faut un Mac avec Xcode, CocoaPods, Flutter 3.41 ou plus récent, et un compte
Apple Developer payant.

### 1. Préparer le projet

```bash
git clone https://github.com/Pastorabe/radio.git
cd radio
git checkout corrections-demarrage
flutter pub get
cd ios
pod install --repo-update
cd ..
flutter build ios --config-only --release
open ios/Runner.xcworkspace
```

Ouvrir toujours `Runner.xcworkspace`, jamais `Runner.xcodeproj`.

`pod install` met à jour `ios/Podfile.lock` : ce fichier est à commiter.

### 2. Signer

Dans Xcode : cible **Runner** > **Signing & Capabilities** > cocher
**Automatically manage signing** et choisir votre **Team**.

L'identifiant iOS est `org.flmrff.radio` (`com.radio.flf` sur Android, car Apple le refuse). Il doit rester identique à celui de
`ios/Runner/GoogleService-Info.plist`. Pour en changer, créer d'abord une
application iOS avec le nouvel identifiant dans la console Firebase, puis
remplacer ce fichier et les valeurs `ios` de `lib/firebase_options.dart`.

### 3. Tester sur un vrai iPhone

- la radio démarre, y compris une station dont le flux est en `http://` ;
- le son continue écran verrouillé, avec les commandes affichées ;
- la lecture reprend correctement après un appel ;
- les podcasts se lisent et on peut avancer ou reculer.

### 4. Envoyer sur l'App Store

1. Créer l'application dans App Store Connect avec l'identifiant `org.flmrff.radio`.
2. Dans Xcode, choisir **Any iOS Device (arm64)**, puis **Product > Archive**.
3. Dans la fenêtre Organizer : **Distribute App > App Store Connect**.

La version vient de `version:` dans `pubspec.yaml`. Le numéro après le `+` doit
augmenter à chaque envoi ; relancer ensuite `flutter build ios --config-only --release`.

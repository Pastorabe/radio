# Radio RFF

Application Flutter de la radio RFF : téléphones Android, Android TV et iOS.

## Publier sur iOS avec Xcode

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

L'identifiant est `com.radio.flf`, le même que sur Android. Il doit rester identique à celui de
`ios/Runner/GoogleService-Info.plist`. Pour en changer, créer d'abord une
application iOS avec le nouvel identifiant dans la console Firebase, puis
remplacer ce fichier et les valeurs `ios` de `lib/firebase_options.dart`.

### 3. Tester sur un vrai iPhone

- la radio démarre, y compris une station dont le flux est en `http://` ;
- le son continue écran verrouillé, avec les commandes affichées ;
- la lecture reprend correctement après un appel ;
- les podcasts se lisent et on peut avancer ou reculer ;
- l'affichage est correct sur iPad, en portrait et en paysage.

### 4. Envoyer sur l'App Store

1. Créer l'application dans App Store Connect avec l'identifiant `com.radio.flf`.
2. Dans Xcode, choisir **Any iOS Device (arm64)**, puis **Product > Archive**.
3. Dans la fenêtre Organizer : **Distribute App > App Store Connect**.

La version vient de `version:` dans `pubspec.yaml`. Le numéro après le `+` doit
augmenter à chaque envoi ; relancer ensuite `flutter build ios --config-only --release`.

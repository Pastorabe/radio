# Fiche App Store – Radio RFF 1.0.2

Textes à copier dans App Store Connect. Langue principale : **Français**
(App Store Connect ne propose pas le malgache).

## Informations sur l'app

| Champ | Valeur |
|---|---|
| Nom (30 max) | Radio RFF |
| Sous-titre (30 max) | Radio chrétienne en direct |
| Identifiant | org.flmrff.radio |
| Catégorie principale | Musique |
| Catégorie secondaire | Style de vie |
| Prix | Gratuit |
| URL de confidentialité | https://www.flm-rff.org/radio-rff-confidentialite.html |
| URL d'assistance | https://www.flm-rff.org/radio-rff-confidentialite.html |
| URL marketing (facultatif) | https://www.flm-rff.org |
| Copyright | 2026 Radio Feon'ny Filazantsara |

## Texte promotionnel (170 max)

Écoutez Radio Feon'ny Filazantsara en direct et retrouvez ses podcasts : prédications, enseignements, cantiques et récits, où que vous soyez.

## Description (4000 max)

Radio RFF est l'application de Radio Feon'ny Filazantsara, la radio chrétienne d'Antsirabe, à Madagascar.

EN DIRECT
• Écoutez la radio en direct et des stations régionales partenaires.
• Le son continue lorsque l'écran est verrouillé ou que vous utilisez une autre application.
• Lecture et pause depuis l'écran verrouillé.

PODCASTS
• Prédications (toriteny), enseignements bibliques, cantiques, récits et émissions pour les enfants, les jeunes et les femmes.
• Avancez ou reculez dans l'émission.

SIMPLE ET GRATUIT
• Aucun compte à créer.
• Aucune publicité.

Les émissions sont principalement en malgache. Une connexion Internet est nécessaire.

« Kristy no torinay » – I Kor. 1.23

## Mots-clés (100 max)

madagascar,malgache,malagasy,loterana,flm,podcast,toriteny,fihirana,evangile,antsirabe,eglise,bible

## Vérification par Apple

Connexion requise : **non**. Indiquer un nom, un téléphone et un e-mail joignables.

Notes (à laisser en anglais) :

> Radio RFF is the official app of Radio Feon'ny Filazantsara, a Christian radio station in Antsirabe, Madagascar. It plays live radio and podcasts, mostly in Malagasy.
>
> No account or login is needed.
>
> How to test: open the app, choose a station in the "Radio" tab and tap play. For podcasts, open the "Podcasts" tab and choose a program.
>
> Background audio: the "audio" background mode keeps the radio or podcast playing when the screen is locked. To test it, start a station and lock the device.
>
> Media over HTTP: NSAllowsArbitraryLoadsInMedia is set because station stream addresses are managed remotely, and some radio hosts only support HTTP. Current streams use HTTPS. The exception applies to media only.

## Confidentialité de l'app

L'application n'utilise ni compte, ni publicité, ni suivi. Mais la bibliothèque
Firebase envoie à Google le type d'appareil et la version d'iOS, sans les lier à
une personne ([source](https://firebase.google.com/docs/ios/app-store-data-collection)).
Réponse prudente :

1. Collecte de données : **Oui**.
2. Type : **Diagnostics > Autres données de diagnostic**, et rien d'autre.
3. Utilisation : **Analyses** (Google mesure les versions utilisées).
4. Données liées à l'identité : **Non**.
5. Données utilisées pour le suivi : **Non**.

## Autres questionnaires

- **Classification par âge** : aucun contenu sensible, aucun accès libre au web,
  aucun échange entre utilisateurs, aucune publicité.
- **Droits relatifs au contenu** : l'app diffuse du contenu de tiers (stations
  partenaires, musique). Répondre « Oui, avec les droits » seulement si la radio
  a bien l'accord des stations et les droits des musiques diffusées.
- **Statut de professionnel (DSA, Union européenne)** : à déclarer par le
  titulaire du compte Apple.

## Captures d'écran iPhone

De 1 à 10 captures, toutes en portrait, à l'une de ces tailles :
1260 × 2736, 1290 × 2796, 1320 × 2868, ou à défaut 1284 × 2778, 1242 × 2688.
Aucune capture iPad : l'app est publiée pour iPhone seulement.

Captures prêtes à envoyer, dans l'ordre : dossier [captures](captures)
(1290 × 2796) pour l'onglet « écran large ». Le dossier
[captures_ecran_moyen](captures_ecran_moyen) (1206 × 2622) sert à l'onglet « écran moyen », facultatif.

## En-tête et résultats de recherche (facultatif)

Image [en_tete_universel_5244x2950.png](en_tete_universel_5244x2950.png), visible à partir d'iOS 27.
La charger dans **En-tête**, puis choisir de l'utiliser aussi dans les résultats de recherche.

## Avant d'envoyer

- [ ] Toutes les stations visibles fonctionnent. Le flux de **RTF IHOSY**
      (`station3`) a été coupé quelques heures le 29 décembre 2026. En cas de
      nouvelle coupure, ajouter dans
      Firebase `stations/station3/isActive` = `false` (booléen) : la station
      disparaît sans nouvelle version. Remettre `true` pour la réafficher.
- [ ] Build créé depuis le commit `e9718a0` ou un plus récent (iPhone seulement).
- [ ] Captures ajoutées, questionnaires remplis, build choisi.
- [ ] **Ajouter à la vérification**, puis **Soumettre**.

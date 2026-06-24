# Le Bocal 🫙

**Le pot à ennui de ton Mac.** L'anti-liste-de-tâches.

Le Bocal est un *bocal d'ennui* pour macOS. Chaque petite étincelle — « ah, faudrait
que j'essaie ça » : une recette, un accord, un mot, une place — se pitche dedans avec
**un seul raccourci**, sans rien ranger. Plus tard, il t'en ressort **exactement une**,
au hasard, pis te met au défi de la faire aujourd'hui.

Une liste faite pour être **pillée par plaisir**, jamais vidée par culpabilité.

---

## L'unique règle

1. **Pitche, sans ranger.** Pas d'étiquettes, pas de dossiers, pas d'échéances. C'est ça,
   l'idée au complet.
2. **Pige, ne planifie pas.** Le bocal choisit pour toi. Une seule idée à la fois.
3. **Raflé, pas raturé.** Ce que tu fais atterrit dans tes trophées. Le reste attend.

---

## Fonctions

- **Flinger une idée (le pitch).** Un raccourci global — **⌃⌥B** par défaut, configurable —
  fait apparaître un petit champ flottant, toujours au-dessus, n'importe où. Une ligne, ⏎,
  pis c'est dans le bocal et le panneau disparaît. Aussi accessible par l'item de la barre
  de menus et la fenêtre principale.
- **Le bocal (le pot).** La fenêtre principale montre un vrai bocal de verre ambré chaud,
  avec les idées capturées en petites notes de papier crème posées en pile douce à
  l'intérieur — jamais un tableur. Le compte d'idées est affiché.
- **Piger (le tirage — la signature).** Un gros bouton **« Pige une idée »** sort UNE idée
  au hasard et la présente seule, en grand, comme un défi : *« Aujourd'hui : essaie ça. »*
  Deux réponses : **Fait !** (célébration confettis/lueur, l'idée passe aux trophées) ou
  **Remets-la** (elle retourne au bocal). Le tirage penche doucement vers les vieilles
  idées (pondération logarithmique) pour que rien ne pourrisse au fond.
- **Le tableau des trophées.** Le journal tranquille des idées que t'as vraiment FAITES,
  avec les dates. La boucle de récompense.
- **Le dimanche tranquille.** Une notification locale douce, optionnelle (désactivée par
  défaut), le dimanche vers 10 h 30, qui t'invite à piger.
- **Onboarding léger** qui explique l'unique règle. Interface en français québécois.

Tout est **100 % local** — SwiftData sur disque, aucune clé, aucun réseau.

---

## Identité visuelle

Esthétique **bocal de verre ambré**, chaleureuse et invitante — l'opposé de la stérilité
d'une app de productivité. Verre miel/ambre, notes de papier crème, fonte d'affichage
ronde et amicale (SF Rounded), animation de chute physique-ish quand une note tombe dans
le bocal (respecte « Réduire les animations » → fondu calme à la place). Confettis chauds
pour le « Fait ! ».

---

## Construire & lancer

Native macOS (SwiftUI sur AppKit, **pas** Catalyst). Projet Xcode généré par
[XcodeGen](https://github.com/yonyz/XcodeGen) à partir de `project.yml`.

```bash
brew install xcodegen      # si pas déjà installé
./gen.sh                   # génère LeBocal.xcodeproj
./run-mac.sh               # build Debug + signe + lance (DerivedData hors iCloud)
```

Ou dans Xcode : `./gen.sh` puis ouvre `LeBocal.xcodeproj`, scheme **LeBocal**, ⌘R.

### Tests

```bash
xcodebuild -project LeBocal.xcodeproj -scheme LeBocal \
  -destination 'platform=macOS' -derivedDataPath /tmp/le-bocal-mac-dd test
```

La logique du tirage (`Pige`) est pure et couverte par `Tests/PigeTests.swift` :
tirage uniforme, pondération douce des vieilles idées, états des idées.

---

## Architecture

```
Sources/
  App/          LeBocalApp (scènes), AppDelegate, MenuBarContent,
                ActivationPolicyController, NudgeController, Log
  HotKey/       GlobalHotKey (Carbon, sans Accessibilité), HotKeyConfig, HotKeyRecorder
  Models/       Idee (@Model SwiftData), BocalStore (conteneur local),
                Pige (tirage pur testable), AppSettings (UserDefaults)
  Views/        RootView, JarView (le bocal dessiné), PigeView (le défi),
                TrophyView, OnboardingView, SettingsView,
                FlingPanel + FlingPanelController + FlingView (capture flottante)
  Design/       Theme (palette ambre + boutons), PaperNote, Confetti
  Resources/    Info.plist, macOS.entitlements (sandbox), Assets (icône bocal)
Tests/          PigeTests
```

Le raccourci global utilise l'API Carbon `RegisterEventHotKey` (le seul mécanisme macOS
qui fonctionne quelle que soit l'app au premier plan **sans** permission d'Accessibilité),
et le champ de capture est un `NSPanel` non-activant flottant — patrons réutilisés des
apps Atelier *Punaise* et *Le Trombone*.

---

© 2026 Jacques Gautreau · Une app de l'Atelier.

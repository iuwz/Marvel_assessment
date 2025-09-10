Marvel Characters (Flutter)

A Flutter app that browses Marvel characters using the Marvel Comics API.

Infinite scroll list of characters

Dynamic search with live results

Character detail screen with description, related Comics / Series / Stories / Events

Swipeable full-screen cover viewer

Lazy-loaded images and graceful fallbacks (no image/description)

Pull-to-refresh on the home feed

Polished Marvel-style UI

Data: Provided by Marvel. © Marvel
Platform tested: iOS Simulator (iPhone 16 Pro Max, iOS 18.6) on macOS

1) Prerequisites

Flutter (stable channel)

flutter --version


Xcode + iOS Simulators (run Xcode once to finish installation)

CocoaPods

sudo gem install cocoapods


VS Code (optional) with the Dart & Flutter extensions

If you’ve never built iOS with Flutter on this machine, run once:

flutter doctor

2) Install
cd marvel_assessment
flutter pub get


First iOS build may run CocoaPods automatically. If it doesn’t:

cd ios && pod install && cd ..

3) API Keys


Keys are hard-coded for assessment convenience so a reviewer can just run.

If you want to rotate keys later, update them in one place:

lib/data/marvel_api.dart   // or lib/logic/providers.dart depending on your branch


Optional (more secure): You can switch to --dart-define for prod:

flutter run \
  --dart-define=MARVEL_PUBLIC_KEY=... \
  --dart-define=MARVEL_PRIVATE_KEY=...

4) Run (Terminal)
iOS (Simulator)
open -a Simulator            # ensures the iOS Simulator is open
flutter devices              # confirm the simulator name
flutter run -d "iPhone 16 Pro Max"

5) Run (VS Code)

Open the repo folder in VS Code

Press F5 (or the green “Run” ▶ button)

Choose your device (iPhone 16 Pro Max simulator)

No special launch.json is required since keys are hard-coded for this assessment.

6) What to Expect
Home (Characters)

Infinite scrolling character cards

Pull-to-refresh (drag down from the top)

Tap a card to open character details

Search

Tap the magnifying glass in the header

Focus/keyboard appears immediately

Results stream in as you type

Tap any result to open character details

Character Detail

Full-bleed header art with blurred background

Name + Description (shows “Description is not available from the API.” if empty)

Comics / Series / Stories / Events sections appear only when data exists

Tap any cover to open the swipeable gallery

Related Links (Detail / Wiki / Comiclink). If Marvel’s URL is stale, it falls back to a reasonable alternative (Marvel search or Fandom wiki).

7) Project Structure (high level)
lib/
  data/
    models.dart              # DTOs (CharacterSummary, ResourceItem, Thumbnail, etc.)
    marvel_api.dart          # Dio client + signing & endpoints (keys can live here)
    marvel_repository.dart   # Data access layer & parsing
  logic/
    providers.dart           # Riverpod state (home list, search, detail, links)
  ui/
    characters_page.dart     # Home feed + pull-to-refresh + slanted name banner
    character_detail_page.dart
    search_page.dart         # Live search with debounce & infinite scroll
    cover_viewer_page.dart   # Full-screen gallery (swipe)
    widgets.dart             # Shared UI: NetworkThumb, shimmers, etc.
  theme.dart
  main.dart                  # GoRouter routes: '/', '/character/:id', '/cover', '/search'
  secrets.dart
assets/
  marvel_logo.png            # Header logo


State management: Riverpod (StateNotifier + providers)
Navigation: GoRouter
HTTP: Dio

8) Common Troubleshooting

CocoaPods errors on first iOS build

cd ios && pod repo update && pod install && cd ..


Command Line Tools not set (Xcode)

Open Xcode → Settings → Locations → Command Line Tools → select latest

“Marvel API keys missing” error

You’re on a branch expecting --dart-define. Either:

run via Terminal with --dart-define flags (see §3), or

switch to the hard-coded keys version (current assessment branch), or

put your keys in lib/data/marvel_api.dart / providers.dart as constants.

iOS AppStore version warnings

For this assessment you can ignore. To silence:

Set version: in pubspec.yaml (e.g., version: 1.0.0+1)

9) Notes / Limitations

Marvel API sometimes returns empty descriptions or missing thumbnails—this app shows graceful placeholders.

Some stories don’t have images—section stays, each tile shows an “image not available” card.

Marvel’s detail/wiki links can be stale; the app preflights and falls back to Marvel search/Fandom wiki when needed.

10) Scripts & Useful Commands
# Clean & reinstall deps
flutter clean && flutter pub get

# Format
flutter format .

# Analyze
flutter analyze

11) Credits

UI inspired by the provided prototype

Data provided by Marvel. © Marvel
# Sufrah (سفرة)

A bilingual community recipe application for Arabic-speaking home cooks, built with Flutter for SWE 463 (Group 4). Users sign in, browse and search recipes shared by others, open a recipe to cook from it, and publish their own recipes.

This is the Phase 3 working prototype. The submitted version is tagged `phase-3`.

## Setup and run

Requirements: Flutter 3.47 (Dart 3.13) or newer, and an `env.json` file with the Firebase keys (see Firebase setup below).

```bash
flutter pub get
flutter run --dart-define-from-file=env.json
```

The app runs on Android and on the web (for example `flutter run -d edge --dart-define-from-file=env.json`).

Create an account on the sign-up form.

## Firebase setup

The app uses Firebase Authentication (email and password) and Cloud Firestore. The Firebase keys are not in this repository: the app reads them from a local `env.json` file that git ignores, so a clean checkout still builds.

1. **Get the keys.** Get `env.json` privately from the team, or make your own: copy `env.example.json` to `env.json` and fill in the values from the Firebase console (Project settings > General):

   | Key in `env.json` | Where to find it in the console |
   |---|---|
   | `FIREBASE_PROJECT_ID` | Project ID |
   | `FIREBASE_MESSAGING_SENDER_ID` | Project number |
   | `FIREBASE_STORAGE_BUCKET` | Web app config: `storageBucket` |
   | `FIREBASE_ANDROID_API_KEY` | Android app: `google-services.json` > `api_key` > `current_key` |
   | `FIREBASE_ANDROID_APP_ID` | Android app: App ID |
   | `FIREBASE_WEB_API_KEY` | Web app config: `apiKey` |
   | `FIREBASE_WEB_APP_ID` | Web app config: `appId` |

2. **Run with the keys:** `flutter run --dart-define-from-file=env.json`. Without them the app shows a "Firebase is not configured" screen instead of crashing.
3. **Security rules.** `firestore.rules` holds the Firestore security rules. After changing the file, paste it into Firebase console > Firestore Database > Rules and press Publish. The Rules Playground on the same page can try a request before publishing.
4. **The tests need no Firebase.** `flutter test` runs the app on the fake services in `test/fakes/`.

`env.json` and the demo account's password are given to the instructor privately, never in GitHub.

## Phase 3 features

| # | Feature | Screens | Status |
|---|---------|---------|--------|
| F1 | Account and profile (sign in, sign up, profile, sign out) | S1, S6 | Implemented |
| F2 | Discover feed and search | S2, S3 | Implemented |
| F3 | Recipe details with servings scaling | S4 | Implemented |
| F4 | Create and publish a recipe | S5 | Implemented |
| F5 | Save and like | S2, S4, S6 | Implemented |
| F6 | Arabic and English interface | All | Not started (Phase 4) |

End-to-end flow: Create tab → fill in the recipe form → Publish → the new recipe appears at the top of the Discover feed, opens in Recipe details and can be found in Search.

## How to test

1. **Sign in (S1).** Tap Sign in with empty fields to see the errors under each field. Try `abc` / `123` to see the email and password rules; each error clears as soon as the field is fixed. Try your account with a wrong password to see "Wrong email or password." Use the eye icon to show or hide the password. Then sign in. Close and reopen the app: you are still signed in.
2. **Discover feed (S2).** The feed shows a loading spinner, then two recipes. Pull down to refresh. Tap a card to open it. Tap the heart and the bookmark on a card: the like count goes up by one, and the recipe shows as liked and saved in Recipe details and in Profile > Saved.
3. **Recipe details (S4).** Chicken Kabsa is written for 4 servings. Press + once: 1.5 kg chicken becomes 1.9 kg and 3 cups rice becomes 3.8 cups. The − button stops at 1. The back arrow returns to the previous screen.
4. **Search (S3).** Type part of a title (`luq`) or an ingredient (`rice`). Pick a category chip to filter; tap it again to clear it. Type `zzz` to see "No results". The second row of chips filters by difficulty (Easy, Medium, Hard) and prep time (Up to 30 min, Up to 60 min), and works together with the text and the category chip.
5. **Create recipe (S5), the end-to-end flow.** Tap Publish on the empty form to see the validation errors. Fill in a title, category, difficulty, prep time, servings, one ingredient and one step, then tap Publish. A "Recipe published" message appears and the new recipe is at the top of the feed. Open it and change its servings, then find it in Search.
6. **Profile (S6).** Shows your initial, name and email. Sign out returns to S1, and Back does not return to the app.
7. **Sign up.** On S1 tap "No account? Sign up", create an account, and check that Profile shows the new name. Signing up again with the same email shows an error.
8. **Offline.** Load the feed once, then turn on airplane mode and restart the app: you are still signed in and the feed shows the recipes saved on the device. The error state with its Try again button is covered by the automated tests (`simulateError` in `test/fakes/fake_recipe_service.dart`).

### Automated tests

```bash
flutter analyze
flutter test
```

The widget tests start the real app (router, providers and screens) on fake services and go through each feature like a user, one file per feature: `test/f1_account_test.dart` to `test/f4_create_test.dart`. `test/recipe_provider_test.dart` (loading, save and like, undo on failure, sign out) and `test/models_test.dart` (Firestore round trip, servings scaling) are unit tests. `test/f2_feed_search_test.dart` now also covers the difficulty and prep time chips, like and save on a card, a like that fails and is undone with a message, and a small phone with large text in Arabic.

## Screenshots

| | English | Arabic |
|---|---------|--------|
| Discover (S2) | ![Discover feed in English](screenshots/s2_discover_en.jpg) | ![Discover feed in Arabic](screenshots/s2_discover_ar.jpg) |
| Search (S3) | ![Search in English](screenshots/s3_search_en.jpg) | ![Search in Arabic](screenshots/s3_search_ar.jpg) |

## Project structure

```text
lib/
  main.dart        App start: providers and the router
  models/          AppUser, Recipe, Ingredient, RecipeStep
  services/        AuthService and RecipeService, with their Firebase versions
  providers/       AuthProvider and RecipeProvider (shared state)
  router/          go_router routes, bottom navigation shell, sign-in redirect
  screens/         Splash screen and S1 to S6
  widgets/         MainShell (bottom navigation) and RecipeCard
  utils/           errorMessage(): one message for each kind of error
test/
  f1_account_test.dart ... f4_create_test.dart   one file per feature
  recipe_provider_test.dart, models_test.dart    unit tests
  fakes/           In-memory services used by the tests
  helpers/         startApp() and shared test steps
firestore.rules    Firestore security rules
env.example.json   The keys env.json needs (env.json itself is not in git)
```

## Packages

| Package | Version | Purpose | Licence |
|---------|---------|---------|---------|
| `go_router` | ^18.0.2 | Routing and the bottom navigation shell | BSD-3-Clause |
| `provider` | ^6.1.5+1 | Shared app state (AuthProvider, RecipeProvider) | MIT |
| `firebase_core` | ^5.0.0 | Firebase setup, for the Phase 4 backend | BSD-3-Clause |
| `cloud_firestore` | ^7.0.0 | Firestore types used by the data models | BSD-3-Clause |
| `cupertino_icons` | ^1.0.8 | iOS-style icon font (Flutter template default) | MIT |
| `flutter_lints` (dev) | ^6.0.0 | Static analysis rules | BSD-3-Clause |

## Data source

Firebase Authentication (email and password) and Cloud Firestore:

- `users/{uid}`: name and creation date. The user's `saves` and `likes` subcollections hold the ids of the recipes they saved or liked.
- `recipes/{recipeId}`: one document per recipe, with its ingredients, steps, `likeCount` and `saveCount`.

Screens never call the services directly. They go through the providers in `lib/providers/`, and the providers use `AuthService` and `RecipeService`, which `FirebaseAuthService` and `FirestoreRecipeService` implement. The tests use in-memory fakes instead. Firestore keeps a copy of the data on the device, so the feed still shows offline. No API keys or other secrets are stored in the repository.

## Known issues

- The Arabic interface (F6) is not done yet.
- Some screens are simpler than the Phase 2 design: S5 is a single-page form (no step bar, preview or photos), and S6 has no Published/Saved tabs or settings yet.

## Team and contributions

| Member | Phase 3 work | Branch and pull request |
|--------|--------------|-------------------------|
| Abdulmalik Alsafadi (team lead) | Services and providers, F4 create recipe form (S5), README | `foundation` (#2), `abdulmalik/create-recipe` (#4) |
| Faris Alshahrany | F2 Discover feed (S2), search (S3), RecipeCard widget. Phase 4: like and save on recipe cards (S2, S3), cover photo on cards, difficulty and prep time filters in Search, Arabic texts for S2 and S3, tests in `test/f2_feed_search_test.dart` | `faris/feed-search` (#5), `faris/cards-save-like` |
| Abdullah Baleid | F3 recipe details with servings stepper (S4), merging and testing the branches, end-to-end tests, fixes after the merge | `baleid/recipe-details` (#3), commits on `main` |
| Abdullah Binsheheween | F1 sign in / sign up (S1), profile (S6), sign-in redirect | `binsheheween/auth` (#6) |

## AI-use disclosure

As allowed by the course, we used Claude Code (Anthropic) as a helper. Each member reviewed, tested and can explain the code they submitted.

- Phase 2 starter project (routing, placeholder screens): generated with Claude Code.
- Abdulmalik Alsafadi: used Claude Code to help write the services, providers, create recipe form, and README.
- Faris Alshahrany: used Claude Code to help build the Discover feed, search filters, and recipe cards. In Phase 4, used Claude (Anthropic) to help write the like and save buttons on the recipe cards, the difficulty and prep time filters in Search, the Arabic texts for S2 and S3 and their tests, and to run the manual test in the browser and take the screenshots. I reviewed the code and can explain it.
- Abdullah Baleid: used Claude Code to help write the S4 recipe details screen with the servings stepper, to merge and test the Phase 3 branches, to write the end-to-end tests, and for small fixes after the merge (shared category and difficulty labels, the search error state, extra spaces and ingredient names in search, the empty-feed button, the password eye icon, the sign out button, and form errors that now stay on the right field and clear once fixed).
- Abdullah Binsheheween: used Claude Code to help build the sign-in and sign-up form, profile screen, and sign-in redirects.

# Sufrah (سفرة)

A bilingual community recipe application for Arabic-speaking home cooks, built with Flutter for SWE 463 (Group 4). Users sign in, browse and search recipes shared by others, open a recipe to cook from it, and publish their own recipes.

This is the Phase 4 final application. The Phase 3 prototype is tagged `phase-3`; the final version will be tagged `final-submission`.

## Setup and run

Requirements: Flutter 3.47 (Dart 3.13) or newer, and an `env.json` file with the Firebase keys (see Firebase setup below).

```bash
flutter pub get
flutter run --dart-define-from-file=env.json
```

The app runs on Android and on the web (for example `flutter run -d edge --dart-define-from-file=env.json`). iOS is not set up in Firebase, so on an iPhone the app shows the "Firebase is not configured" screen.

**Release APK.** The APK is attached to the GitHub Release of the `final-submission` tag. To build it yourself:

```bash
flutter build apk --release --dart-define-from-file=env.json
```

The APK is written to `build/app/outputs/flutter-apk/app-release.apk`.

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

`env.json` is never committed to GitHub. The release APK on the [`final-submission` Release](https://github.com/Mlk-KFUPM/SWE463-Project-Group4/releases/tag/final-submission) already has the keys built in, so it installs and runs without this setup.

## Features

| # | Feature | Type | Screens | Status |
|---|---------|------|---------|--------|
| F1 | Account and profile (sign in, sign up, profile, sign out) | Essential | S1, S6 | Completed |
| F2 | Discover feed with search and filters | Essential | S2, S3 | Completed |
| F3 | Recipe details with servings scaling | Essential | S4 | Completed |
| F4 | Create and publish a recipe | Essential | S5 | Completed |
| F5 | Save and like | Essential | S2, S4, S6 | Completed |
| F6 | Arabic and English interface | Essential | All | Completed |
| F7 | Follow creators | Optional | - | Not completed |
| F8 | Comments | Optional | - | Not completed |
| F9 | Dark mode | Optional | - | Not completed |

End-to-end flow: Create tab → fill in the recipe form → Publish → the new recipe appears at the top of the Discover feed, opens in Recipe details and can be found in Search.

## How to test

1. **Sign in (S1).** Tap Sign in with empty fields to see the errors under each field. Try `abc` / `123` to see the email and password rules; each error clears as soon as the field is fixed. Try your account with a wrong password to see "Wrong email or password." Use the eye icon to show or hide the password. Then sign in. Close and reopen the app: you are still signed in.
2. **Discover feed (S2).** The feed shows a loading spinner, then the recipes, newest first. Pull down to refresh. Tap a card to open it. Tap the heart and the bookmark on a card: the like count goes up by one, and the recipe shows as liked and saved in Recipe details and in Profile > Saved.
3. **Recipe details (S4).** Open a recipe and press +: every quantity is scaled to the new number of servings (in a recipe for 4, 1.5 kg becomes 1.9 kg at 5 servings). The − button stops at 1. Tap the author's name to open their profile. The back arrow returns to the previous screen.
4. **Search (S3).** Type part of a title (`luq`) or an ingredient (`rice`). Pick a category chip to filter; tap it again to clear it. Type `zzz` to see "No results". The second row of chips filters by difficulty (Easy, Medium, Hard) and prep time (Up to 30 min, Up to 60 min), and works together with the text and the category chip.
5. **Create recipe (S5), the end-to-end flow.** Tap Next on the empty first step to see the validation errors; each one clears as soon as its field is fixed. Fill in the three steps (Basic information with an optional cover photo link, Ingredients, Steps), tap Preview to check the recipe, then tap Publish. A "Recipe published" view appears, and the new recipe is at the top of the feed. Open it and change its servings, then find it in Search.
6. **Profile (S6).** Shows your initial, name, recipe count and the Published and Saved tabs. The Settings button opens a sheet with the language switch (English / العربية), your email and Sign out. Choosing العربية switches the whole app to Arabic, right to left. Sign out returns to S1, and Back does not return to the app.
7. **Sign up.** On S1 tap "No account? Sign up", create an account, and check that Profile shows the new name. Signing up again with the same email shows an error.
8. **Offline.** Load the feed once, then turn on airplane mode and restart the app: you are still signed in and the feed shows the recipes saved on the device. The error state with its Try again button is covered by the automated tests (`simulateError` in `test/fakes/fake_recipe_service.dart`).

### Automated tests

```bash
flutter analyze
flutter test
```

The widget tests start the real app (router, providers and screens) on fake services and go through each feature like a user, one file per feature: `test/f1_account_test.dart` to `test/f4_create_test.dart`. `test/email_test.dart` (the email check), `test/content_direction_test.dart` (text direction), `test/recipe_provider_test.dart` (loading, save and like, undo on failure, sign out) and `test/models_test.dart` (Firestore round trip, servings scaling) are unit tests. `test/f2_feed_search_test.dart` now also covers the difficulty and prep time chips, like and save on a card, a like that fails and is undone with a message, and a small phone with large text in Arabic.

## Screenshots

Taken from the release APK on an Android emulator (Pixel 6), signed in to the demo account.

| | English | Arabic |
|---|---------|--------|
| Sign up with wrong input (S1) | ![Sign up errors in English](screenshots/s1_sign_up_bad_input_en.jpg) | ![Sign up errors in Arabic](screenshots/s1_sign_up_bad_input_ar.jpg) |
| Discover (S2) | ![Discover feed in English](screenshots/s2_feed_en.jpg) | ![Discover feed in Arabic](screenshots/s2_feed_ar.jpg) |
| Search with the Dessert filter (S3) | ![Search filtered by Dessert in English](screenshots/s3_search_filtered_en.jpg) | ![Search filtered by Dessert in Arabic](screenshots/s3_search_filtered_ar.jpg) |
| Recipe details, servings changed (S4) | ![Recipe details with servings changed in English](screenshots/s4_details_scaled_en.jpg) | ![Recipe details with servings changed in Arabic](screenshots/s4_details_scaled_ar.jpg) |
| Create recipe errors (S5) | ![Create recipe step 1 with errors in English](screenshots/s5_create_validation_en.jpg) | ![Create recipe step 1 with errors in Arabic](screenshots/s5_create_validation_ar.jpg) |
| Profile, Saved tab (S6) | ![Profile Saved tab in English](screenshots/s6_profile_saved_en.jpg) | ![Profile Saved tab in Arabic](screenshots/s6_profile_saved_ar.jpg) |

## Changes after the Phase 3 feedback

The Phase 3 feedback said: "Email validation needs strengthening." The S1 email check used to accept any text with an `@` and a dot. It now needs a full address (`name@domain.tld`): letters, digits and `. _ % + -` before the `@`, a domain with a dot, a top-level domain of at least two letters, and no dot at the start or end of the name or twice in a row (`lib/utils/email.dart`). `test/email_test.dart` checks valid and broken addresses, and `test/f1_account_test.dart` checks that S1 shows the error for addresses such as `sara.mail@com` and `sara@mail`.

## Differences from the Phase 2 design

- **S3 filters** are two rows of chips on the Search screen (category; difficulty and prep time) instead of a bottom sheet with an Apply button. The chips filter at once and are always visible. Prep time has "Up to 30 min" and "Up to 60 min" instead of 30 min, 1 hour and 2 hours.
- **Photos (S5, S4, cards)** are optional image links typed on S5 instead of photos picked from the gallery and uploaded, because Firebase Storage needs the paid Blaze plan. The rest of the design (cover photo, step photos, preview) is unchanged.

## Project structure

```text
lib/
  main.dart        App start: providers and the router
  models/          AppUser, Recipe, Ingredient, RecipeStep
  services/        AuthService and RecipeService, with their Firebase versions
  providers/       AuthProvider, RecipeProvider and LocaleProvider (shared state)
  router/          go_router routes, bottom navigation shell, sign-in redirect
  screens/         Splash screen and S1 to S6
  widgets/         MainShell (bottom navigation), RecipeCard, create_recipe/ (S5 steps and preview)
  utils/           errorMessage(): one message for each kind of error
  l10n/            app_en.arb and app_ar.arb (texts), labels.dart (category and difficulty names)
test/
  f1_account_test.dart ... f4_create_test.dart   one file per feature
  profile_test.dart, locale_provider_test.dart   S6 tabs and settings, language switch
  recipe_provider_test.dart, models_test.dart    unit tests
  fakes/           In-memory services used by the tests
  helpers/         startApp() and shared test steps
firestore.rules    Firestore security rules
env.example.json   The keys env.json needs (env.json itself is not in git)
l10n.yaml          Settings for generating the Arabic and English texts
screenshots/       Screenshots used in this README
```

## Packages

| Package | Version | Purpose | Licence |
|---------|---------|---------|---------|
| `go_router` | ^18.0.2 | Routing and the bottom navigation shell | BSD-3-Clause |
| `provider` | ^6.1.5+1 | Shared app state (AuthProvider, RecipeProvider, LocaleProvider) | MIT |
| `firebase_core` | ^5.0.0 | Firebase setup | BSD-3-Clause |
| `firebase_auth` | ^7.1.0 | Sign in, sign up and the saved session | BSD-3-Clause |
| `cloud_firestore` | ^7.0.0 | Recipes, saves and likes in Cloud Firestore, with the offline cache | BSD-3-Clause |
| `cached_network_image` | ^4.1.1 | Recipe photos on S4, kept in a cache | MIT |
| `shared_preferences` | ^2.5.6 | Remembers the chosen language | BSD-3-Clause |
| `flutter_localizations` (SDK) and `intl` | ^0.20.3 | Arabic and English texts generated from the `.arb` files | BSD-3-Clause |
| `flutter_lints` (dev) | ^6.0.0 | Static analysis rules | BSD-3-Clause |

## Data source and state

Firebase Authentication (email and password) and Cloud Firestore:

- `users/{uid}`: name and creation date. The user's `saves` and `likes` subcollections hold the ids of the recipes they saved or liked.
- `recipes/{recipeId}`: one document per recipe, with its ingredients, steps, `likeCount` and `saveCount`.

Screens never call the services directly. They go through the providers in `lib/providers/`, and the providers use `AuthService` and `RecipeService`, which `FirebaseAuthService` and `FirestoreRecipeService` implement. The tests use in-memory fakes instead. Firestore keeps a copy of the data on the device, so the feed still shows offline. No API keys or other secrets are stored in the repository.

State management uses `provider`. `AuthProvider` holds the signed-in user, `RecipeProvider` holds the recipes and the user's saves and likes, and `LocaleProvider` holds the language, which `shared_preferences` keeps between launches. A like or save made on one screen shows at once on the card, Recipe details and Profile, because they all read the same `RecipeProvider`; if the write fails, the provider undoes it. Form input (S1, S5) is local `setState` state until it is submitted.

## Known issues

- Recipe photos are optional image links, not uploads, because Firebase Storage needs the paid Blaze plan.
- A like or save made while offline shows at once and is sent by Firestore when the connection returns; the app does not show that it is still waiting.
- iOS is not set up in Firebase; the app is built for Android and the web.
- Number fields (prep time, servings, quantity) take the digits 0-9; Arabic-Indic digits are not accepted.
- The optional features F7 (follow creators), F8 (comments) and F9 (dark mode) were not built.

## Team and contributions

| Member | Work | Branch and pull request |
|--------|--------------|-------------------------|
| Abdulmalik Alsafadi (team lead) | Services and providers, F4 create recipe form (S5), README. Phase 4: S5 three-step form with preview, photo links and success view; the Arabic texts and a test fix on S4 (commit `ee4ec51` in #11); removing unused packages; English text order in the Arabic app and form errors after a language change; stronger email check after the Phase 3 feedback; merging the pull requests; final README, release APK and tag | `foundation` (#2), `abdulmalik/create-recipe` (#4), `abdulmalik/create-recipe-final` (#10), `abdulmalik/final-cleanup` (#13), `abdulmalik/readme-final` (#14), `abdulmalik/text-direction-fixes` (#15), `abdulmalik/email-validation` (#17) |
| Faris Alshahrany | F2 Discover feed (S2), search (S3), RecipeCard widget. Phase 4: like and save on recipe cards (S2, S3), cover photo on cards, difficulty and prep time filters in Search, Arabic texts for S2 and S3, tests in `test/f2_feed_search_test.dart` | `faris/feed-search` (#5), `faris/cards-save-like` (#12) |
| Abdullah Baleid | F3 recipe details with servings stepper (S4), merging and testing the branches, end-to-end tests, fixes after the merge. Phase 4: Firebase setup (Authentication, Firestore, security rules, save and like data, test fakes); S4 cover and step photos, save and like buttons, author link | `baleid/recipe-details` (#3), commits on `main`, `baleid/firebase-setup` (#7), `baleid/details-save-like` (#11) |
| Abdullah Binsheheween | F1 sign in / sign up (S1), profile (S6), sign-in redirect. Phase 4: Arabic and English setup with the saved language; S6 Published and Saved tabs, settings sheet and another user's profile | `binsheheween/auth` (#6), `binsheheween/l10n-setup` (#8), `binsheheween/profile-settings` (#9) |

## AI-use disclosure

As allowed by the course, we used Claude Code (Anthropic) as a helper. Each member reviewed, tested and can explain the code they submitted.

- Phase 2 starter project (routing, placeholder screens): generated with Claude Code.
- Abdulmalik Alsafadi: used Claude Code to help write the services, providers, create recipe form, and README. In Phase 4, used Claude Code to help write the S5 three-step form, preview and photo links with their tests, the S4 Arabic texts, the package cleanup and this README, and to check and merge the pull requests. Abdulmalik reviewed the code and can explain it.
- Faris Alshahrany: used Claude Code to help build the Discover feed, search filters, and recipe cards. In Phase 4, used Claude (Anthropic) to help write the like and save buttons on the recipe cards, the difficulty and prep time filters in Search, the Arabic texts for S2 and S3 and their tests, and to run the manual test in the browser and take the screenshots. Faris reviewed the code and can explain it.
- Abdullah Baleid: used Claude Code to help write the S4 recipe details screen with the servings stepper, to merge and test the Phase 3 branches, to write the end-to-end tests, and for small fixes after the merge (shared category and difficulty labels, the search error state, extra spaces and ingredient names in search, the empty-feed button, the password eye icon, the sign out button, and form errors that now stay on the right field and clear once fixed). In Phase 4, used Claude Code to help connect the app to Firebase (Authentication, Firestore, security rules, save and like data, test fakes) and to add the cover photo and the save and like buttons to S4.
- Abdullah Binsheheween: used Claude Code to help build the sign-in and sign-up form, profile screen, and sign-in redirects. In Phase 4, used Claude Code to help set up the Arabic and English texts with the saved language, and the S6 Published and Saved tabs, settings sheet and another user's profile.

## Sources and licences

- Packages: see the Packages table above (all from pub.dev, licences listed).
- Icons: Material Icons, included with Flutter (Apache 2.0).
- Recipe photos are links typed by users; the app shows them but does not store or ship any image files.
- No external code, datasets or other assets were used.

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'l10n/app_localizations.dart';
import 'providers/auth_provider.dart';
import 'providers/locale_provider.dart';
import 'providers/recipe_provider.dart';
import 'router/app_router.dart';
import 'services/auth_service.dart';
import 'services/firebase_auth_service.dart';
import 'services/firestore_recipe_service.dart';
import 'services/recipe_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final options = DefaultFirebaseOptions.currentPlatform;
  if (options == null) {
    runApp(const FirebaseNotConfiguredApp());
    return;
  }
  await Firebase.initializeApp(options: options);
  // Keep a copy of the data on the device, so the feed still shows offline.
  // On the web, the multiple-tab manager lets a reload or a second tab use
  // the same copy (otherwise only the first tab gets it).
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
    webPersistentTabManager: WebPersistentMultipleTabManager(),
  );

  runApp(
    SufrahApp(
      authService: FirebaseAuthService(),
      recipeService: FirestoreRecipeService(),
    ),
  );
}

/// Creates the shared providers and the router once, then the app.
/// The tests build it with fake services.
class SufrahApp extends StatefulWidget {
  const SufrahApp({
    super.key,
    required this.authService,
    required this.recipeService,
  });

  final AuthService authService;
  final RecipeService recipeService;

  @override
  State<SufrahApp> createState() => _SufrahAppState();
}

class _SufrahAppState extends State<SufrahApp> {
  late final AuthProvider _auth;
  late final RecipeProvider _recipes;
  late final LocaleProvider _locale;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _auth = AuthProvider(widget.authService);
    _recipes = RecipeProvider(widget.recipeService);
    _locale = LocaleProvider()..load();
    // One AuthProvider shared by the widgets (through Provider) and the router.
    _router = createRouter(_auth);
    _auth.addListener(_onAuthChanged);
  }

  // Whenever the signed-in user changes, RecipeProvider loads that user's
  // recipes, saves and likes, or clears them after sign out.
  void _onAuthChanged() {
    _recipes.setUser(_auth.user?.id);
  }

  @override
  void dispose() {
    _auth.removeListener(_onAuthChanged);
    _router.dispose();
    _auth.dispose();
    _recipes.dispose();
    _locale.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: _auth),
        ChangeNotifierProvider.value(value: _recipes),
        ChangeNotifierProvider.value(value: _locale),
      ],
      // Rebuilds MaterialApp when the language changes. With Arabic,
      // MaterialApp sets right-to-left Directionality for every screen.
      child: Consumer<LocaleProvider>(
        builder: (context, localeProvider, child) => MaterialApp.router(
          onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
          ),
          locale: localeProvider.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          routerConfig: _router,
        ),
      ),
    );
  }
}

/// Shown instead of crashing when the app was started without env.json.
class FirebaseNotConfiguredApp extends StatelessWidget {
  const FirebaseNotConfiguredApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Sufrah',
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Firebase is not configured.\n\n'
              'Create env.json from env.example.json, then run:\n'
              'flutter run --dart-define-from-file=env.json\n\n'
              'See "Firebase setup" in the README.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}

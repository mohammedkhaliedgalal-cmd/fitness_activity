
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:cloud_firestore/cloud_firestore.dart';

import 'firebase_options.dart';
import 'language_controller.dart';
import 'screens/main_navigation_screen.dart';
import 'screens/auth_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Keep Supabase temporarily
  await Supabase.initialize(
    url: 'https://uzwpqklfosyreghhpyvs.supabase.co',
    publishableKey: 'sb_publishable_aOMQHgRrc0ptXz89d5Hitg_N23D4Lwn',
  );

  runApp(const FitnessActivityApp());
}

class FitnessActivityApp extends StatefulWidget {
  const FitnessActivityApp({super.key});

  @override
  State<FitnessActivityApp> createState() =>
      _FitnessActivityAppState();
}

class _FitnessActivityAppState extends State<FitnessActivityApp> {
  bool isDarkMode = false;

  StreamSubscription<firebase_auth.User?>? _authSubscription;
  bool _firestoreTestStarted = false;

  @override
  void initState() {
    super.initState();

    LanguageController.locale.addListener(_onLanguageChanged);

    // Test Firestore automatically when an existing user is available.
    _authSubscription =
        firebase_auth.FirebaseAuth.instance.authStateChanges().listen(
      (user) {
        if (user != null && !_firestoreTestStarted) {
          _firestoreTestStarted = true;
          _testFirestoreConnection(user);
        }
      },
      onError: (error) {
        debugPrint('Firebase Auth stream error: $error');
      },
    );
  }

  Future<void> _testFirestoreConnection(
    firebase_auth.User user,
  ) async {
    debugPrint('========== FIRESTORE CONNECTION TEST ==========');
    debugPrint('Firebase Project: ${Firebase.app().options.projectId}');
    debugPrint('User UID: ${user.uid}');
    debugPrint('Database: (default)');
    debugPrint('Starting Firestore write test...');

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .set(
        {
          'firestoreConnectionTest': true,
          'firestoreConnectionTestAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      )
          .timeout(const Duration(seconds: 15));

      debugPrint('SUCCESS: Firestore write completed!');

      final document = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get()
          .timeout(const Duration(seconds: 15));

      debugPrint('SUCCESS: Firestore read completed!');
      debugPrint('Document exists: ${document.exists}');
    } on TimeoutException {
      debugPrint(
        'TIMEOUT: Firestore did not respond within 15 seconds.',
      );
    } on FirebaseException catch (e) {
      debugPrint('FIRESTORE ERROR CODE: ${e.code}');
      debugPrint('FIRESTORE ERROR MESSAGE: ${e.message}');
    } catch (e) {
      debugPrint('UNKNOWN FIRESTORE ERROR: $e');
    }

    debugPrint('========== END FIRESTORE TEST ==========');
  }

  @override
  void dispose() {
    LanguageController.locale.removeListener(_onLanguageChanged);
    _authSubscription?.cancel();
    super.dispose();
  }

  void _onLanguageChanged() {
    if (!mounted) return;
    setState(() {});
  }

  void _toggleDarkMode() {
    setState(() {
      isDarkMode = !isDarkMode;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Fitness Activity',

      locale: LanguageController.locale.value,

      supportedLocales: const [
        Locale('en'),
        Locale('ar'),
        Locale('fr'),
        Locale('es'),
        Locale('de'),
        Locale('it'),
        Locale('tr'),
        Locale('ru'),
        Locale('zh'),
        Locale('ja'),
      ],

      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFF7F8FA),
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.black,
          brightness: Brightness.light,
        ),
      ),

      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.black,
          brightness: Brightness.dark,
        ),
      ),

      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,

      home: StreamBuilder<firebase_auth.User?>(
        stream: firebase_auth.FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(),
              ),
            );
          }

          if (!snapshot.hasData) {
            return const AuthScreen();
          }

          return MainNavigationScreen(
            isDarkMode: isDarkMode,
            onDarkModeChanged: _toggleDarkMode,
          );
        },
      ),
    );
  }
}

import 'package:evos/core/app_theme.dart';
import 'package:evos/firebase_options.dart';
import 'package:evos/screens/complete_profile_screen.dart';
import 'package:evos/screens/login_screen.dart';
import 'package:evos/screens/main_screen.dart';
import 'package:evos/services/user_profile_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const EvosApp());
}

class EvosApp extends StatelessWidget {
  const EvosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EVOS',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, authSnapshot) {
          if (authSnapshot.connectionState == ConnectionState.waiting) {
            return const EvosLoadingScreen();
          }

          if (!authSnapshot.hasData) {
            return const LoginScreen();
          }

          return FutureBuilder<bool>(
            future: UserProfileService().isProfileCompleted(),
            builder: (context, profileSnapshot) {
              if (profileSnapshot.connectionState == ConnectionState.waiting) {
                return const EvosLoadingScreen();
              }

              if (profileSnapshot.data == true) {
                return const MainScreen();
              }

              return const CompleteProfileScreen();
            },
          );
        },
      ),
    );
  }
}

class EvosLoadingScreen extends StatelessWidget {
  const EvosLoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Image.asset(
          'assets/images/logo_text.png',
          width: 220,
        ),
      ),
    );
  }
}
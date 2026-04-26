import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';

// Screens
import 'presentation/onboarding/onboarding_screen.dart';
import 'presentation/home/home_screen.dart';
// මෙතන තමයි අලුත් screen එක import වෙන්නේ
import 'screens/emergencies_screen.dart'; 
import 'screens/report_emergency_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Firebase Initialize කිරීම
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rescue',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        primaryColor: const Color(0xFFFF3B30),
        scaffoldBackgroundColor: Colors.white,
        fontFamily: 'Inter', // Font එක Inter දාලා තියෙන්නේ
      ),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // Firebase දත්ත එනතුරු Loading Screen එකක් පෙන්වයි
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(
                color: Color(0xFFFF3B30),
              ),
            ),
          );
        }

        // 1. User Log වෙලා ඉන්නවා නම් -> HomeScreen එකට යවයි
        // මතක ඇතුව HomeScreen එක ඇතුළේ SOS tab එකට EmergenciesScreen එක දීලා තියෙන්න ඕනේ
        if (snapshot.hasData) {
          return const HomeScreen();
        }

        // 2. User Log වෙලා නැත්නම් -> OnboardingScreen එකට යවයි
        return const OnboardingScreen();
      },
    );
  }
}
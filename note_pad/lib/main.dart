import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'theme/app_theme.dart';
import 'screens/splash_screen.dart';

void main() async {
  
  WidgetsFlutterBinding.ensureInitialized();

  
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: const FirebaseOptions(
          apiKey: "AIzaSyDipB4FjfCl77tvIYPhQMne5lRGkiAQawk",
          authDomain: "notepads-b72f4.firebaseapp.com",
          projectId: "notepads-b72f4",
          storageBucket: "notepads-b72f4.firebasestorage.app",
          messagingSenderId: "209018754718",
          appId: "1:209018754718:web:e10d600412efe9f05dcd8f",
          measurementId: "G-CER4MN0Z5H",
        ),
      );
      debugPrint("Firebase: Initialized successfully.");
    }
  } catch (e) {
    
    debugPrint("Firebase Init Error: $e");
  }

 
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Notepad App',
      theme: AppTheme.lightTheme,
      home: const SplashScreen(),
    );
  }
}
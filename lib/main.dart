import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'screens/login.dart';
import 'screens/notes.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: 'AIzaSyDEBY9dL18IrDnfmzYoj2WFbpH_Vdat75I',
      authDomain: 'login-sample-29374.firebaseapp.com',
      projectId: 'login-sample-29374',
      storageBucket: 'login-sample-29374.appspot.com',
      messagingSenderId: '122031751231',
      appId: '1:122031751231:web:934202b35e9b2240fcb88a',
      databaseURL:
          'https://login-sample-29374-default-rtdb.asia-southeast1.firebasedatabase.app',
    ),
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (snapshot.hasData) {
            return const Home();
          }
          return const Login();
        },
      ),
    );
  }
}

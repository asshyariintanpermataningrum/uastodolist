import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'pages/auth_wrapper.dart';
import 'pages/profile_page.dart'; // Pastikan import ini ada

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  // Meneruskan parameter key ke konstruktor super
  const MyApp({super.key}); 

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        StreamProvider<User?>.value(
          value: FirebaseAuth.instance.authStateChanges(),
          initialData: FirebaseAuth.instance.currentUser,
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Flutter ToDo Firestore',
        theme: ThemeData(primarySwatch: Colors.indigo),
        home: AuthWrapper(),
        routes: {
          '/profile': (_) => ProfilePageRoute(),
        },
      ),
    );
  }
}

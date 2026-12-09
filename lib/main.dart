import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart';
import 'page/add_todo.dart';
import 'page/data_todo.dart';
import 'page/home_page.dart';
import 'page/login_page.dart';
import 'page/register_page.dart';
import 'page/update_todo.dart';
import 'page/welcome_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      initialRoute: 'welcome_screen',
      routes: {
        'welcome_screen': (context) => const WelcomeScreen(),
        'register_screen': (context) => const RegistrationScreen(),
        'login_screen': (context) => const LoginScreen(),
        'home_screen': (context) => const HomeScreen(),
        'data_todo': (context) => const DataMhs(),
        'add_todo': (context) => const AddTodo(),
        'update_todo': (context) => const UpdateTodo(),
      },
      // Cadangan kalau ada route yang belum terdaftar.
      onUnknownRoute: (settings) => MaterialPageRoute(
        builder: (context) => Scaffold(
          appBar: AppBar(title: const Text('Belum tersedia')),
          body: Center(
            child: Text('Halaman "${settings.name}" belum dibuat.'),
          ),
        ),
      ),
    );
  }
}

// lib/main.dart

import 'package:flutter/material.dart';
import 'models/user.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'services/user_service.dart';

void main() {
  runApp(const T1App());
}

class T1App extends StatelessWidget {
  const T1App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'T1 Esports', // Título actualizado
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFE3002B), // Rojo característico de T1
          surface: Color(0xFF1E1E1E), // Gris oscuro para tarjetas/superficies
        ),
        scaffoldBackgroundColor: const Color(0xFF0A0A0A), // Fondo casi negro
        fontFamily: 'sans-serif',
      ),
      home: FutureBuilder<User?>(
        future: UserService.loadUser(),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Scaffold(
              backgroundColor: Color(0xFF0A0A0A),
              body: Center(
                child: CircularProgressIndicator(color: Color(0xFFE3002B)), // Ruedita de carga en rojo T1
              ),
            );
          }

          final user = snapshot.data;
          if (user == null) {
            return const LoginScreen();
          }
          return HomeScreen(currentUser: user);
        },
      ),
    );
  }
}
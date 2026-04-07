import 'package:flutter/material.dart';
import 'core/routes/app_routes.dart';
import 'features/splash/presentation/view/splash_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kiddie Jungle',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFFCF9F4)),
        useMaterial3: true,
        fontFamily: 'Nunito',
      ),
      initialRoute: AppRoutes.splash,
      routes: {
        AppRoutes.splash: (context) => const SplashScreen(),
        AppRoutes.login: (context) => const Scaffold(
              body: Center(child: Text('Login Screen (To be implemented)')),
            ),
      },
    );
  }
}

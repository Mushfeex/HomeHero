import 'package:flutter/material.dart';

import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/home_screen.dart';
import 'screens/services_screen.dart';
import 'screens/service_detail_screen.dart';
import 'screens/user_dashboard.dart';
import 'screens/worker_dashboard.dart';
import 'screens/co_worker_dashboard.dart';
import 'screens/admin_dashboard.dart';

import 'models/service.dart';

import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const HomeHeroApp());
}

class HomeHeroApp extends StatelessWidget {
  const HomeHeroApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HomeHero',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: '.SF Pro Text',
        scaffoldBackgroundColor: const Color.fromARGB(255, 226, 233, 255),
      ),
      home: const HomeScreen(),

      routes: {
        '/signup': (context) => const SignupScreen(),
        '/login': (context) => const LoginScreen(),
        '/home': (context) => const HomeScreen(),
        '/services': (context) => const ServicesScreen(),
        '/user': (context) => UserDashboard(),
        '/worker': (context) => const WorkerDashboard(),
        '/co-worker': (context) => const CoWorkerDashboard(),
        '/admin': (context) => const AdminDashboard(),
      },

      onGenerateRoute: (settings) {
        if (settings.name == '/service-detail') {
          final service = settings.arguments as Service;

          return MaterialPageRoute(
            builder: (_) => ServiceDetailScreen(service: service),
          );
        }
        return null;
      },
    );
  }
}

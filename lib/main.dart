import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'database/database_helper.dart';
import 'models/models.dart';
import 'screens/login_screen.dart';
import 'screens/main_screen.dart';
import 'screens/onboarding_screen.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final loggedInUser = await DatabaseHelper.instance.getLoggedInStudent();
  final prefs = await SharedPreferences.getInstance();
  runApp(SkillSwapApp(initialUser: loggedInUser, onboardingComplete: prefs.getBool('onboarding_complete_v1') ?? false));
}

class SkillSwapApp extends StatelessWidget {
  final Student? initialUser;
  final bool onboardingComplete;
  const SkillSwapApp({super.key, this.initialUser, this.onboardingComplete = true});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Skill Swap',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: initialUser != null ? MainScreen(initialUser: initialUser!) : (!onboardingComplete ? Builder(builder: (context) => OnboardingScreen(onDone: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen())))) : const LoginScreen()),
    );
  }
}

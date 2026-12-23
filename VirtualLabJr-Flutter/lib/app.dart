import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/constants/app_constants.dart';
import 'core/routes/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'screens/about/about_screen.dart';
import 'screens/chemistry/chemistry_screen.dart';
import 'screens/circuit/electrical_circuit_screen.dart';
import 'screens/experiments/experiments_screen.dart';
import 'screens/home/home_dashboard_screen.dart';
import 'screens/notebook/digital_lab_notebook_screen.dart';
import 'screens/plant/plant_growth_screen.dart';
import 'screens/progress/student_progress_screen.dart';
import 'screens/quiz/quiz_screen.dart';
import 'screens/splash/splash_screen.dart';
import 'state/app_state.dart';

class VirtualLabApp extends StatelessWidget {
  const VirtualLabApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeMode = context.watch<AppState>().themeMode;
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      initialRoute: AppRoutes.splash,
      onGenerateRoute: (settings) {
        Widget page;
        switch (settings.name) {
          case AppRoutes.splash:
            page = const SplashScreen();
            break;
          case AppRoutes.home:
            page = const HomeDashboardScreen();
            break;
          case AppRoutes.experiments:
            page = const ExperimentsScreen();
            break;
          case AppRoutes.circuit:
            page = const ElectricalCircuitScreen();
            break;
          case AppRoutes.chemistry:
            final tabArg = settings.arguments is int ? settings.arguments as int : 0;
            page = ChemistryScreen(initialTab: tabArg);
            break;
          case AppRoutes.plant:
            page = const PlantGrowthScreen();
            break;
          case AppRoutes.notebook:
            page = const DigitalLabNotebookScreen();
            break;
          case AppRoutes.quiz:
            page = const QuizScreen();
            break;
          case AppRoutes.progress:
            page = const StudentProgressScreen();
            break;
          case AppRoutes.about:
            page = const AboutScreen();
            break;
          default:
            page = const HomeDashboardScreen();
        }
        return MaterialPageRoute<void>(settings: settings, builder: (_) => page);
      },
    );
  }
}

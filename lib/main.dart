import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:lottie/lottie.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:student_base/firebase_options.dart';
import 'screens/auth.dart';
import 'screens/students.dart';
import 'service/auth_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(debugShowCheckedModeBanner: false, home: Home());
  }
}

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final AuthService _authService = AuthService();

  // 1. Store instance & stream as state variables to prevent recreated streams on rebuilds
  late final InternetConnection _internetChecker;
  late final Stream<InternetStatus> _internetStream;
  late final Stream<dynamic> _authStateStream;

  static const LinearGradient appGradient = LinearGradient(
    colors: <Color>[
      Color(0xFF050505),
      Color(0xFF080B08),
      Color(0xFF0B120D),
      Color(0xFF0F1A12),
      Color(0xFF16261A),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  @override
  void initState() {
    super.initState();
    _internetChecker = InternetConnection();
    _internetStream = _internetChecker.onStatusChange;
    _authStateStream = _authService.authState;
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<InternetStatus>(
      stream: _internetStream,
      builder: (context, internetSnapshot) {
        // Handle initial connection check or waiting state
        if (internetSnapshot.connectionState == ConnectionState.waiting) {
          return _buildLoadingScreen('Checking internet...');
        }

        if (internetSnapshot.data == InternetStatus.disconnected) {
          return Scaffold(
            body: Container(
              width: double.infinity,
              decoration: const BoxDecoration(gradient: appGradient),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(child: SizedBox()),
                  Lottie.asset(
                    'assets/lottiefile/wifi_error_loading_green.json',
                    width: 150,
                    height: 150,
                  ),
                  SizedBox(height: 15.0),
                  Text(
                    'No internet connection',
                    style: TextStyle(color: Colors.green),
                  ),
                  Expanded(child: SizedBox()),
                  Text(
                    "student-base",
                    style: TextStyle(fontSize: 15, color: Colors.white38),
                  ),
                  SizedBox(height: 20),
                ],
              ),
            ),
          );
        }

        // Internet is active -> check Authentication State
        return StreamBuilder(
          stream: _authStateStream,
          builder: (context, authSnapshot) {
            if (authSnapshot.connectionState == ConnectionState.waiting) {
              return _buildLoadingScreen('Loading Data...');
            }

            if (authSnapshot.hasData) {
              return const Students();
            }

            return const AuthendicationScreen();
          },
        );
      },
    );
  }

  // Helper widget to avoid code repetition
  Widget _buildLoadingScreen(String message) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(gradient: appGradient),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(color: Colors.green),
            const SizedBox(height: 15.0),
            Text(message, style: const TextStyle(color: Colors.green)),
          ],
        ),
      ),
    );
  }
}

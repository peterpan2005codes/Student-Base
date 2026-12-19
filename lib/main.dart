import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:lottie/lottie.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

import 'package:student_base/firebase_options.dart';
import 'screens/auth.dart';
import 'screens/students.dart';
import 'service/auth_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    runApp(const MainApp());
  } catch (error, stackTrace) {
    debugPrint('Firebase initialization failed: $error');
    debugPrintStack(stackTrace: stackTrace);

    runApp(const MainApp(initializationError: true));
  }
}

class MainApp extends StatelessWidget {
  final bool initializationError;

  const MainApp({super.key, this.initializationError = false});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: initializationError
          ? const InitializationErrorScreen()
          : const Home(),
    );
  }
}

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final AuthService _authService = AuthService();

  late final InternetConnection _internetChecker;
  late final Stream<InternetStatus> _internetStream;
  late final Stream<dynamic> _authStateStream;

  bool _isRetrying = false;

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
  void dispose() {
    // Dispose resources owned by this widget.
    // Do not close the streams unless their API requires it
    // and this widget exclusively owns them.

    super.dispose();
  }

  void showMessageBar(String message, Color barColor) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        dismissDirection: DismissDirection.horizontal,
        duration: const Duration(seconds: 3),
        backgroundColor: barColor.withAlpha(128),
      ),
    );
  }

  // Actual internet connectivity check
  Future<void> _retryConnection() async {
    if (_isRetrying) return;

    setState(() {
      _isRetrying = true;
    });

    try {
      final bool isConnected = await _internetChecker.hasInternetAccess;

      if (!mounted) return;

      if (isConnected) {
        showMessageBar('Connected to internet', Colors.green);
      } else {
        showMessageBar('Connection failed, try again', Colors.red);
      }
    } catch (error) {
      debugPrint('Internet check failed: $error');

      if (mounted) {
        showMessageBar('Unable to check internet connection', Colors.red);
      }
    } finally {
      if (mounted) {
        setState(() {
          _isRetrying = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<InternetStatus>(
      stream: _internetStream,
      builder: (context, internetSnapshot) {
        // Internet status loading
        if (internetSnapshot.connectionState == ConnectionState.waiting) {
          return _buildLoadingScreen('Checking internet...');
        }

        // Internet stream error
        if (internetSnapshot.hasError) {
          debugPrint('Internet stream error: ${internetSnapshot.error}');

          return _buildOfflineScreen();
        }

        // No internet connection
        if (internetSnapshot.data == InternetStatus.disconnected) {
          return _buildOfflineScreen();
        }

        // Internet available -> Authentication check
        return StreamBuilder<dynamic>(
          stream: _authStateStream,
          builder: (context, authSnapshot) {
            // Authentication loading
            if (authSnapshot.connectionState == ConnectionState.waiting) {
              return _buildLoadingScreen('Loading Data...');
            }

            // Authentication stream error
            if (authSnapshot.hasError) {
              debugPrint('Authentication error: ${authSnapshot.error}');

              return _buildErrorScreen('Unable to load account data');
            }

            // User authenticated
            if (authSnapshot.hasData && authSnapshot.data != null) {
              return const Students();
            }

            // User not authenticated
            return const AuthendicationScreen();
          },
        );
      },
    );
  }

  // Offline screen - Original design preserved
  Widget _buildOfflineScreen() {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(gradient: appGradient),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                const Spacer(flex: 2),

                Image.asset(
                  'assets/images/student_fetch_error_placeholder.png',
                  height: 190,
                  fit: BoxFit.contain,
                ),

                const SizedBox(height: 28),

                const Text(
                  'No Internet Connection',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 0.3,
                  ),
                ),

                const SizedBox(height: 12),

                const Text(
                  'Oops! It looks like you are offline.\n'
                  'Please check your internet connection',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.6,
                    color: Colors.white70,
                  ),
                ),

                const SizedBox(height: 24),

                ElevatedButton.icon(
                  onPressed: _isRetrying ? null : _retryConnection,
                  icon: _isRetrying
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.green,
                          ),
                        )
                      : const Icon(Icons.refresh_rounded),
                  label: Text(_isRetrying ? 'Checking...' : 'Retry'),
                  style: ElevatedButton.styleFrom(
                    foregroundColor: Colors.green.shade800,
                    backgroundColor: Colors.white,
                    elevation: 4,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 30,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

                const Spacer(flex: 2),

                Lottie.asset(
                  'assets/lottiefile/wifi_error_loading_green.json',
                  width: 135,
                  height: 135,
                  fit: BoxFit.contain,
                ),

                const SizedBox(height: 8),

                const Text(
                  'student-base',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 1.2,
                    color: Colors.white60,
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Loading screen
  Widget _buildLoadingScreen(String message) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(gradient: appGradient),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(color: Colors.green),
            const SizedBox(height: 15),
            Text(message, style: const TextStyle(color: Colors.green)),
          ],
        ),
      ),
    );
  }

  // General error screen
  Widget _buildErrorScreen(String message) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(gradient: appGradient),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 16),
            ),
          ),
        ),
      ),
    );
  }
}

// Firebase initialization failure screen
class InitializationErrorScreen extends StatelessWidget {
  const InitializationErrorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(gradient: _HomeState.appGradient),
        child: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline_rounded,
                  color: Colors.redAccent,
                  size: 55,
                ),
                SizedBox(height: 20),
                Text(
                  'Initialization Failed',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 12),
                Text(
                  'Unable to initialize the application.\n'
                  'Please restart the app or try again later.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70, height: 1.6),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

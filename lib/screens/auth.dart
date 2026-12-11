import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import '../service/auth_service.dart';
import '../screens/students.dart';

class AuthendicationScreen extends StatefulWidget {
  const AuthendicationScreen({super.key});

  @override
  State<AuthendicationScreen> createState() => _AuthendicationScreenState();
}

enum SwitchAuthendication { signup, login }

class _AuthendicationScreenState extends State<AuthendicationScreen> {
  final AuthService _authService = AuthService();
  final PageController _pageController = PageController();
  final TextEditingController _signUpNameController = TextEditingController();
  final TextEditingController _signUpEmailController = TextEditingController();
  final TextEditingController _signUpPasswordController =
      TextEditingController();
  final TextEditingController _signinEmailController = TextEditingController();
  final TextEditingController _signinPasswordController =
      TextEditingController();
  bool signInPasswordFieldObscuredState = true;
  bool signInObscuredButtonColorState = false;
  bool signUpPasswordFieldObscuredState = true;
  bool signUpObscuredButtonColorState = false;
  final LinearGradient appGradient = LinearGradient(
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

  void goToDashboard() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) {
          return Students();
        },
      ),
    );
  }

  void showMessageBar(String message, Color barColor) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        elevation: 8,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        dismissDirection: DismissDirection.horizontal,
        duration: const Duration(seconds: 3),
        backgroundColor: barColor.withAlpha(128),
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    _signUpNameController.dispose();
    _signUpEmailController.dispose();
    _signUpPasswordController.dispose();
    _signinEmailController.dispose();
    _signinPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Padding(
          padding: const EdgeInsets.all(8.0),
          child: const Text(
            'Student-base',
            style: TextStyle(color: Colors.grey, fontSize: 12.0),
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
      ),
      body: PageView(
        controller: _pageController,
        physics: NeverScrollableScrollPhysics(),
        children: <Widget>[
          Container(
            alignment: Alignment.center,
            height: MediaQuery.of(context).size.height,
            width: MediaQuery.of(context).size.width,
            padding: const EdgeInsets.symmetric(
              horizontal: 22.0,
              vertical: 24.0,
            ),
            decoration: BoxDecoration(gradient: appGradient),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Center(
                        child: Image.asset(
                          'assets/images/auth_title_image.png',
                          height: 125,
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(height: 24.0),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const Text(
                            'Log in to your account',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 28.0,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Text(
                            'Welcome back! Please Enter your details.',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 18.0,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 30.0),
                      Column(
                        children: <Widget>[
                          const SizedBox(height: 18.0),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              const Text(
                                'Email:',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 10.0),
                              TextField(
                                controller: _signinEmailController,
                                cursorColor: Colors.green,
                                style: const TextStyle(color: Colors.white70),
                                keyboardType: TextInputType.emailAddress,
                                autofillHints: const [AutofillHints.email],
                                textInputAction: TextInputAction.next,
                                decoration: InputDecoration(
                                  prefixIcon: const Icon(
                                    Icons.mail_outline,
                                    color: Colors.white54,
                                  ),
                                  hintText: 'Give your Email',
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14.0),
                                    borderSide: BorderSide(
                                      color: Colors.white54,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14.0),
                                    borderSide: BorderSide(color: Colors.white),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18.0),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              const Text(
                                'Password:',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 10.0),
                              TextField(
                                controller: _signinPasswordController,
                                cursorColor: Colors.green,
                                style: const TextStyle(color: Colors.white70),
                                obscureText: signInPasswordFieldObscuredState,
                                keyboardType: TextInputType.visiblePassword,
                                autofillHints: const [AutofillHints.password],
                                onChanged: (value) {
                                  if (value.isEmpty) {
                                    setState(() {
                                      signInObscuredButtonColorState = false;
                                    });
                                  } else {
                                    setState(() {
                                      signInObscuredButtonColorState = true;
                                    });
                                  }
                                },
                                decoration: InputDecoration(
                                  prefixIcon: const Icon(
                                    Icons.lock_outlined,
                                    color: Colors.white54,
                                  ),
                                  suffixIcon: IconButton(
                                    onPressed: () {
                                      setState(() {
                                        if (signInPasswordFieldObscuredState) {
                                          signInPasswordFieldObscuredState =
                                              false;
                                        } else {
                                          signInPasswordFieldObscuredState =
                                              true;
                                        }
                                      });
                                    },
                                    icon: Icon(
                                      signInPasswordFieldObscuredState
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                      color: signInObscuredButtonColorState
                                          ? Colors.green
                                          : Colors.white54,
                                    ),
                                  ),
                                  hintText: 'Give a password',
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14.0),
                                    borderSide: BorderSide(
                                      color: Colors.white54,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14.0),
                                    borderSide: BorderSide(color: Colors.white),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 30.0),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color.fromARGB(
                            255,
                            0,
                            143,
                            38,
                          ),
                          foregroundColor: Colors.white,
                          fixedSize: Size(
                            (MediaQuery.of(context).size.width - 44.0)
                                .clamp(0.0, 480.0)
                                .toDouble(),
                            54.0,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16.0),
                          ),
                        ),
                        onPressed: () async {
                          try {
                            if (_signinEmailController.text.trim().isEmpty ||
                                _signinPasswordController.text.trim().isEmpty) {
                              showMessageBar(
                                'Please fill all fields',
                                Colors.red,
                              );
                              return;
                            }
                            await _authService.login(
                              _signinEmailController.text.trim(),
                              _signinPasswordController.text.trim(),
                            );
                            _signinEmailController.clear();
                            _signinPasswordController.clear();
                            showMessageBar('Login successfully', Colors.green);
                          } on FirebaseAuthException catch (e) {
                            debugPrint("Code: ${e.code}");
                            debugPrint("Message: ${e.message}");
                            showMessageBar(
                              'Failed to login:${e.message}',
                              Colors.red,
                            );
                          }
                        },
                        child: const Text(
                          'Log In',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 20.0,
                          ),
                        ),
                      ),
                      const SizedBox(height: 32.0),
                      Center(
                        child: RichText(
                          text: TextSpan(
                            text: "Don't have an accound?  ",
                            style: TextStyle(color: Colors.white70),
                            children: <TextSpan>[
                              TextSpan(
                                text: 'Sign up',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                                recognizer: TapGestureRecognizer()
                                  ..onTap = () {
                                    _pageController.animateToPage(
                                      1,
                                      duration: Duration(milliseconds: 300),
                                      curve: Curves.ease,
                                    );
                                  },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Container(
            alignment: Alignment.center,
            height: MediaQuery.of(context).size.height,
            width: MediaQuery.of(context).size.width,
            padding: const EdgeInsets.symmetric(
              horizontal: 22.0,
              vertical: 24.0,
            ),
            decoration: BoxDecoration(gradient: appGradient),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Center(
                        child: Image.asset(
                          'assets/images/auth_title_image.png',
                          height: 125,
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(height: 24.0),
                      Center(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: <Widget>[
                            const Text(
                              'Create an Account',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 28.0,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Text(
                              'Welcome! Please enter your details.',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 15.0,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32.0),
                      Column(
                        children: <Widget>[
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              const Text(
                                'Name:',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 10.0),
                              TextField(
                                controller: _signUpNameController,
                                cursorColor: Colors.green,
                                style: const TextStyle(color: Colors.white70),
                                textInputAction: TextInputAction.next,
                                decoration: InputDecoration(
                                  prefixIcon: const Icon(
                                    Icons.person_outline,
                                    color: Colors.white54,
                                  ),
                                  hintText: 'Give You Name',
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14.0),
                                    borderSide: BorderSide(
                                      color: Colors.white54,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14.0),
                                    borderSide: BorderSide(color: Colors.white),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18.0),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              const Text(
                                'Email:',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 10.0),
                              TextField(
                                controller: _signUpEmailController,
                                cursorColor: Colors.green,
                                style: const TextStyle(color: Colors.white70),
                                keyboardType: TextInputType.emailAddress,
                                autofillHints: const [AutofillHints.email],
                                textInputAction: TextInputAction.next,
                                decoration: InputDecoration(
                                  prefixIcon: const Icon(
                                    Icons.mail_outline,
                                    color: Colors.white54,
                                  ),
                                  hintText: 'Give your Email',
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14.0),
                                    borderSide: BorderSide(
                                      color: Colors.white54,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14.0),
                                    borderSide: BorderSide(color: Colors.white),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18.0),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              const Text(
                                'Password:',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 10.0),
                              TextField(
                                controller: _signUpPasswordController,
                                cursorColor: Colors.green,
                                style: const TextStyle(color: Colors.white70),
                                obscureText: signUpPasswordFieldObscuredState,
                                keyboardType: TextInputType.visiblePassword,
                                autofillHints: const [AutofillHints.password],
                                onChanged: (value) {
                                  if (value.isEmpty) {
                                    setState(() {
                                      signUpObscuredButtonColorState = false;
                                    });
                                  } else {
                                    setState(() {
                                      signUpObscuredButtonColorState = true;
                                    });
                                  }
                                },
                                decoration: InputDecoration(
                                  prefixIcon: const Icon(
                                    Icons.lock_outlined,
                                    color: Colors.white54,
                                  ),
                                  suffixIcon: IconButton(
                                    onPressed: () {
                                      setState(() {
                                        if (signUpPasswordFieldObscuredState) {
                                          signUpPasswordFieldObscuredState =
                                              false;
                                        } else {
                                          signUpPasswordFieldObscuredState =
                                              true;
                                        }
                                      });
                                    },
                                    icon: Icon(
                                      signUpPasswordFieldObscuredState
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                      color: signUpObscuredButtonColorState
                                          ? Colors.green
                                          : Colors.white54,
                                    ),
                                  ),
                                  hintText: 'Give a password',
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14.0),
                                    borderSide: BorderSide(
                                      color: Colors.white54,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14.0),
                                    borderSide: BorderSide(color: Colors.white),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 30.0),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color.fromARGB(
                            255,
                            0,
                            143,
                            38,
                          ),
                          foregroundColor: Colors.white,
                          fixedSize: Size(
                            (MediaQuery.of(context).size.width - 44.0)
                                .clamp(0.0, 480.0)
                                .toDouble(),
                            54.0,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16.0),
                          ),
                        ),
                        onPressed: () async {
                          try {
                            if (_signUpNameController.text.trim().isEmpty ||
                                _signUpEmailController.text.trim().isEmpty ||
                                _signUpPasswordController.text.trim().isEmpty) {
                              showMessageBar(
                                'Please fill all fields',
                                Colors.red,
                              );
                              return;
                            }
                            await _authService.signUp(
                              _signUpNameController.text.trim(),
                              _signUpEmailController.text.trim(),
                              _signUpPasswordController.text.trim(),
                            );
                            _signUpNameController.clear();
                            _signUpEmailController.clear();
                            _signUpPasswordController.clear();
                            showMessageBar(
                              'Account has created successfully',
                              Colors.green,
                            );
                          } on FirebaseAuthException catch (e) {
                            debugPrint("Code: ${e.code}");
                            debugPrint("Message: ${e.message}");
                            showMessageBar(
                              'Failed to create account:${e.message}',
                              Colors.red,
                            );
                          }
                        },
                        child: const Text(
                          'Sign Up',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 20.0,
                          ),
                        ),
                      ),
                      const SizedBox(height: 45.0),
                      Center(
                        child: RichText(
                          text: TextSpan(
                            text: 'Already have an accound?  ',
                            style: TextStyle(color: Colors.white70),
                            children: <TextSpan>[
                              TextSpan(
                                text: 'Log in',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                                recognizer: TapGestureRecognizer()
                                  ..onTap = () {
                                    _pageController.animateToPage(
                                      0,
                                      duration: Duration(milliseconds: 300),
                                      curve: Curves.ease,
                                    );
                                  },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

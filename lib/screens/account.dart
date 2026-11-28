import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import '../service/auth_service.dart';
import '../service/storage_service.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final AuthService _authService = AuthService();
  final StorageService _storageService = StorageService();
  final TextEditingController _accountConfirmationFieldController =
      TextEditingController();
  final PageController _dialogSlidingController = PageController();
  Color deleteButtonColor = Colors.grey;
  bool isAccountDeleted = false;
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

  void removeCurrentPage() {
    Navigator.of(context).pop();
  }

  void deleteAccountDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: Colors.transparent,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 30.0),
                height: 350.0,
                width: 200.0,
                decoration: BoxDecoration(
                  border: BoxBorder.all(width: 2.0, color: Colors.green),
                  borderRadius: BorderRadius.circular(20.0),
                  gradient: appGradient,
                ),
                child: PageView(
                  controller: _dialogSlidingController,
                  physics: NeverScrollableScrollPhysics(),
                  children: <Widget>[
                    Column(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: <Widget>[
                        const Text(
                          'Are you sure you want to delete this account?',
                          style: TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: <Widget>[
                            CircleAvatar(
                              radius: 35.0,
                              backgroundColor: Colors.green,
                              child: const Icon(
                                Icons.account_circle_outlined,
                                color: Colors.white,
                                size: 30.0,
                              ),
                            ),
                            Column(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  _authService.currentUser?.displayName ?? '',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 20.0,
                                  ),
                                ),
                                Text(
                                  '@${_authService.currentUser?.displayName ?? ''}',
                                  style: TextStyle(color: Colors.white),
                                ),
                              ],
                            ),
                          ],
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: <Widget>[
                            TextButton(
                              onPressed: () {
                                Navigator.of(context).pop();
                              },
                              child: const Text(
                                'No',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10.0),
                            TextButton(
                              onPressed: () {
                                _dialogSlidingController.animateToPage(
                                  1,
                                  duration: Duration(milliseconds: 200),
                                  curve: Curves.ease,
                                );
                              },
                              child: const Text(
                                'Yes',
                                style: TextStyle(
                                  color: Colors.green,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: <Widget>[
                        Container(
                          alignment: Alignment.center,
                          height: 110,
                          width: 250.0,
                          padding: EdgeInsets.symmetric(horizontal: 10.0),
                          decoration: BoxDecoration(
                            color: const Color.fromARGB(39, 244, 67, 54),
                            borderRadius: BorderRadius.circular(20.0),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: <Widget>[
                              const Icon(
                                Icons.warning_outlined,
                                color: Colors.amber,
                              ),
                              const SizedBox(width: 20.0),
                              Flexible(
                                child: RichText(
                                  text: TextSpan(
                                    text: 'Warning: ',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13.0,
                                    ),
                                    children: <TextSpan>[
                                      TextSpan(
                                        text:
                                            'After deleting this account the data related to this account can no longer be retrieved and are deleted permanently',
                                        style: TextStyle(color: Colors.red),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Text(
                          'Enter username to delete account',
                          style: TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextField(
                          controller: _accountConfirmationFieldController,
                          cursorColor: Colors.white,
                          style: const TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                          ),
                          textInputAction: TextInputAction.next,
                          onChanged: (value) {
                            setDialogState(() {
                              deleteButtonColor =
                                  (value ==
                                      _authService.currentUser?.displayName)
                                  ? Colors.red
                                  : Colors.grey;
                            });
                          },
                          decoration: InputDecoration(
                            prefixIcon: const Icon(
                              Icons.account_circle_outlined,
                              color: Colors.green,
                            ),
                            hintText: _authService.currentUser?.displayName,
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10.0),
                              borderSide: BorderSide(color: Colors.white54),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10.0),
                              borderSide: BorderSide(color: Colors.white),
                            ),
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            TextButton(
                              onPressed: () {
                                if (_accountConfirmationFieldController
                                    .text
                                    .isNotEmpty) {
                                  _accountConfirmationFieldController.clear();
                                }
                                Navigator.of(context).pop();
                              },
                              child: const Text(
                                'Cancel',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10.0),
                            TextButton(
                              onPressed:
                                  _accountConfirmationFieldController.text ==
                                      _authService.currentUser?.displayName
                                  ? () async {
                                      try {
                                        await _storageService
                                            .deleteAccountData();
                                        await _authService.deleteAccount();
                                        showMessageBar(
                                          'Account deleted successfully',
                                          Colors.green,
                                        );
                                        setState(() {
                                          isAccountDeleted = true;
                                        });
                                        removeCurrentPage();
                                      } on FirebaseAuthException catch (e) {
                                        debugPrint("Code: ${e.code}");
                                        debugPrint("Message: ${e.message}");
                                        showMessageBar(
                                          'Failed to delete account:${e.message}',
                                          Colors.red,
                                        );
                                      }
                                    }
                                  : null,
                              child: Text(
                                'Delete',
                                style: TextStyle(
                                  color: deleteButtonColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    ).then((_) {
      if (isAccountDeleted) {
        _accountConfirmationFieldController.clear();
        if (!mounted) return;
        Navigator.of(context).pop();
      }
    });
  }

  @override
  void dispose() {
    _accountConfirmationFieldController.dispose();
    _dialogSlidingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('Account', style: TextStyle(color: Colors.white)),
        leading: IconButton(
          onPressed: () {
            removeCurrentPage();
          },
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
      ),
      body: SafeArea(
        child: Container(
          height: MediaQuery.of(context).size.height,
          width: MediaQuery.of(context).size.width,
          decoration: BoxDecoration(gradient: appGradient),
          child: ListView(
            physics: BouncingScrollPhysics(),
            children: <Widget>[
              Container(
                decoration: BoxDecoration(
                  color: Color(0xFF16261A),
                  borderRadius: BorderRadius.circular(20.0),
                ),
                child: Row(
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: CircleAvatar(
                        radius: 35.0,
                        backgroundColor: Colors.green,
                        child: const Icon(
                          Icons.account_circle_outlined,
                          color: Colors.white,
                          size: 30.0,
                        ),
                      ),
                    ),
                    const SizedBox(width: 20.0),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: <Widget>[
                        Text(
                          _authService.currentUser?.displayName ?? '',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 20.0,
                          ),
                        ),
                        Text(
                          '@${_authService.currentUser?.displayName ?? ''}',
                          style: TextStyle(color: Colors.white),
                        ),
                      ],
                    ),
                    Expanded(child: const SizedBox()),
                  ],
                ),
              ),
              const SizedBox(height: 25.0),
              Align(
                alignment: Alignment.center,
                child: Text(
                  _authService.currentUser?.email ?? '',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Divider(color: Colors.white30),
              const SizedBox(height: 20.0),
              Align(
                alignment: Alignment.center,
                child: ElevatedButton(
                  onPressed: () {
                    deleteAccountDialog();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    foregroundColor: Colors.red,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(50.0),
                      side: BorderSide(color: Colors.green),
                    ),
                    fixedSize: Size(200.0, 50.0),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: <Widget>[
                      const Icon(
                        Icons.delete_outline,
                        color: Colors.white,
                        size: 25.0,
                      ),
                      const Text(
                        'Delete Account',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15.0,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

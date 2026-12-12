import 'package:cloud_firestore/cloud_firestore.dart';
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
  bool isSigningOut = false;

  Future<Map<String, dynamic>> loadProfile() async {
    final user = _authService.currentUser;
    if (user == null) return {};

    final snapshot = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();

    return snapshot.data() ?? {};
  }

  Future<void> signOut() async {
    if (isSigningOut) return;
    setState(() => isSigningOut = true);

    try {
      await _authService.logout();
      if (mounted) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        showMessageBar(e.message ?? 'Unable to sign out.', Colors.red);
      }
    } catch (e) {
      if (mounted) {
        showMessageBar('Something went wrong while signing out.', Colors.red);
      }
    } finally {
      if (mounted) setState(() => isSigningOut = false);
    }
  }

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
    final user = _authService.currentUser;
    final displayName = user?.displayName?.trim().isNotEmpty == true
        ? user!.displayName!
        : 'Account';
    final email = user?.email ?? '';

    return Scaffold(
      extendBody: true,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Account',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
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
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 30),
            children: <Widget>[
              // Account header
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1C3524), Color(0xFF122219)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.green.withAlpha(110)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(45),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.greenAccent.withAlpha(180),
                              width: 2,
                            ),
                          ),
                          child: CircleAvatar(
                            radius: 34,
                            backgroundColor: const Color(0xFF2E7042),
                            child: const Icon(
                              Icons.person_rounded,
                              color: Colors.white,
                              size: 36,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                displayName,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 21,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                '@${user?.displayName ?? ''}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.verified_user_outlined,
                          color: Colors.greenAccent,
                          size: 22,
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Container(
                      height: 1,
                      color: Colors.white.withAlpha(35),
                    ),
                    const SizedBox(height: 15),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.mail_outline_rounded,
                          color: Colors.greenAccent,
                          size: 19,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            email.isEmpty ? 'No email available' : email,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              FutureBuilder<Map<String, dynamic>>(
                future: loadProfile(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Padding(
                      padding: EdgeInsets.all(20.0),
                      child: Center(
                        child: CircularProgressIndicator(color: Colors.green),
                      ),
                    );
                  }
                  return accountDetailsCard(snapshot.data ?? {});
                },
              ),
              const SizedBox(height: 22),

              // Account actions
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFF16261A),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.green.withAlpha(130)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.manage_accounts_outlined,
                          color: Colors.greenAccent,
                          size: 22,
                        ),
                        SizedBox(width: 10),
                        Text(
                          'Account Actions',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    const Padding(
                      padding: EdgeInsets.only(left: 32),
                      child: Text(
                        'Manage your account session and settings.',
                        style: TextStyle(
                          color: Colors.white60,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: isSigningOut ? null : signOut,
                        icon: isSigningOut
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(
                                Icons.logout_rounded,
                                color: Colors.white,
                              ),
                        label: Text(
                          isSigningOut ? 'Signing Out...' : 'Sign Out',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.green),
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: deleteAccountDialog,
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          color: Colors.white,
                        ),
                        label: const Text(
                          'Delete Account',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF8B2929),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Deleting your account is permanent and cannot be undone.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white54,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget accountDetailsCard(Map<String, dynamic> profile) {
    String value(dynamic data, String? fallback) {
      final text = data?.toString().trim() ?? '';
      if (text.isNotEmpty) return text;
      if (fallback != null && fallback.trim().isNotEmpty) {
        return fallback.trim();
      }
      return 'Not provided';
    }

    final user = _authService.currentUser;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 12.0),
      padding: const EdgeInsets.all(18.0),
      decoration: BoxDecoration(
        color: const Color(0xFF16261A),
        borderRadius: BorderRadius.circular(20.0),
        border: Border.all(color: Colors.green.withAlpha(130)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.person_outline, color: Colors.green, size: 22),
              SizedBox(width: 10),
              Text(
                'Personal Information',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          accountDetailRow(
            'Full Name',
            value(profile['name'], user?.displayName),
          ),
          accountDetailRow(
            'Email Address',
            value(profile['email'], user?.email),
          ),
          accountDetailRow('Account Role', value(profile['role'], 'student')),
          accountDetailRow('User ID', user?.uid ?? 'Not available'),
        ],
      ),
    );
  }

  Widget accountDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white60, fontSize: 12),
          ),
          const SizedBox(height: 6),
          SelectableText(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

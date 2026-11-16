import 'package:firebase_auth/firebase_auth.dart';
import 'package:logging/logging.dart';

class AuthService {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final Logger _log = Logger('AuthService');

  // Sign Up
  Future<UserCredential> signUp(
    String name,
    String email,
    String password,
  ) async {
    try {
      final accountCredential = await _firebaseAuth
          .createUserWithEmailAndPassword(email: email, password: password);
      final user = accountCredential.user;
      if (user != null) {
        // Save the user's name in Firebase Authentication
        await user.updateDisplayName(name);
        // Refresh the user object
        await user.reload();
      }
      _log.info('User signed up successfully.');
      return accountCredential;
    } on FirebaseAuthException catch (e, stackTrace) {
      _log.warning('Failed to create an account', e, stackTrace);
      rethrow;
    } catch (e, stackTrace) {
      _log.severe('Unexpected error occurred', e, stackTrace);
      rethrow;
    }
  }

  // Login
  Future<UserCredential> login(String email, String password) async {
    try {
      final loginCredential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      _log.info('User logged in successfully.');
      return loginCredential;
    } on FirebaseAuthException catch (e, stackTrace) {
      _log.warning('Failed to login', e, stackTrace);
      rethrow;
    } catch (e, stackTrace) {
      _log.severe('Unexpected error occurred', e, stackTrace);
      rethrow;
    }
  }

  // Logout
  Future<void> logout() async {
    try {
      final signinedOutInfo = await _firebaseAuth.signOut();
      _log.info('User logged out successfully.');
      return signinedOutInfo;
    } on FirebaseAuthException catch (e, stackTrace) {
      _log.warning('Failed to logout', e, stackTrace);
      rethrow;
    } catch (e, stackTrace) {
      _log.severe('Unexpected error occurred', e, stackTrace);
      rethrow;
    }
  }

  // Delete Current User
  Future<void> deleteAccount() async {
    final user = _firebaseAuth.currentUser;

    if (user != null) {
      try {
        await user.delete();
        _log.info('Account deleted successfully');
      } on FirebaseAuthException catch (e, stackTrace) {
        if (e.code == 'requires-recent-login') {
          _log.warning('User must re-authenticate to delete this account');
        } else if (e.code == 'network-request-failed') {
          _log.warning('Network error. please check internet connection');
        } else {
          _log.severe('Failed to delete account', e, stackTrace);
        }
        rethrow;
      } catch (e, stackTrace) {
        _log.severe('Unexpected error occurred', e, stackTrace);
        rethrow;
      }
    } else {
      throw StateError("No user is currently signed in.");
    }
  }

  // Current User
  User? get currentUser => _firebaseAuth.currentUser;

  // Authentication State
  Stream<User?> get authState => _firebaseAuth.authStateChanges();
}

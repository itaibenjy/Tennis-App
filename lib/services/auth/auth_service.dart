import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart'; // For kIsWeb
import 'package:tennis_score_app/core/errors/failures.dart';
// Removed duplicate import

/// Handles Google Sign-In via Firebase Auth.
///
/// Exposes [authStateChanges] for reactive auth state and
/// [signInWithGoogle] / [signOut] for explicit actions.
class AuthService {
  final FirebaseAuth _auth;
  final GoogleSignIn _googleSignIn;

  AuthService({FirebaseAuth? auth, GoogleSignIn? googleSignIn})
    : _auth = auth ?? FirebaseAuth.instance,
      _googleSignIn =
          googleSignIn ??
          GoogleSignIn(
            clientId: kIsWeb
                ? '794856970480-o7qgkddrd2slojbrgcip6s9vu8hsteta.apps.googleusercontent.com'
                : null,
            scopes: const ['email'],
          );

  /// Stream of authentication state changes.
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// The currently signed-in Firebase user, or null.
  User? get currentUser => _auth.currentUser;

  /// Triggers the Google sign-in flow and returns a [UserCredential].
  ///
  /// Throws [AuthFailure] if the user cancels or an error occurs.
  Future<UserCredential> signInWithGoogle() async {
    try {
      if (kIsWeb) {
        final googleProvider = GoogleAuthProvider();
        return await _auth.signInWithPopup(googleProvider);
      } else {
        final googleUser = await _googleSignIn.signIn();
        if (googleUser == null) {
          throw const AuthFailure('Sign-in cancelled by user.');
        }

        final googleAuth = await googleUser.authentication;
        final credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );

        return await _auth.signInWithCredential(credential);
      }
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(e.message ?? 'Firebase auth error');
    } catch (e) {
      if (e is AuthFailure) rethrow;
      throw AuthFailure(e.toString());
    }
  }

  /// Signs the current user out from Firebase and Google.
  Future<void> signOut() async {
    await Future.wait([_auth.signOut(), if (!kIsWeb) _googleSignIn.signOut()]);
  }
}

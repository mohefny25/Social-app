import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

/// A domain-level error type that hides Firebase/plugin specifics from the
/// presentation layer. Repositories translate low-level exceptions into a
/// [Failure] so cubits/UI can show a stable, user-friendly [message].
class Failure implements Exception {
  const Failure(this.message, {this.code});

  final String message;
  final String? code;

  /// Maps a caught error into a [Failure] with a readable message.
  factory Failure.fromException(Object error) {
    if (error is FirebaseAuthException) {
      return Failure(_authMessage(error), code: error.code);
    }
    if (error is FirebaseException) {
      return Failure(error.message ?? error.code, code: error.code);
    }
    if (error is Failure) return error;
    return Failure(error.toString());
  }

  static String _authMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'The email address is badly formatted.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'email-already-in-use':
        return 'An account already exists for that email.';
      case 'weak-password':
        return 'The password is too weak (min. 6 characters).';
      case 'network-request-failed':
        return 'Network error. Check your connection and try again.';
      default:
        return e.message ?? 'Authentication failed (${e.code}).';
    }
  }

  @override
  String toString() => message;
}

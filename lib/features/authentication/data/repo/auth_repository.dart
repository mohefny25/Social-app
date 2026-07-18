import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:social_app/core/constants/firestore_collections.dart';
import 'package:social_app/core/errors/failure.dart';
import 'package:social_app/features/users/data/models/user_model.dart';

/// Owns FirebaseAuth + the user-document side effects of authentication.
class AuthRepository {
  AuthRepository({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  User? get currentUser => _auth.currentUser;

  bool get isEmailVerified => _auth.currentUser?.emailVerified ?? false;

  /// Signs in and returns the user id.
  Future<String> login({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return credential.user?.uid ?? '';
    } catch (error) {
      throw Failure.fromException(error);
    }
  }

  /// Creates an auth account and its Firestore user document, returning the
  /// new user id.
  Future<String> register({
    required String name,
    required String email,
    required String password,
    required String phone,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final uId = credential.user?.uid ?? '';
      final model = UserModel(
        uId: uId,
        name: name,
        email: email,
        phone: phone,
        image:
            'https://thumbs.dreamstime.com/b/default-avatar-profile-icon-vector-social-media-user-photo-concept-285140929.jpg',
        cover:
            'https://i.pinimg.com/1200x/5a/61/8b/5a618b30dff5299509a3b94675ff547e.jpg',
        bio: 'write your bio ..',
        isEmailVerified: false,
      );
      await _firestore
          .collection(FirestoreCollections.users)
          .doc(uId)
          .set(model.toMap(), SetOptions(merge: true));
      return uId;
    } catch (error) {
      throw Failure.fromException(error);
    }
  }

  Future<void> sendEmailVerification() async {
    try {
      await _auth.currentUser?.sendEmailVerification();
    } catch (error) {
      throw Failure.fromException(error);
    }
  }

  /// Reloads the current user and returns the latest verification status.
  Future<bool> refreshEmailVerified() async {
    await _auth.currentUser?.reload();
    return _auth.currentUser?.emailVerified ?? false;
  }

  Future<void> setLanguageCode(String code) => _auth.setLanguageCode(code);
}

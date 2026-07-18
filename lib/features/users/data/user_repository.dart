import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

import 'package:social_app/core/constants/firestore_collections.dart';
import 'package:social_app/core/errors/failure.dart';
import 'package:social_app/features/users/data/models/user_model.dart';

/// Owns Firestore/Storage access for user profiles.
class UserRepository {
  UserRepository({
    FirebaseFirestore? firestore,
    FirebaseStorage? storage,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _storage = storage ?? FirebaseStorage.instance;

  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection(FirestoreCollections.users);

  Future<UserModel?> getUser(String uId) async {
    try {
      final doc = await _users.doc(uId).get();
      final data = doc.data();
      return data == null ? null : UserModel.fromJson(data);
    } catch (error) {
      throw Failure.fromException(error);
    }
  }

  Future<void> updateUser(UserModel user) async {
    try {
      await _users.doc(user.uId).update(user.toMap());
    } catch (error) {
      throw Failure.fromException(error);
    }
  }

  Future<void> markEmailVerified(String uId) async {
    try {
      await _users.doc(uId).update({FirestoreFields.isEmailVerified: true});
    } catch (error) {
      throw Failure.fromException(error);
    }
  }

  /// Every user except [currentUserId].
  Future<List<UserModel>> getUsers(String? currentUserId) async {
    try {
      final snapshot = await _users.get();
      return [
        for (final doc in snapshot.docs)
          if (doc.data()[FirestoreFields.uId] != currentUserId)
            UserModel.fromJson(doc.data()),
      ];
    } catch (error) {
      throw Failure.fromException(error);
    }
  }

  /// Uploads a profile/cover image to Storage and returns its download URL.
  Future<String> uploadUserImage(File image) async {
    try {
      final ref = _storage
          .ref()
          .child('user/${Uri.file(image.path).pathSegments.last}');
      await ref.putFile(image);
      return await ref.getDownloadURL();
    } catch (error) {
      throw Failure.fromException(error);
    }
  }
}

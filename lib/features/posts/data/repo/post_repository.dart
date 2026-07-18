import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

import 'package:social_app/core/constants/firestore_collections.dart';
import 'package:social_app/core/errors/failure.dart';
import 'package:social_app/features/posts/data/models/post_model.dart';

/// A post together with its document id and current like count.
class PostWithMeta {
  const PostWithMeta({
    required this.id,
    required this.post,
    required this.likeCount,
  });

  final String id;
  final PostModel post;
  final int likeCount;
}

/// Owns all Firestore/Storage access for posts and their likes.
///
/// The UI and cubits depend on this class, never on [FirebaseFirestore]
/// directly, so data access is swappable and testable.
class PostRepository {
  PostRepository({
    FirebaseFirestore? firestore,
    FirebaseStorage? storage,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _storage = storage ?? FirebaseStorage.instance;

  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;

  CollectionReference<Map<String, dynamic>> get _posts =>
      _firestore.collection(FirestoreCollections.posts);

  /// Loads all posts (oldest first) with their like counts. The like counts
  /// are fetched with [Future.wait], which preserves order so results stay
  /// aligned with the posts.
  Future<List<PostWithMeta>> fetchPosts() async {
    try {
      final snapshot =
          await _posts.orderBy(FirestoreFields.dateTime).get();

      final likeSnapshots = await Future.wait(
        snapshot.docs.map(
          (doc) => doc.reference.collection(FirestoreCollections.likes).get(),
        ),
      );

      return [
        for (var i = 0; i < snapshot.docs.length; i++)
          PostWithMeta(
            id: snapshot.docs[i].id,
            post: PostModel.fromJson(snapshot.docs[i].data()),
            likeCount: likeSnapshots[i].docs.length,
          ),
      ];
    } catch (error) {
      throw Failure.fromException(error);
    }
  }

  Future<void> createPost(PostModel post) async {
    try {
      await _posts.add(post.toMap());
    } catch (error) {
      throw Failure.fromException(error);
    }
  }

  /// Uploads [image] to Storage and returns its download URL.
  Future<String> uploadPostImage(File image) async {
    try {
      final ref = _storage
          .ref()
          .child('posts/${Uri.file(image.path).pathSegments.last}');
      await ref.putFile(image);
      return await ref.getDownloadURL();
    } catch (error) {
      throw Failure.fromException(error);
    }
  }

  /// Toggles the current user's like on [postId]. Returns `true` if the post
  /// is now liked, `false` if the like was removed.
  Future<bool> toggleLike({
    required String postId,
    required String userId,
  }) async {
    try {
      final likeRef = _posts
          .doc(postId)
          .collection(FirestoreCollections.likes)
          .doc(userId);
      final existing = await likeRef.get();
      if (existing.exists) {
        await likeRef.delete();
        return false;
      }
      await likeRef.set({'like': true});
      return true;
    } catch (error) {
      throw Failure.fromException(error);
    }
  }

  /// Live count of comments on [postId] (used by the feed).
  Stream<int> commentsCount(String postId) => _posts
      .doc(postId)
      .collection(FirestoreCollections.comments)
      .snapshots()
      .map((snapshot) => snapshot.docs.length);
}

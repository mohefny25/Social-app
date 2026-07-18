/// Centralized Firestore collection and field names.
///
/// Keeping these in one place avoids magic strings scattered across
/// repositories and makes schema changes a single-edit operation.
class FirestoreCollections {
  const FirestoreCollections._();

  // Collections
  static const String users = 'user';
  static const String posts = 'posts';

  // Sub-collections
  static const String likes = 'likes';
  static const String comments = 'comments';
  static const String chats = 'chats';
  static const String messages = 'messages';
}

/// Field keys used across documents.
class FirestoreFields {
  const FirestoreFields._();

  static const String uId = 'uId';
  static const String dateTime = 'dateTime';
  static const String parentCommentId = 'parentCommentId';
  static const String likedBy = 'likedBy';
  static const String likes = 'likes';
  static const String isEmailVerified = 'isEmailVerified';
}

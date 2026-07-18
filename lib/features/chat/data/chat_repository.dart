import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:social_app/core/constants/firestore_collections.dart';
import 'package:social_app/core/errors/failure.dart';
import 'package:social_app/features/chat/data/models/message_model.dart';

/// Owns Firestore access for one-to-one chat messages.
///
/// Messages are stored twice — under the sender's and the receiver's chat
/// threads — so each side can read its own conversation.
class ChatRepository {
  ChatRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _thread(
    String ownerId,
    String peerId,
  ) =>
      _firestore
          .collection(FirestoreCollections.users)
          .doc(ownerId)
          .collection(FirestoreCollections.chats)
          .doc(peerId)
          .collection(FirestoreCollections.messages);

  Future<void> sendMessage({
    required String senderId,
    required String receiverId,
    required MessageModel message,
  }) async {
    try {
      final data = message.toMap();
      await _thread(senderId, receiverId).add(data);
      await _thread(receiverId, senderId).add(data);
    } catch (error) {
      throw Failure.fromException(error);
    }
  }

  /// Live conversation between [userId] and [peerId], ordered oldest-first.
  Stream<List<MessageModel>> messages({
    required String userId,
    required String peerId,
  }) =>
      _thread(userId, peerId)
          .orderBy(FirestoreFields.dateTime)
          .snapshots()
          .map(
            (snapshot) => [
              for (final doc in snapshot.docs) MessageModel.fromJson(doc.data()),
            ],
          );
}

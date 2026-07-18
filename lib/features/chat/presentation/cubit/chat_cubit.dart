import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:social_app/core/utils/app_logger.dart';
import 'package:social_app/features/chat/data/repo/chat_repository.dart';
import 'package:social_app/features/chat/presentation/cubit/chat_states.dart';
import 'package:social_app/features/chat/data/models/message_model.dart';

/// Manages a single one-to-one conversation. Scoped to the chat details
/// screen so its message stream is disposed with the screen.
class ChatCubit extends Cubit<ChatStates> {
  ChatCubit({
    required this.currentUserId,
    ChatRepository? chatRepository,
  })  : _chatRepository = chatRepository ?? ChatRepository(),
        super(ChatInitialState());

  final ChatRepository _chatRepository;
  final String currentUserId;

  static ChatCubit get(context) => BlocProvider.of(context);

  List<MessageModel> messages = [];
  StreamSubscription<List<MessageModel>>? _subscription;

  bool isMine(MessageModel message) => message.senderId == currentUserId;

  Future<void> subscribeToMessages(String peerId) async {
    await _subscription?.cancel();
    _subscription = _chatRepository
        .messages(userId: currentUserId, peerId: peerId)
        .listen((event) {
      messages = event;
      emit(ChatMessagesUpdatedState());
    }, onError: (Object error) {
      AppLogger.error('subscribeToMessages failed', error: error);
      emit(ChatErrorState(error.toString()));
    });
  }

  Future<void> sendMessage({
    required String receiverId,
    required String text,
  }) async {
    if (text.trim().isEmpty) return;
    final message = MessageModel(
      text: text.trim(),
      receiverId: receiverId,
      senderId: currentUserId,
      dateTime: DateTime.now().toString(),
    );
    try {
      await _chatRepository.sendMessage(
        senderId: currentUserId,
        receiverId: receiverId,
        message: message,
      );
      emit(ChatMessageSentState());
    } catch (error) {
      AppLogger.error('sendMessage failed', error: error);
      emit(ChatErrorState(error.toString()));
    }
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}

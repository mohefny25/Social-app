abstract class ChatStates {}

class ChatInitialState extends ChatStates {}

class ChatMessagesUpdatedState extends ChatStates {}

class ChatMessageSentState extends ChatStates {}

class ChatErrorState extends ChatStates {
  final String error;
  ChatErrorState(this.error);
}
